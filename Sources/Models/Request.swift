struct Request: Codable {
    let remoteIP, remotePort, clientIP, proto: String
    let method, host, uri: String
    let headers: [String: [String]]
    let tls: TLS

    enum CodingKeys: String, CodingKey {
        case remoteIP = "remote_ip"
        case remotePort = "remote_port"
        case clientIP = "client_ip"
        case proto, method, host, uri, headers, tls
    }
}