import Foundation

/// How far along the learning path a lesson sits.
enum LessonLevel: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Going Further"
}

/// One piece of a lesson page.
enum LessonBlock: Hashable {
    case heading(String)
    /// Supports inline Markdown such as **bold** and `code`.
    case text(String)
    case code(String, caption: String? = nil)
    case tip(String)
    case warning(String)
}

struct QuizQuestion: Identifiable, Hashable {
    let id = UUID()
    let prompt: String
    let code: String?
    let options: [String]
    let answerIndex: Int
    let explanation: String

    init(_ prompt: String, code: String? = nil, options: [String], answer: Int, explanation: String) {
        precondition(options.indices.contains(answer), "Answer index out of range for: \(prompt)")
        self.prompt = prompt
        self.code = code
        self.options = options
        self.answerIndex = answer
        self.explanation = explanation
    }

    /// The same question with its options in a random order.
    func withShuffledOptions() -> QuizQuestion {
        let order = options.indices.shuffled()
        return QuizQuestion(
            prompt,
            code: code,
            options: order.map { options[$0] },
            answer: order.firstIndex(of: answerIndex) ?? 0,
            explanation: explanation
        )
    }
}

struct Lesson: Identifiable, Hashable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let symbol: String
    let level: LessonLevel
    let minutes: Int
    let blocks: [LessonBlock]
    let quiz: [QuizQuestion]

    static func == (lhs: Lesson, rhs: Lesson) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct GlossaryTerm: Identifiable, Hashable {
    var id: String { term }
    let term: String
    let definition: String
    let lessonID: String?
}
