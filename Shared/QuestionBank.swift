import Foundation

struct Question: Codable {
    let q: String
    let a: [String]
    let ans: String
}

struct QuestionMatch {
    let question: String
    let answerText: String
    let score: Double
}

final class QuestionBank {
    static let shared = QuestionBank()

    private let questions: [Question]

    init() {
        questions = Self.load()
    }

    func match(_ ocrText: String) -> QuestionMatch? {
        let needle = Self.normalize(ocrText)
        guard needle.count >= 6 else { return nil }

        var best: (question: Question, score: Double)?
        for question in questions {
            let hay = Self.normalize(question.q)
            let score = Self.score(needle: needle, haystack: hay)
            if score > (best?.score ?? 0) {
                best = (question, score)
            }
        }

        guard let best, best.score >= 0.55 else { return nil }
        return QuestionMatch(
            question: best.question.q,
            answerText: Self.answerText(for: best.question),
            score: best.score
        )
    }

    private static func load() -> [Question] {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "jsonl"),
              let text = try? String(contentsOf: url, encoding: .utf8)
        else { return [] }

        let decoder = JSONDecoder()
        return text
            .split(separator: "\n")
            .compactMap { line -> Question? in
                let cleaned = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\u{FEFF}"))
                guard !cleaned.isEmpty else { return nil }
                return try? decoder.decode(Question.self, from: Data(cleaned.utf8))
            }
    }

    private static func answerText(for question: Question) -> String {
        let letter = question.ans.trimmingCharacters(in: .whitespacesAndNewlines)
        if let option = question.a.first(where: { $0.hasPrefix(letter) }) {
            return option
        }
        return letter
    }

    private static func normalize(_ text: String) -> String {
        let remove = CharacterSet.whitespacesAndNewlines
            .union(.punctuationCharacters)
            .union(.symbols)
            .union(CharacterSet(charactersIn: "\u{FEFF}"))
        return String(text.lowercased().unicodeScalars.filter { !remove.contains($0) })
    }

    private static func score(needle: String, haystack: String) -> Double {
        if needle == haystack { return 1.0 }
        if needle.contains(haystack) {
            return 0.96 * Double(haystack.count) / Double(max(needle.count, 1))
        }
        if haystack.contains(needle) {
            return 0.90 * Double(needle.count) / Double(max(haystack.count, 1))
        }
        return jaccard(needle, haystack) * 0.85
    }

    private static func jaccard(_ lhs: String, _ rhs: String) -> Double {
        let a = bigrams(lhs)
        let b = bigrams(rhs)
        guard !a.isEmpty, !b.isEmpty else { return 0 }
        return Double(a.intersection(b).count) / Double(a.union(b).count)
    }

    private static func bigrams(_ text: String) -> Set<String> {
        let chars = Array(text)
        guard chars.count > 1 else { return Set([text]) }
        return Set(zip(chars, chars.dropFirst()).map { String([$0.0, $0.1]) })
    }
}
