import SwiftUI

struct LessonDetailView: View {
    let lesson: Lesson

    @Environment(ProgressStore.self) private var store
    @State private var showingQuiz = LaunchScreen.opensQuiz

    private var nextLesson: Lesson? {
        LessonLibrary.all.first { $0.number == lesson.number + 1 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                ForEach(Array(lesson.blocks.enumerated()), id: \.offset) { _, block in
                    LessonBlockView(block: block)
                }

                quizCard
                    .padding(.top, 8)

                if let nextLesson {
                    NavigationLink(value: nextLesson) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Next lesson")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(nextLesson.title)
                                    .font(.headline)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.toggleCompleted(lesson)
                } label: {
                    Image(systemName: store.isCompleted(lesson) ? "checkmark.circle.fill" : "circle")
                }
                .accessibilityLabel(store.isCompleted(lesson) ? "Mark as not complete" : "Mark as complete")
            }
        }
        .fullScreenCover(isPresented: $showingQuiz) {
            QuizView(title: "\(lesson.title) Quiz", questions: lesson.quiz) { correct in
                _ = store.recordQuiz(for: lesson, correct: correct)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("Lesson \(lesson.number)")
                Text("·")
                Text(lesson.level.rawValue)
                Text("·")
                Text("\(lesson.minutes) min")
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.rust)

            Text(lesson.title)
                .font(.largeTitle.bold())
            Text(lesson.subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
    }

    private var quizCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Check your understanding", systemImage: "questionmark.bubble.fill")
                .font(.headline)

            if let best = store.bestScore(for: lesson) {
                Text("Best score: \(best) of \(lesson.quiz.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("\(lesson.quiz.count) quick questions. Get \(passMark) right to complete the lesson.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                showingQuiz = true
            } label: {
                Text(store.bestScore(for: lesson) == nil ? "Take the quiz" : "Retake the quiz")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .background(Theme.rust.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var passMark: Int {
        Int((Double(lesson.quiz.count) * ProgressStore.passThreshold).rounded(.up))
    }
}

#Preview {
    NavigationStack {
        LessonDetailView(lesson: LessonLibrary.ownership)
    }
    .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
