import ArgumentParser
import Foundation

@main
struct caddyq: ParsableCommand {
    @Option(name: .shortAndLong, help: "The minimum scope of logs to be displayed")
    var logLevel: LogLevel = .error

    @Option(name: .shortAndLong, help: "Show only logs before a specific date (YYYY-MM-DD or ISO 8601)")
    var before: DateValue?

    @Option(name: .shortAndLong, help: "Show only logs after a specific date (YYYY-MM-DD or ISO 8601)")
    var after: DateValue?

    @Flag(name: .shortAndLong, help: "Enable verbose output")
    var verbose: Bool = false

    @Flag(name: [.customShort("d"), .long], help: "Show date as human readable format instead of ISO8601")
    var humanReadableDate: Bool = false

    mutating func run() throws {
        let stdInInputData = FileHandle.standardInput.readDataToEndOfFile()

        guard let inputString = String(data: stdInInputData, encoding: .utf8) else {
            throw ValidationError("Failed to read input as UTF-8.")
        }

        if verbose {
            print("Total number of lines: \(inputString.components(separatedBy: .newlines).count)")
        }

        let filters = LogFilters(
            minimumLevel: logLevel,
            before: before?.date,
            after: after?.date
        )

        let parsedLogs = decodeLogs(from: inputString).filter(filters.matches)

        for parsedLog in parsedLogs {
            print(render(log: parsedLog, humanReadableDate: humanReadableDate))
        }
    }
}
