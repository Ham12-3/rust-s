import Foundation
import Observation

/// Keeps track of which lessons are done and quiz results, saved in UserDefaults.
@Observable
final class ProgressStore {
    /// A lesson counts as complete once its quiz is passed with at least this share of correct answers.
    static let passThreshold = 2.0 / 3.0

    private(set) var completedLessons: Set<String> = []
    private(set) var bestScores: [String: Int] = [:]
    private(set) var practiceRuns = 0
    private(set) var practiceBestPercent = 0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let storageKey = "rustpath.progress.v1"

    private struct Snapshot: Codable {
        var completedLessons: [String]
        var bestScores: [String: Int]
        var practiceRuns: Int
        var practiceBestPercent: Int
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    // MARK: Lessons

    func isCompleted(_ lesson: Lesson) -> Bool {
        completedLessons.contains(lesson.id)
    }

    func toggleCompleted(_ lesson: Lesson) {
        if completedLessons.contains(lesson.id) {
            completedLessons.remove(lesson.id)
        } else {
            completedLessons.insert(lesson.id)
        }
        save()
    }

    func bestScore(for lesson: Lesson) -> Int? {
        bestScores[lesson.id]
    }

    /// Records a lesson quiz result. Returns true if the quiz was passed.
    @discardableResult
    func recordQuiz(for lesson: Lesson, correct: Int) -> Bool {
        bestScores[lesson.id] = max(bestScores[lesson.id] ?? 0, correct)
        let total = max(lesson.quiz.count, 1)
        let passed = Double(correct) / Double(total) >= Self.passThreshold
        if passed {
            completedLessons.insert(lesson.id)
        }
        save()
        return passed
    }

    // MARK: Practice

    func recordPractice(correct: Int, total: Int) {
        guard total > 0 else { return }
        practiceRuns += 1
        let percent = Int((Double(correct) / Double(total) * 100).rounded())
        practiceBestPercent = max(practiceBestPercent, percent)
        save()
    }

    // MARK: Totals

    func completionFraction(total: Int) -> Double {
        guard total > 0 else { return 0 }
        return Double(completedLessons.count) / Double(total)
    }

    func reset() {
        completedLessons = []
        bestScores = [:]
        practiceRuns = 0
        practiceBestPercent = 0
        save()
    }

    // MARK: Persistence

    private func load() {
        guard
            let data = defaults.data(forKey: storageKey),
            let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }
        completedLessons = Set(snapshot.completedLessons)
        bestScores = snapshot.bestScores
        practiceRuns = snapshot.practiceRuns
        practiceBestPercent = snapshot.practiceBestPercent
    }

    private func save() {
        let snapshot = Snapshot(
            completedLessons: completedLessons.sorted(),
            bestScores: bestScores,
            practiceRuns: practiceRuns,
            practiceBestPercent: practiceBestPercent
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: storageKey)
        }
    }
}
