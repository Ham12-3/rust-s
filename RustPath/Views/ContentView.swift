import SwiftUI

enum AppTab: String, Hashable {
    case learn, practice, glossary, progress
}

/// Lets automated screenshots open the app on a given screen, e.g. `-screen practice`.
/// Launch arguments of the form `-key value` are readable through UserDefaults.
enum LaunchScreen {
    static var value: String? { UserDefaults.standard.string(forKey: "screen") }

    static var initialTab: AppTab {
        switch value {
        case "practice": return .practice
        case "glossary": return .glossary
        case "progress": return .progress
        default: return .learn
        }
    }

    /// Opens a lesson straight away for the "lesson" and "quiz" screens.
    static var initialLessonPath: [Lesson] {
        (value == "lesson" || value == "quiz") ? [LessonLibrary.ownership] : []
    }

    static var opensQuiz: Bool { value == "quiz" }
}

struct ContentView: View {
    @State private var selectedTab = LaunchScreen.initialTab

    var body: some View {
        TabView(selection: $selectedTab) {
            LessonListView()
                .tabItem { Label("Learn", systemImage: "book") }
                .tag(AppTab.learn)

            PracticeView()
                .tabItem { Label("Practice", systemImage: "checkmark.seal") }
                .tag(AppTab.practice)

            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "text.book.closed") }
                .tag(AppTab.glossary)

            StatsView()
                .tabItem { Label("Progress", systemImage: "chart.bar") }
                .tag(AppTab.progress)
        }
    }
}

#Preview {
    ContentView()
        .environment(ProgressStore(defaults: UserDefaults(suiteName: "preview") ?? .standard))
        .tint(Theme.rust)
}
