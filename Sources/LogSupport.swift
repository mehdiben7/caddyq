import ArgumentParser
import Foundation

enum LogLevel: String, CaseIterable, ExpressibleByArgument {
    case debug
    case info
    case warning
    case error
}

struct DateValue: ExpressibleByArgument {
    let date: Date

    init?(argument: String) {
        if let parsedDate = Self.parseISO8601(argument)
            ?? Self.parseISO8601FractionalSeconds(argument)
            ?? Self.parseDateOnly(argument) {
            self.date = parsedDate
        } else {
            return nil
        }
    }

    private static func parseISO8601(_ argument: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: argument)
    }

    private static func parseISO8601FractionalSeconds(_ argument: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: argument)
    }

    private static func parseDateOnly(_ argument: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: argument)
    }
}

extension LogLevel {
    var severity: Int {
        switch self {
        case .debug:
            return 0
        case .info:
            return 1
        case .warning:
            return 2
        case .error:
            return 3
        }
    }
}

extension Level {
    var severity: Int {
        switch self {
        case .info:
            return 1
        case .error:
            return 3
        }
    }
}

struct LogFilters {
    let minimumLevel: LogLevel
    let before: Date?
    let after: Date?

    func matches(_ log: Log) -> Bool {
        let logDate = Date(timeIntervalSince1970: log.ts)

        guard log.level.severity >= minimumLevel.severity else {
            return false
        }

        if let before, logDate >= before {
            return false
        }

        if let after, logDate < after {
            return false
        }

        return true
    }
}

func decodeLogs(from input: String) -> [Log] {
    input.components(separatedBy: .newlines).compactMap { line in
        guard let jsonData = line.data(using: .utf8) else {
            return nil
        }

        return try? JSONDecoder().decode(Log.self, from: jsonData)
    }
}

func formattedTimestamp(from timestamp: Double, humanReadable: Bool) -> String {
    let date = Date(timeIntervalSince1970: timestamp)

    if humanReadable {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE d MMMM yyyy HH:mm:ss"
        return formatter.string(from: date)
    } else {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: date)
    }
}

func render(log: Log, humanReadableDate: Bool) -> String {
    var lines = [
        "Log Level: \(log.level.rawValue)",
        "Timestamp: \(formattedTimestamp(from: log.ts, humanReadable: humanReadableDate))",
        "Logger: \(log.logger)",
        "Message: \(log.msg)",
    ]

    if let request = log.request {
        lines.append("Request Method: \(request.method)")
        lines.append("Request URI: \(request.uri)")
    }

    lines.append("---")
    return lines.joined(separator: "\n")
}
