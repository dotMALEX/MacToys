import Foundation

/// Swift has no official Anthropic SDK, so this talks to the Messages API
/// directly over HTTPS rather than wrapping a client library.
enum ClaudeModel: String, CaseIterable, Identifiable {
    case opus = "claude-opus-4-8"
    case sonnet = "claude-sonnet-5"
    case haiku = "claude-haiku-4-5"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .opus: return "Opus 4.8 (most capable)"
        case .sonnet: return "Sonnet 5 (balanced)"
        case .haiku: return "Haiku 4.5 (fastest)"
        }
    }
}

enum ClaudeAPIError: Error, LocalizedError {
    case missingAPIKey
    case requestFailed(String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "No Anthropic API key configured."
        case .requestFailed(let message): return message
        case .invalidResponse: return "Received an unexpected response from the API."
        }
    }
}

enum ClaudeAPIClient {
    private static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    static func transform(text: String, instruction: String, apiKey: String, model: ClaudeModel) async throws -> String {
        guard !apiKey.isEmpty else { throw ClaudeAPIError.missingAPIKey }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let prompt = """
        Rewrite the clipboard text below according to the instruction. Return only the rewritten text \
        — no commentary, no explanation, no markdown code fences, no leading or trailing quotes.

        Instruction: \(instruction)

        Clipboard text:
        \(text)
        """

        let body: [String: Any] = [
            "model": model.rawValue,
            "max_tokens": 4096,
            "output_config": ["effort": "medium"],
            "messages": [["role": "user", "content": prompt]],
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ClaudeAPIError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            let message = ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])
                .flatMap { $0["error"] as? [String: Any] }
                .flatMap { $0["message"] as? String }
            throw ClaudeAPIError.requestFailed(message ?? "HTTP \(http.statusCode)")
        }

        struct MessageResponse: Decodable {
            struct ContentBlock: Decodable {
                let type: String
                let text: String?
            }
            let content: [ContentBlock]
            let stop_reason: String?
        }

        let decoded = try JSONDecoder().decode(MessageResponse.self, from: data)
        if decoded.stop_reason == "refusal" {
            throw ClaudeAPIError.requestFailed("The request was declined.")
        }
        let text = decoded.content.filter { $0.type == "text" }.compactMap(\.text).joined()
        guard !text.isEmpty else { throw ClaudeAPIError.invalidResponse }
        return text
    }
}
