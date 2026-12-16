# RustPath — learn Rust on your iPhone

A SwiftUI app for iPhone and iPad that teaches the Rust programming language through short lessons, highlighted code examples and quizzes.

## Features

- **12 lessons**, from "Hello, Rust" to closures and iterators, grouped into Beginner, Intermediate and Going Further
- **Syntax-highlighted Rust code** with a copy button
- **A quiz for every lesson** (3 questions). Get 2 of 3 right and the lesson is marked complete
- **Practice mode**: a random mix of 5–20 questions from across the course, with the answers shuffled
- **Glossary** of Rust terms you can search, linking back to the lesson that covers each one
- **Progress tab** with quiz scores and a reset button. Progress is saved on the device

## Requirements

- Xcode 16 or later (free from the Mac App Store)
- iOS 17 or later

## Running it

1. Install Xcode from the Mac App Store and open it once to finish setup.
2. Double-click `RustPath.xcodeproj`.
3. Pick an iPhone simulator at the top of the window and press **⌘R**.

To run it on your own iPhone, select the **RustPath** target → **Signing & Capabilities**, choose your Apple ID team, and change the bundle identifier `com.example.RustPath` to something unique.

## Project layout

```
RustPath/
  App/        App entry point and colours
  Models/     Lesson, LessonBlock, QuizQuestion, GlossaryTerm
  Data/       Lesson content and glossary (add lessons here)
  Store/      ProgressStore: completed lessons and scores, saved in UserDefaults
  Views/      SwiftUI screens, the code block and the Rust syntax highlighter
```

The project uses Xcode's synchronized folders, so any new `.swift` file you put in `RustPath/` is picked up automatically.

## Adding a lesson

1. Add a `static let myLesson = Lesson(...)` in one of the `Data/Lessons+*.swift` files. Copy an existing lesson as a template.
2. Add it to `LessonLibrary.all` in `Data/LessonLibrary.swift`.

Lesson pages are built from blocks: `.heading`, `.text` (supports **bold** and `code`), `.code`, `.tip` and `.warning`.

## Still to do

- App icon: add a 1024×1024 PNG to `Assets.xcassets/AppIcon`
