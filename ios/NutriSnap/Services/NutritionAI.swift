import Foundation
import UIKit

nonisolated struct NutritionResult: Codable, Sendable {
    let name: String
    let emoji: String
    let servingSize: String
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let fiber: Double
    let sugar: Double
    let sodium: Double
    let saturatedFat: Double
    let potassium: Double
    let ingredients: [String]
    let insight: String
}

nonisolated enum NutritionAIError: Error, Sendable {
    case invalidResponse
    case network(String)
}

nonisolated struct NutritionAI: Sendable {
    static let shared = NutritionAI()

    @MainActor
    private func baseURL() -> String {
        let v = Config.EXPO_PUBLIC_TOOLKIT_URL
        if v.isEmpty { return "https://toolkit.rork.com" }
        return v
    }

    private var systemPrompt: String {
        """
        You are a precise nutrition expert. Given a description of a meal (text and/or image), \
        return a single JSON object with estimated nutrition. Use realistic values. \
        Keep the name short and friendly. Emoji must be ONE single food emoji. \
        The insight must be ONE friendly, encouraging sentence (<= 110 chars) about the meal — \
        not generic health advice. Units: calories (kcal), protein/carbs/fat/fiber/sugar/saturatedFat in grams, sodium/potassium in mg.
        Respond with ONLY raw JSON, no markdown, no commentary.
        Schema:
        {
          "name": string,
          "emoji": string,
          "servingSize": string,
          "calories": number,
          "protein": number,
          "carbs": number,
          "fat": number,
          "fiber": number,
          "sugar": number,
          "sodium": number,
          "saturatedFat": number,
          "potassium": number,
          "ingredients": [string],
          "insight": string
        }
        """
    }

    func analyze(text: String?, image: UIImage?) async throws -> NutritionResult {
        let base = await baseURL()
        guard let url = URL(string: base.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/text/llm/") else {
            throw NutritionAIError.invalidResponse
        }

        var userContent: [[String: Any]] = []
        if let text = text, !text.isEmpty {
            userContent.append(["type": "text", "text": text])
        } else {
            userContent.append(["type": "text", "text": "Analyze this meal."])
        }
        if let image = image, let data = Self.downscaledJPEG(image, maxDimension: 1024, quality: 0.55) {
            let b64 = data.base64EncodedString()
            userContent.append(["type": "image", "image": "data:image/jpeg;base64,\(b64)"])
        }

        let body: [String: Any] = [
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userContent]
            ]
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        req.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NutritionAIError.network("Bad response")
        }

        // Response format: { "completion": "..." }
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let completion = (json?["completion"] as? String) ?? (json?["text"] as? String) ?? ""

        let cleaned = extractJSON(from: completion)
        guard let jsonData = cleaned.data(using: .utf8) else {
            throw NutritionAIError.invalidResponse
        }
        do {
            return try JSONDecoder().decode(NutritionResult.self, from: jsonData)
        } catch {
            throw NutritionAIError.invalidResponse
        }
    }

    func generateMealImage(prompt: String) async -> UIImage? {
        let base = await baseURL()
        guard let url = URL(string: base.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/images/generate/") else {
            return nil
        }
        let fullPrompt = "A beautiful appetizing overhead photo of \(prompt), served on a clean light plate, soft natural lighting, food photography, minimal background, shallow depth of field"
        let body: [String: Any] = ["prompt": fullPrompt, "size": "1024x1024"]
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        req.timeoutInterval = 60
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return nil }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let img = json["image"] as? [String: Any],
                  let b64 = img["base64Data"] as? String,
                  let imgData = Data(base64Encoded: b64),
                  let ui = UIImage(data: imgData) else { return nil }
            return ui
        } catch {
            return nil
        }
    }

    private static func downscaledJPEG(_ image: UIImage, maxDimension: CGFloat, quality: CGFloat) -> Data? {
        let size = image.size
        let longest = max(size.width, size.height)
        let scale = longest > maxDimension ? maxDimension / longest : 1.0
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: quality)
    }

    private func extractJSON(from text: String) -> String {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("```") {
            if let r = s.range(of: "```json") { s.removeSubrange(s.startIndex..<r.upperBound) }
            else if let r = s.range(of: "```") { s.removeSubrange(s.startIndex..<r.upperBound) }
            if let r = s.range(of: "```", options: .backwards) { s.removeSubrange(r.lowerBound..<s.endIndex) }
        }
        if let start = s.firstIndex(of: "{"), let end = s.lastIndex(of: "}") {
            return String(s[start...end])
        }
        return s
    }
}
