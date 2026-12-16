import SwiftUI

struct LessonListView: View {
    @Environment(ProgressStore.self) private var store
    @State private var path = LaunchScreen.initialLessonPath
    private let lessons = LessonLibrary.all

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    ProgressHeader(
                        completed: store.completedLessons.count,
                        total: lessons.count,
                        next: LessonLibrary.nextLesson(completed: store.completedLessons)
                    )
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                ForEach(LessonLevel.allCases, id: \.self) { level in
                    let items = lessons.filter { $0.level == level }
                    if !items.isEmpty {
                        Section(level.rawValue) {
                            ForEach(items) { lesson in
                                NavigationLink(value: lesson) {
                                    LessonRow(lesson: lesson, isCompleted: store.isCompleted(lesson))
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Learn Rust")
            .navigationDestination(for: Lesson.self) { lesson in
                LessonDetailView(lesson: lesson)
            }
        }
    }
}

private struct ProgressHeader: View {
    let completed: Int
    let total: Int
    let next: Lesson?

    private var fraction: Double {
        total == 0 ? 0 : Double(completed) / Double(total)
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Theme.rust.opacity(0.2), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(Theme.rust, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: fraction)
                Text("\(Int((fraction * 100).rounded()))%")
                    .font(.subheadline.bold())
                    .monospacedDigit()
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(completed) of \(total) lessons complete")
                    .font(.headline)
                if let next {
                    Text("Up next: \(next.title)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("You've finished every lesson. 🦀")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }
}

private struct LessonRow: View {
    let lesson: Lesson
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: lesson.symbol)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(isCompleted ? Color.green : Theme.rust, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(lesson.number). \(lesson.title)")
                    .font(.headline)
                Text(lesson.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(lesson.minutes) min read")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 0)

            if isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .accessibilityLabel("Completed")
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    LessonListView()
        .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
