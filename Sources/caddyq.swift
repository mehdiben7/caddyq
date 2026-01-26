// The Swift Programming Language
// https://docs.swift.org/swift-book
// 
// Swift Argument Parser
// https://swiftpackageindex.com/apple/swift-argument-parser/documentation

import ArgumentParser
import Foundation

enum LogLevel: String, CaseIterable, ExpressibleByArgument {
    case debug
    case info
    case warning
    case error
}

// struct DateValue: ExpressibleByArgument {
//     let date: Date

//     init?(argument: String) {
//         let formatter = ISO8601DateFormatter()
//         if let parsedDate = formatter.date(from: argument) {
//             self.date = parsedDate
//         } else {
//             return nil
//         }
//     }
// }

func getStringDate(from timestamp: Double, humanReadable: Bool) -> String {
    let date = Date(timeIntervalSince1970: timestamp)
    
    if humanReadable {
        let formatter = DateFormatter()
        formatter.locale = Locale.current     // respecte la langue du système (fr, en, etc.)
        formatter.dateFormat = "EEEE d MMMM yyyy HH:mm:ss"
        // Exemple en français : "lundi 1 juillet 2025 23:00:30"
        // Exemple en anglais : "Monday 1 July 2025 23:00:30"
        return formatter.string(from: date)
    } else {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX") // stable, neutre
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"         // 24h format
        return formatter.string(from: date)
    }
}



@main
struct caddyq: ParsableCommand {
    @Option(name: .shortAndLong, help: "The minimum scope of logs to be displayed")
    var logLevel: LogLevel = .error

    // @Option(name: .shortAndLong, help: "Show only logs before a specific ISO 8601 date \ne.g. 2025-01-12")
    // var before: DateValue?

    // @Option(name: .shortAndLong, help: "Show only logs after a specific ISO 8601 date \ne.g. 2025-01-12")
    // var after: DateValue?

    @Flag(name: .shortAndLong, help: "Enable verbose output")
    var verbose: Bool = false

    @Flag(name: [.customShort("d"), .long], help: "Show date as human readable format instead of ISO8601")
    var humanReadableDate: Bool = false

    mutating func run() throws {
        let stdInInputData = FileHandle.standardInput.readDataToEndOfFile()

        if let inputString = String(data: stdInInputData, encoding: .utf8) {
            let stringLines: [String] = inputString.components(separatedBy: .newlines)
            if verbose {
                // print total number of lines of file
                print("Total number of lines: \(stringLines.count)")
            }
            let parsedLogs: [Log] = stringLines.compactMap { line in
                let jsonData = line.data(using: .utf8)
                if let jsonData = jsonData {
                    return try? JSONDecoder().decode(Log.self, from: jsonData)
                }
                return nil
            }
            for parsedLog in parsedLogs {
                // Process each parsed log entry
                print("Log Level: \(parsedLog.level.rawValue)")
                print("Timestamp: \(getStringDate(from: parsedLog.ts, humanReadable: humanReadableDate))")
                print("Logger: \(parsedLog.logger)")
                print("Message: \(parsedLog.msg)")
                if let request = parsedLog.request {
                    print("Request Method: \(request.method)")
                    print("Request URI: \(request.uri)")
                }
                print("---")
            }

        } else {
            print("Failed to read input.")
        }
    }
}


