struct Log: Codable {
    let level: Level
    let ts: Double
    let logger, msg: String
    let request: Request?
    let duration: Double?
    let status: Int?
    let errID, errTrace: String?
    let subjects: [String]?
    let expiration: Int?
    let ariCERTID: String?
    let nextAriUpdate: Double?
    let renewCheckInterval, windowStart, windowEnd, selectedTime: Int?
    let renewalCutoff: Int?
    let identifiers: [String]?
    let remaining: Double?
    let upstream, error: String?

    enum CodingKeys: String, CodingKey {
        case level, ts, logger, msg, request, duration, status
        case errID = "err_id"
        case errTrace = "err_trace"
        case subjects, expiration
        case ariCERTID = "ari_cert_id"
        case nextAriUpdate = "next_ari_update"
        case renewCheckInterval = "renew_check_interval"
        case windowStart = "window_start"
        case windowEnd = "window_end"
        case selectedTime = "selected_time"
        case renewalCutoff = "renewal_cutoff"
        case identifiers, remaining, upstream, error
    }
}

enum Level: String, Codable {
    case error = "error"
    case info = "info"
}