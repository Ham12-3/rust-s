import SwiftUI

/// Mixed quizzes drawn from many lessons, with shuffled answers.
struct PracticeView: View {
    @Environment(ProgressStore.self) private var store

    @State private var onlyCompleted = false
    @State private var questionCount = 10
    @State private var session: PracticeSession?

    private struct PracticeSession: Identifiable {
        let id = UUID()
        let questions: [QuizQuestion]
    }

    private var pool: [QuizQuestion] {
        LessonLibrary.all
            .filter { !onlyCompleted || store.isCompleted($0) }
            .flatMap(\.quiz)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "dice.fill")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.rust)
                        Text("Mixed practice")
                            .font(.title2.bold())
                        Text("Random questions from across the course, with the answers shuffled each time.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                Section("Settings") {
                    Toggle("Only lessons I've completed", isOn: $onlyCompleted)
                    Stepper("Questions: \(questionCount)", value: $questionCount, in: 5...20, step: 5)
                    LabeledContent("Available questions", value: "\(pool.count)")
                }

                Section {
                    Button {
                        start()
                    } label: {
                        Label("Start practice", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(pool.isEmpty)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                } footer: {
                    if pool.isEmpty {
                        Text("Complete a lesson first, or turn off \"Only lessons I've completed\".")
                    }
                }

                Section("Your practice") {
                    LabeledContent("Sessions played", value: "\(store.practiceRuns)")
                    LabeledContent("Best score", value: store.practiceRuns == 0 ? "–" : "\(store.practiceBestPercent)%")
                }
            }
            .navigationTitle("Practice")
            .fullScreenCover(item: $session) { session in
                QuizView(title: "Practice", questions: session.questions) { correct in
                    store.recordPractice(correct: correct, total: session.questions.count)
                }
            }
        }
    }

    private func start() {
        let questions = pool
            .shuffled()
            .prefix(questionCount)
            .map { $0.withShuffledOptions() }
        guard !questions.isEmpty else { return }
        session = PracticeSession(questions: Array(questions))
    }
}

#Preview {
    PracticeView()
        .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
