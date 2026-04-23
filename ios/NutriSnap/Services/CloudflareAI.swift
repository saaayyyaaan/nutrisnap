import Foundation
import UIKit

// Cloudflare Worker AI backup integration.
// DISABLED by default. To enable in the future, flip `isEnabled` to `true`
// and point `workerURL` at your deployed Cloudflare Worker endpoint.
//
// Reference Worker (Cloudflare Workers AI):
//
//   export interface Env { AI: Ai; }
//   export default {
//     async fetch(request, env): Promise<Response> {
//       const { messages } = await request.json();
//       const stream = await env.AI.run("@cf/meta/llama-3.2-11b-vision-instruct", {
//         messages, stream: true,
//       });
//       return new Response(stream, { headers: { "content-type": "text/event-stream" } });
//     },
//   } satisfies ExportedHandler<Env>;
//
// API token (kept here for future use, do not ship as-is in production):
//   cfut_j6P5aMJc566dU8L4R0YQUsWcw93MxLhPgqj3pAva26e2b21b
// For production, move this to Config / server-side before enabling.

nonisolated struct CloudflareAI: Sendable {
    static let shared = CloudflareAI()

    /// Master switch. Keep `false` so the app continues using Rork toolkit AI.
    /// Flip to `true` when ready to use Cloudflare Workers AI as the backup provider.
    static let isEnabled: Bool = false

    /// Your deployed Cloudflare Worker URL (e.g. https://nutrisnap-ai.<you>.workers.dev).
    /// Set this before enabling.
    static let workerURL: String = ""

    /// Cloudflare API token — kept for future use. Only sent if `workerURL` requires it.
    static let apiToken: String = "cfut_j6P5aMJc566dU8L4R0YQUsWcw93MxLhPgqj3pAva26e2b21b"

    /// Model served by the Worker.
    static let model: String = "@cf/meta/llama-3.2-11b-vision-instruct"

    /// Non-streaming chat call. Returns the assistant text, or throws on failure.
    /// Currently unused — wired up for when `isEnabled` is flipped on.
    func chat(messages: [[String: Any]]) async throws -> String {
        guard Self.isEnabled else {
            throw NutritionAIError.network("Cloudflare AI is disabled")
        }
        guard let url = URL(string: Self.workerURL), !Self.workerURL.isEmpty else {
            throw NutritionAIError.network("Cloudflare worker URL not configured")
        }

        let body: [String: Any] = [
            "model": Self.model,
            "messages": messages,
            "stream": false
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !Self.apiToken.isEmpty {
            req.setValue("Bearer \(Self.apiToken)", forHTTPHeaderField: "Authorization")
        }
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        req.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NutritionAIError.network("Cloudflare bad response")
        }
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let result = json["result"] as? [String: Any], let text = result["response"] as? String {
                return text
            }
            if let text = json["response"] as? String { return text }
        }
        if let text = String(data: data, encoding: .utf8) { return text }
        throw NutritionAIError.invalidResponse
    }
}
