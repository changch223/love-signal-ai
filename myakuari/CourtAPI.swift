//
//  CourtAPI.swift
//  myakuari
//
//  審理と陪審の通信
//

import Foundation

enum CourtAPI {
    enum Failure: Error {
        case network, rateLimited, blocked, unavailable, notFound

        var messageKey: String {
            switch self {
            case .network:     return "error_network"
            case .rateLimited: return "error_rate_limited"
            case .blocked:     return "error_cannot_judge"
            case .unavailable, .notFound: return "error_service_unavailable"
            }
        }
    }

    private static let base = URL(string: "https://gemini-api-key-proxy-731897587704.us-central1.run.app")!

    #if DEBUG
    /// 画面の自動テスト用。通信せず、決まった答えを返す
    private static let isFixture = ProcessInfo.processInfo.environment["COURT_FIXTURE"] == "1"
    #endif

    static var language: String { Bundle.main.preferredLocalizations.first ?? "en" }

    static func trialBody(lines: [ChatLine], names: [String], note: String, previousScore: Int?) -> [String: Any] {
        var body: [String: Any] = [
            "lang": language,
            "messages": lines.map { ["who": $0.who.rawValue, "text": Transcript.masked($0.text, names: names)] },
            "note": Transcript.masked(note, names: names),
        ]
        if let previousScore { body["previous_score"] = previousScore }
        return body
    }

    static func hold(lines: [ChatLine], names: [String], note: String, previousScore: Int?) async throws -> Verdict {
        #if DEBUG
        if isFixture {
            try await Task.sleep(for: .seconds(1))
            return Sample.verdictForJury
        }
        #endif
        let data = try await send("POST", "v1/trial",
                                  body: trialBody(lines: lines, names: names, note: note, previousScore: previousScore))
        return try decode(data)
    }

    static func juryIsAvailable() async -> Bool {
        #if DEBUG
        if isFixture { return true }
        #endif
        struct Config: Decodable { let jury: Bool }
        guard let data = try? await send("GET", "v1/config"),
              let config = try? JSONDecoder().decode(Config.self, from: data) else { return false }
        return config.jury
    }

    static func openJury(token: String) async throws -> JuryTicket {
        #if DEBUG
        if isFixture {
            return JuryTicket(id: "fixture", url: Links.store, owner_key: "k",
                              expires_at: Int(Date().timeIntervalSince1970) + 7 * 86400)
        }
        #endif
        return try decode(try await send("POST", "v1/jury", body: ["jury_token": token]))
    }

    static func votes(_ ticket: JuryTicket) async throws -> JuryVotes {
        #if DEBUG
        if isFixture { return JuryVotes(yes: 2, maybe: 1, no: 0) }
        #endif
        return try decode(try await send("GET", "v1/jury/\(ticket.id)"))
    }

    static func closeJury(_ ticket: JuryTicket) async throws {
        _ = try await send("DELETE", "v1/jury/\(ticket.id)", ownerKey: ticket.owner_key)
    }

    private static func decode<T: Decodable>(_ data: Data) throws -> T {
        do { return try JSONDecoder().decode(T.self, from: data) } catch { throw Failure.unavailable }
    }

    private static func send(_ method: String, _ path: String, body: [String: Any]? = nil,
                             ownerKey: String? = nil) async throws -> Data {
        var request = URLRequest(url: base.appending(path: path))
        request.httpMethod = method
        request.timeoutInterval = 90
        request.setValue("Bearer \(Secrets.apiAuthorizationKey)", forHTTPHeaderField: "Authorization")
        if let ownerKey { request.setValue(ownerKey, forHTTPHeaderField: "X-Owner-Key") }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        let data: Data, response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw Failure.network
        }
        switch (response as? HTTPURLResponse)?.statusCode ?? 0 {
        case 200..<300: return data
        case 404: throw Failure.notFound
        case 422: throw Failure.blocked
        case 429: throw Failure.rateLimited
        default: throw Failure.unavailable
        }
    }
}
