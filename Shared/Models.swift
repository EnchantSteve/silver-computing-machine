import Foundation
import ActivityKit

struct CaptureSettings: Codable, Hashable {
    var endpoint: String = "https://api.openai.com/v1/chat/completions"
    var apiKey: String = ""
    var model: String = "gpt-4o-mini"
    var systemPrompt: String = "你是一个答题助手。根据题目给出简洁准确的答案，只输出答案本身。"
    var ocrInterval: TimeInterval = 2.0

    static let `default` = CaptureSettings()
}

struct IslandAnswerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var answer: String
        var updatedAt: Date
    }

    var sessionName: String
}
