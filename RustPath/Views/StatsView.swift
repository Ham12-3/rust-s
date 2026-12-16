import SwiftUI

struct StatsView: View {
    @Environment(ProgressStore.self) private var store
    @State private var confirmingReset = false

    private let lessons = LessonLibrary.all

    private var quizzesTaken: Int { store.bestScores.count }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        StatTile(value: "\(store.completedLessons.count)/\(lessons.count)", label: "Lessons", symbol: "book.fill")
                        StatTile(value: "\(quizzesTaken)", label: "Quizzes", symbol: "checkmark.seal.fill")
                        StatTile(value: store.practiceRuns == 0 ? "–" : "\(store.practiceBestPercent)%", label: "Best practice", symbol: "dice.fill")
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                Section("Quiz scores") {
                    ForEach(lessons) { lesson in
                        HStack {
                            Text("\(lesson.number). \(lesson.title)")
                            Spacer()
                            if let best = store.bestScore(for: lesson) {
                                Text("\(best)/\(lesson.quiz.count)")
                                    .monospacedDigit()
                                    .foregroundStyle(best == lesson.quiz.count ? .green : .secondary)
                            } else {
                                Text("Not taken")
                                    .foregroundStyle(.tertiary)
                            }
                            if store.isCompleted(lesson) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .accessibilityLabel("Completed")
                            }
                        }
                        .font(.subheadline)
                    }
                }

                Section {
                    Button("Reset all progress", role: .destructive) {
                        confirmingReset = true
                    }
                } footer: {
                    Text("Progress is saved on this device only.")
                }
            }
            .navigationTitle("Progress")
            .confirmationDialog("Reset all progress?", isPresented: $confirmingReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { store.reset() }
            } message: {
                Text("Completed lessons, quiz scores and practice stats will be cleared. This can't be undone.")
            }
        }
    }
}

private struct StatTile: View {
    let value: String
    let label: String
    let symbol: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.rust)
                .accessibilityHidden(true)
            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    StatsView()
        .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
