//
//  APIClient.swift
//  Thin async client over the FastAPI backend.
//
//  Base URL: the iOS Simulator shares the Mac's network, so localhost works.
//  On a physical device, set baseURL to the Mac's LAN IP (e.g. http://192.168.x.x:8000)
//  and make sure both are on the same Wi-Fi.
//

import Foundation

enum APIConfig {
    /// Override at runtime if needed (e.g. for a device on the LAN).
    static var baseURL = URL(string: "http://localhost:8000")!
}

struct APIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

struct APIClient {
    static let shared = APIClient()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }()

    // MARK: - Public endpoints

    func preview(rc: String, currentKm: Int?) async throws -> PreviewReport {
        var body: [String: Any] = ["rc": rc]
        if let currentKm { body["current_km"] = currentKm }
        return try await post("/lookup/preview", json: body)
    }

    func initiate(rc: String, phone: String) async throws -> InitiateResponse {
        try await post("/verify/initiate", json: ["rc": rc, "phone": phone])
    }

    func confirm(rc: String, otp: String) async throws -> FullReport {
        try await post("/verify/confirm", json: ["rc": rc, "otp": otp])
    }

    func sharedReport(token: String) async throws -> FullReport {
        try await get("/report/\(token)")
    }

    // MARK: - Transport

    private func post<T: Decodable>(_ path: String, json: [String: Any]) async throws -> T {
        var req = URLRequest(url: APIConfig.baseURL.appendingPathComponent(path))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: json)
        return try await send(req)
    }

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let req = URLRequest(url: APIConfig.baseURL.appendingPathComponent(path))
        return try await send(req)
    }

    private func send<T: Decodable>(_ req: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: req)
        } catch {
            throw APIError(message: "Couldn't reach the server. Is the backend running at \(APIConfig.baseURL.absoluteString)?")
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError(message: "Unexpected response from the server.")
        }
        guard (200...299).contains(http.statusCode) else {
            throw APIError(message: Self.detail(from: data) ?? "Request failed (\(http.statusCode)).")
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError(message: "Couldn't read the server's response.")
        }
    }

    /// FastAPI errors come back as {"detail": "..."}.
    private static func detail(from data: Data) -> String? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        if let s = obj["detail"] as? String { return s }
        if let arr = obj["detail"] as? [[String: Any]],
           let msg = arr.first?["msg"] as? String { return msg }
        return nil
    }
}
