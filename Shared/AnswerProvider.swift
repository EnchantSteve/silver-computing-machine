import Foundation

protocol AnswerProviding {
    func answer(for question: String, settings: CaptureSettings) async throws -> String
}

struct OpenAICompatibleAnswerProvider: AnswerProviding {
    func answer(for question: String, settings: CaptureSettings) async throws -> String {
        guard !settings.apiKey.isEmpty else { throw AnswerError.missingAPIKey }
        guard let url = URL(string: settings.endpoint) else { throw AnswerError.invalidEndpoint }

        let requestBody = ChatRequest(
            model: settings.model,
            messages: [
                ChatMessage(role: "system", content: settings.systemPrompt),
                ChatMessage(role: "user", content: question)
            ],
            temperature: 0.2
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw AnswerError.badStatus(-1)
        }
        guard (200..<300).contains(http.statusCode) else {
            throw AnswerError.badStatus(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        return decoded.choices.first?.message.content
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}

struct DefaultAnswerProvider: AnswerProviding {
    func answer(for question: String, settings: CaptureSettings) async throws -> String {
        if let match = QuestionBank.shared.match(question) {
            return match.answerText
        }
        guard !settings.apiKey.isEmpty else {
            throw AnswerError.questionNotFound
        }
        return try await OpenAICompatibleAnswerProvider()
            .answer(for: question, settings: settings)
    }
}

enum AnswerError: LocalizedError {
    case missingAPIKey
    case invalidEndpoint
    case badStatus(Int)
    case questionNotFound

    var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "尚未填写 API Key"
        case .invalidEndpoint: return "接口地址不合法"
        case .badStatus(let code): return "接口返回状态码 \(code)"
        case .questionNotFound: return "题库未匹配到该题目，且未配置在线接口"
        }
    }
}

private struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let temperature: Double
}

private struct ChatMessage: Codable {
    let role: String
    let content: String
}

private struct ChatResponse: Codable {
    let choices: [Choice]

    struct Choice: Codable {
        let message: ChatMessage
    }
}
