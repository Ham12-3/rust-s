import Foundation

/// All lessons in the app, in the order they should be learned.
enum LessonLibrary {
    static let all: [Lesson] = [
        hello, variables, types, controlFlow,
        ownership, borrowing, structs, enums,
        collections, errors, traits, iterators,
    ]

    static func lesson(id: String) -> Lesson? {
        all.first { $0.id == id }
    }

    /// The first lesson that isn't completed yet, if any.
    static func nextLesson(completed: Set<String>) -> Lesson? {
        all.first { !completed.contains($0.id) }
    }
}
