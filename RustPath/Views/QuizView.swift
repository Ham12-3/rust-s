import SwiftUI

/// A full-screen multiple-choice quiz. Calls `onFinish` with the number of correct answers.
struct QuizView: View {
    let title: String
    let questions: [QuizQuestion]
    var onFinish: (Int) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var selected: Int?
    @State private var correctCount = 0
    @State private var finished = false

    var body: some View {
        NavigationStack {
            Group {
                if questions.isEmpty {
                    ContentUnavailableView("No questions yet", systemImage: "questionmark.circle",
                                           description: Text("Complete some lessons first."))
                } else if finished {
                    results
                } else {
                    questionPage(questions[index])
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    // MARK: Question

    private func questionPage(_ question: QuizQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ProgressView(value: Double(index), total: Double(questions.count))
                    .tint(Theme.rust)

                Text("Question \(index + 1) of \(questions.count)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Text(LessonBlockView.markdown(question.prompt))
                    .font(.title3.bold())
                    .fixedSize(horizontal: false, vertical: true)

                if let code = question.code {
                    CodeBlockView(code: code)
                }

                VStack(spacing: 10) {
                    ForEach(Array(question.options.enumerated()), id: \.offset) { optionIndex, option in
                        optionButton(option, at: optionIndex, for: question)
                    }
                }

                if let selected {
                    explanation(for: question, wasCorrect: selected == question.answerIndex)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))

                    Button {
                        advance()
                    } label: {
                        Text(index + 1 < questions.count ? "Next question" : "See results")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .padding()
            .animation(.easeInOut(duration: 0.2), value: selected)
        }
        .id(index) // reset scroll position for each question
    }

    private func optionButton(_ option: String, at optionIndex: Int, for question: QuizQuestion) -> some View {
        let state = optionState(optionIndex, question)
        return Button {
            guard selected == nil else { return }
            selected = optionIndex
            if optionIndex == question.answerIndex {
                correctCount += 1
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(LessonBlockView.markdown(option))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let symbol = state.symbol {
                    Image(systemName: symbol)
                        .foregroundStyle(state.color)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(state.color.opacity(state == .neutral ? 0.0 : 0.12),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .background(Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(state == .neutral ? Color.clear : state.color, lineWidth: 1.5)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(selected == nil ? "Choose this answer" : "")
        .accessibilityValue(state.accessibilityValue)
    }

    private func explanation(for question: QuizQuestion, wasCorrect: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(wasCorrect ? "Correct!" : "Not quite", systemImage: wasCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.headline)
                .foregroundStyle(wasCorrect ? .green : .red)
            Text(LessonBlockView.markdown(question.explanation))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func advance() {
        if index + 1 < questions.count {
            index += 1
            selected = nil
        } else {
            finished = true
            onFinish(correctCount)
        }
    }

    // MARK: Results

    private var results: some View {
        let fraction = Double(correctCount) / Double(max(questions.count, 1))
        let passed = fraction >= ProgressStore.passThreshold

        return VStack(spacing: 20) {
            Spacer()
            Image(systemName: passed ? "star.circle.fill" : "arrow.counterclockwise.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(passed ? Theme.rust : .secondary)
                .symbolEffect(.bounce, value: finished)

            Text("\(correctCount) of \(questions.count) correct")
                .font(.largeTitle.bold())

            Text(passed ? "Nice work! The compiler would be proud." : "Have another read of the lesson and try again.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Text("Done").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    restart()
                } label: {
                    Text("Try again").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.large)
            .padding()
        }
    }

    private func restart() {
        index = 0
        selected = nil
        correctCount = 0
        finished = false
    }

    // MARK: Option state

    private enum OptionState: Equatable {
        case neutral, correct, wrong, revealedCorrect

        var color: Color {
            switch self {
            case .neutral: return .primary
            case .correct, .revealedCorrect: return .green
            case .wrong: return .red
            }
        }

        var symbol: String? {
            switch self {
            case .neutral: return nil
            case .correct, .revealedCorrect: return "checkmark.circle.fill"
            case .wrong: return "xmark.circle.fill"
            }
        }

        var accessibilityValue: String {
            switch self {
            case .neutral: return ""
            case .correct: return "Your answer, correct"
            case .wrong: return "Your answer, incorrect"
            case .revealedCorrect: return "Correct answer"
            }
        }
    }

    private func optionState(_ optionIndex: Int, _ question: QuizQuestion) -> OptionState {
        guard let selected else { return .neutral }
        if optionIndex == question.answerIndex {
            return selected == optionIndex ? .correct : .revealedCorrect
        }
        return selected == optionIndex ? .wrong : .neutral
    }
}

#Preview {
    QuizView(title: "Ownership Quiz", questions: LessonLibrary.ownership.quiz)
}
