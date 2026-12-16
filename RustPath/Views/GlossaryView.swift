import SwiftUI

struct GlossaryView: View {
    @State private var searchText = ""

    private var results: [GlossaryTerm] {
        let terms = Glossary.terms.sorted { $0.term.localizedCaseInsensitiveCompare($1.term) == .orderedAscending }
        guard !searchText.isEmpty else { return terms }
        return terms.filter {
            $0.term.localizedCaseInsensitiveContains(searchText)
                || $0.definition.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(results) { term in
                VStack(alignment: .leading, spacing: 6) {
                    Text(term.term)
                        .font(.headline)
                        .foregroundStyle(Theme.rust)
                    Text(term.definition)
                        .font(.subheadline)
                    if let lessonID = term.lessonID, let lesson = LessonLibrary.lesson(id: lessonID) {
                        NavigationLink(value: lesson) {
                            Label("Lesson \(lesson.number): \(lesson.title)", systemImage: "book")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .overlay {
                if results.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                }
            }
            .searchable(text: $searchText, prompt: "Search terms")
            .navigationTitle("Glossary")
            .navigationDestination(for: Lesson.self) { lesson in
                LessonDetailView(lesson: lesson)
            }
        }
    }
}

#Preview {
    GlossaryView()
        .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
