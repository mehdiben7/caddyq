struct TLS: Codable {
    let resumed: Bool
    let version, cipherSuite: Int
    let proto, serverName: String

    enum CodingKeys: String, CodingKey {
        case resumed, version
        case cipherSuite = "cipher_suite"
        case proto
        case serverName = "server_name"
    }
}