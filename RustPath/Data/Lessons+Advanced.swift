import Foundation

extension LessonLibrary {
    static let collections = Lesson(
        id: "collections",
        number: 9,
        title: "Collections",
        subtitle: "Vec, String and HashMap",
        symbol: "tray.full",
        level: .advanced,
        minutes: 9,
        blocks: [
            .code(#"""
            let mut numbers: Vec<i32> = Vec::new();
            numbers.push(1);
            numbers.push(2);

            let primes = vec![2, 3, 5, 7];
            let third = primes[2];       // panics if out of range
            let maybe = primes.get(10);  // Option<&i32>: None here
            for p in &primes {
                println!("{p}");
            }
            """#, caption: "Vec<T>"),
            .text("A `Vec<T>` is a growable list. Index with `[]` when you know the position exists, or use `.get()` to receive an `Option` instead of risking a panic."),
            .heading("String"),
            .code(#"""
            let mut s = String::from("Hello");
            s.push_str(", world");
            let len = s.len();               // bytes, not characters
            let upper = s.to_uppercase();
            let joined = format!("{s}! ({len} bytes)");
            """#),
            .text("`String` is an owned, growable UTF-8 buffer, and `&str` is a borrowed view into one. Because text is UTF-8, you can't index a string with `s[0]`; use `.chars()` to walk through characters."),
            .heading("HashMap"),
            .code(#"""
            use std::collections::HashMap;

            let mut scores = HashMap::new();
            scores.insert("blue", 10);
            scores.insert("red", 50);

            *scores.entry("blue").or_insert(0) += 5;

            if let Some(score) = scores.get("red") {
                println!("red: {score}");
            }
            """#),
            .tip("The `entry` API inserts or updates in one step. It's the usual way to count things, like how often each word appears."),
        ],
        quiz: [
            QuizQuestion(
                "What does `v.get(10)` return for a Vec with 3 elements?",
                options: ["0", "A panic", "None", "An empty Vec"],
                answer: 2,
                explanation: "`get` returns an `Option`, which is `None` when the index is out of range."
            ),
            QuizQuestion(
                "Why can't you write `s[0]` on a String?",
                options: [
                    "Strings are immutable",
                    "Strings are UTF-8, so one byte may not be a whole character",
                    "Strings have no length",
                    "Indexing needs unsafe",
                ],
                answer: 1,
                explanation: "A character can take up to 4 bytes in UTF-8, so a byte index might land in the middle of one."
            ),
            QuizQuestion(
                "Which macro creates a Vec with starting values?",
                options: ["vec!", "array!", "list!", "new!"],
                answer: 0,
                explanation: "`vec![1, 2, 3]` creates a `Vec<i32>` holding those three values."
            ),
        ]
    )

    static let errors = Lesson(
        id: "errors",
        number: 10,
        title: "Error Handling",
        subtitle: "panic!, Result and the ? operator",
        symbol: "exclamationmark.triangle",
        level: .advanced,
        minutes: 9,
        blocks: [
            .text("Rust splits errors into two kinds. **Unrecoverable** errors call `panic!` and stop the program. **Recoverable** errors are returned as values of type `Result<T, E>`."),
            .code(#"""
            enum Result<T, E> {
                Ok(T),
                Err(E),
            }
            """#, caption: "From the standard library"),
            .code(#"""
            use std::fs;

            fn main() {
                match fs::read_to_string("notes.txt") {
                    Ok(text) => println!("{text}"),
                    Err(e) => eprintln!("couldn't read the file: {e}"),
                }
            }
            """#),
            .heading("The ? operator"),
            .code(#"""
            use std::num::ParseIntError;

            fn parse_sum(a: &str, b: &str) -> Result<i32, ParseIntError> {
                let x: i32 = a.trim().parse()?;
                let y: i32 = b.trim().parse()?;
                Ok(x + y)
            }
            """#),
            .text("`?` takes the value out of an `Ok`, or returns the `Err` early from the current function. Error handling stays short without being hidden."),
            .warning("`unwrap()` and `expect(\"message\")` panic on `Err` or `None`. They're fine for quick experiments and tests, but prefer `?` or `match` in real code."),
        ],
        quiz: [
            QuizQuestion(
                "What does `?` do with an `Err` value?",
                options: ["Ignores it", "Panics", "Returns the error from the current function", "Turns it into None"],
                answer: 2,
                explanation: "`?` returns early with the error, so the caller can decide what to do."
            ),
            QuizQuestion(
                "Which type represents an operation that can fail?",
                options: ["Option<T>", "Result<T, E>", "Error<T>", "Maybe<T>"],
                answer: 1,
                explanation: "`Result` carries either the success value in `Ok` or the error in `Err`."
            ),
            QuizQuestion(
                "What does `unwrap()` do on an `Err`?",
                options: ["Returns a default value", "Panics", "Returns None", "Logs it and continues"],
                answer: 1,
                explanation: "`unwrap` panics if there is no success value. Use it only when failure really is impossible or in tests."
            ),
        ]
    )

    static let traits = Lesson(
        id: "traits",
        number: 11,
        title: "Traits & Generics",
        subtitle: "Shared behaviour and reusable code",
        symbol: "puzzlepiece.extension",
        level: .advanced,
        minutes: 11,
        blocks: [
            .text("A **trait** describes behaviour that different types can share, much like an interface in other languages."),
            .code(#"""
            trait Describe {
                fn describe(&self) -> String;

                // a default implementation
                fn shout(&self) -> String {
                    self.describe().to_uppercase()
                }
            }

            struct Crab { name: String }

            impl Describe for Crab {
                fn describe(&self) -> String {
                    format!("{} the crab", self.name)
                }
            }
            """#),
            .heading("Generics"),
            .code(#"""
            fn largest<T: PartialOrd + Copy>(items: &[T]) -> T {
                let mut max = items[0];
                for &item in items {
                    if item > max { max = item; }
                }
                max
            }

            println!("{}", largest(&[3, 9, 2]));  // 9
            println!("{}", largest(&[1.5, 0.2])); // 1.5
            """#),
            .text("Generics let one function work with many types. The **trait bound** `T: PartialOrd + Copy` says T must be comparable and copyable. Rust generates specialised code for each type you use, so generics cost nothing at runtime."),
            .heading("impl Trait"),
            .code(#"""
            fn introduce(thing: &impl Describe) {
                println!("{}", thing.describe());
            }
            """#),
            .tip("Standard traits you'll often derive or implement: `Debug`, `Clone`, `PartialEq`, `Display`, `Default` and `Iterator`."),
        ],
        quiz: [
            QuizQuestion(
                "What is a trait most similar to?",
                options: ["A class", "An interface", "A module", "A macro"],
                answer: 1,
                explanation: "A trait defines methods a type must provide, like an interface or protocol."
            ),
            QuizQuestion(
                "What does `T: PartialOrd` mean?",
                options: ["T must be a number", "Values of T can be compared with < and >", "T is optional", "T is a reference"],
                answer: 1,
                explanation: "It's a trait bound: any type used for T must implement `PartialOrd`, which provides comparison."
            ),
            QuizQuestion(
                "Do generics in Rust add runtime overhead?",
                options: ["Yes, values are boxed", "Yes, they use reflection", "No, code is specialised at compile time", "Only in release builds"],
                answer: 2,
                explanation: "Rust monomorphises generics: it generates a separate copy of the code for each concrete type."
            ),
        ]
    )

    static let iterators = Lesson(
        id: "iterators",
        number: 12,
        title: "Closures & Iterators",
        subtitle: "Functional-style Rust",
        symbol: "arrow.triangle.2.circlepath",
        level: .advanced,
        minutes: 10,
        blocks: [
            .code(#"""
            let add = |a: i32, b: i32| a + b;
            let base = 10;
            let add_base = |x| x + base; // captures `base`
            println!("{} {}", add(1, 2), add_base(5)); // 3 15
            """#),
            .text("A **closure** is an anonymous function that can capture variables from the place it's defined. Its types are usually inferred."),
            .heading("Iterator chains"),
            .code(#"""
            let numbers = vec![1, 2, 3, 4, 5, 6];

            let even_squares: Vec<i32> = numbers
                .iter()
                .filter(|n| *n % 2 == 0)
                .map(|n| n * n)
                .collect();

            let total: i32 = numbers.iter().sum();
            println!("{even_squares:?} {total}"); // [4, 16, 36] 21
            """#),
            .text("Iterators are **lazy**: `filter` and `map` do nothing until something consumes them, like `collect`, `sum` or a `for` loop. The compiler turns these chains into code as fast as a hand-written loop."),
            .heading("iter, iter_mut, into_iter"),
            .code(#"""
            let mut v = vec![1, 2, 3];
            for x in v.iter() { println!("{x}"); }      // borrow each item
            for x in v.iter_mut() { *x *= 2; }          // change each item
            for x in v.into_iter() { println!("{x}"); } // take ownership: v is gone
            """#),
            .tip("Handy adapters to try next: `enumerate`, `zip`, `rev`, `take`, `skip`, `any`, `all`, `find` and `fold`."),
        ],
        quiz: [
            QuizQuestion(
                "When does `numbers.iter().map(|n| n * 2)` actually do the work?",
                options: ["Immediately", "When something like collect consumes it", "On a background thread", "Never"],
                answer: 1,
                explanation: "Iterator adapters are lazy. Nothing runs until a consuming method pulls values through."
            ),
            QuizQuestion(
                "Which method takes ownership of a Vec's items?",
                options: ["iter()", "iter_mut()", "into_iter()", "borrow()"],
                answer: 2,
                explanation: "`into_iter()` consumes the collection and yields owned items."
            ),
            QuizQuestion(
                "What can a closure do that a normal fn can't?",
                options: ["Return values", "Capture variables from its surrounding scope", "Take parameters", "Be called more than once"],
                answer: 1,
                explanation: "Closures can use variables from where they're created. A regular `fn` only sees its parameters and globals."
            ),
        ]
    )
}
