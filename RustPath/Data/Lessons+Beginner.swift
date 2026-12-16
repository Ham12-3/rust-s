import Foundation

extension LessonLibrary {
    static let hello = Lesson(
        id: "hello",
        number: 1,
        title: "Hello, Rust",
        subtitle: "Your first program and Cargo",
        symbol: "hand.wave",
        level: .beginner,
        minutes: 5,
        blocks: [
            .text("Rust is a systems programming language built around three ideas: **speed**, **memory safety** and **fearless concurrency**. It gives you the low-level control of C or C++, but the compiler checks your code for whole classes of bugs before it ever runs."),
            .heading("Your first program"),
            .code(#"""
            fn main() {
                println!("Hello, Rustacean!");
            }
            """#, caption: "src/main.rs"),
            .text("Every Rust program starts in the `main` function. `fn` declares a function and its body lives inside curly braces. `println!` ends with an exclamation mark because it is a **macro**, not a normal function: macros generate code at compile time and can take any number of arguments."),
            .heading("Cargo, Rust's build tool"),
            .code(#"""
            cargo new hello_world
            cd hello_world
            cargo run
            """#, caption: "Terminal"),
            .text("`cargo new` creates a project with a `Cargo.toml` manifest and a `src/main.rs` file. `cargo run` compiles and runs it, `cargo build --release` makes an optimized binary, and `cargo check` quickly checks your code without building a binary."),
            .tip("Install Rust with rustup from rust-lang.org. It manages compiler versions and gives you `cargo`, `rustc` and `rustfmt`."),
        ],
        quiz: [
            QuizQuestion(
                "Why does `println!` end with `!`?",
                options: ["It is a macro", "It can panic", "It prints in bold", "It returns a Result"],
                answer: 0,
                explanation: "The `!` marks a macro call. Macros expand into code at compile time, which is how `println!` accepts a format string and any number of arguments."
            ),
            QuizQuestion(
                "Which command compiles and runs a Cargo project?",
                options: ["cargo build --release", "cargo run", "rustc --run", "cargo new"],
                answer: 1,
                explanation: "`cargo run` builds the project if needed and then runs the resulting program."
            ),
            QuizQuestion(
                "Where does a Rust program start running?",
                options: ["The first line of main.rs", "A function called start", "The main function", "Cargo.toml"],
                answer: 2,
                explanation: "Execution of a binary crate always begins in `fn main()`."
            ),
        ]
    )

    static let variables = Lesson(
        id: "variables",
        number: 2,
        title: "Variables & Mutability",
        subtitle: "let, mut, shadowing and constants",
        symbol: "character.textbox",
        level: .beginner,
        minutes: 6,
        blocks: [
            .text("Variables are declared with `let`. By default they are **immutable**: once a value is bound to a name you can't change it. That makes code easier to reason about, and the compiler tells you if you try."),
            .code(#"""
            fn main() {
                let x = 5;
                // x = 6; // error: cannot assign twice to immutable variable
                let mut count = 0;
                count += 1;
                println!("x = {x}, count = {count}");
            }
            """#),
            .text("Add `mut` when you really need to change a value. Notice `{x}` inside the string: Rust can format variables directly by name."),
            .heading("Shadowing"),
            .code(#"""
            let spaces = "   ";
            let spaces = spaces.len(); // a new variable that shadows the old one
            println!("{spaces}");      // 3
            """#),
            .text("Declaring a new variable with the same name **shadows** the earlier one. Unlike `mut`, shadowing lets you change the type, and the new variable is still immutable."),
            .heading("Constants"),
            .code(#"""
            const MAX_POINTS: u32 = 100_000;
            """#),
            .tip("Constants always need a type, use SCREAMING_SNAKE_CASE, and must be known at compile time. Underscores in numbers are only there to make them easier to read."),
        ],
        quiz: [
            QuizQuestion(
                "What happens when you try to compile this?",
                code: #"""
                let x = 5;
                x = 6;
                """#,
                options: ["It prints 6", "Compile error: x is immutable", "x becomes 11", "It panics at runtime"],
                answer: 1,
                explanation: "Variables are immutable unless declared with `let mut`, so the compiler rejects the second assignment."
            ),
            QuizQuestion(
                "What can shadowing do that `mut` can't?",
                options: ["Change the variable's type", "Make a value global", "Skip type checking", "Change a constant"],
                answer: 0,
                explanation: "Shadowing creates a brand-new variable, so it can have a different type. `mut` only lets you change the value, not the type."
            ),
            QuizQuestion(
                "Which constant declaration is valid?",
                options: ["const max = 10;", "let const MAX = 10;", "const MAX: i32 = 10;", "mut const MAX: i32 = 10;"],
                answer: 2,
                explanation: "Constants use `const`, need an explicit type, and by convention are written in SCREAMING_SNAKE_CASE."
            ),
        ]
    )

    static let types = Lesson(
        id: "types",
        number: 3,
        title: "Data Types",
        subtitle: "Numbers, bools, chars, tuples, arrays",
        symbol: "number",
        level: .beginner,
        minutes: 7,
        blocks: [
            .text("Rust is **statically typed**: every value's type is known at compile time. The compiler can usually work it out, but you can always write it after a colon."),
            .heading("Scalar types"),
            .code(#"""
            let age: u8 = 30;          // unsigned 8-bit integer (0 to 255)
            let temperature: i32 = -4; // signed 32-bit integer, the default
            let pi: f64 = 3.14159;     // 64-bit float, the default
            let is_ready: bool = true;
            let letter: char = 'R';    // one Unicode character
            """#),
            .text("Integers come in signed (`i8` to `i128`, `isize`) and unsigned (`u8` to `u128`, `usize`) sizes. `usize` is the type used for indexing collections."),
            .heading("Compound types"),
            .code(#"""
            let point: (i32, f64) = (10, 2.5);
            let (x, y) = point;          // destructuring
            println!("{}", point.0);     // access by position

            let scores = [90, 85, 77];   // fixed-size array: [i32; 3]
            let zeros = [0; 5];          // [0, 0, 0, 0, 0]
            println!("{}", scores[1]);   // 85
            """#),
            .warning("Arrays have a fixed length. Reading past the end, like `scores[10]`, makes the program **panic** instead of reading random memory. For a list that can grow, use `Vec<T>`."),
        ],
        quiz: [
            QuizQuestion(
                "What is the default integer type?",
                options: ["u32", "i32", "i64", "usize"],
                answer: 1,
                explanation: "When nothing else decides the type, integer literals are `i32`."
            ),
            QuizQuestion(
                "How do you get the first element of the tuple `t`?",
                options: ["t[0]", "t.first", "t.0", "t(0)"],
                answer: 2,
                explanation: "Tuple fields are accessed by position with a dot: `t.0`, `t.1`, and so on."
            ),
            QuizQuestion(
                "What does `a` contain?",
                code: #"""
                let a = [3; 4];
                """#,
                options: ["[3, 4]", "[3, 3, 3, 3]", "[4, 4, 4]", "[0, 0, 0, 3]"],
                answer: 1,
                explanation: "`[value; count]` builds an array that repeats `value` `count` times."
            ),
        ]
    )

    static let controlFlow = Lesson(
        id: "control-flow",
        number: 4,
        title: "Functions & Control Flow",
        subtitle: "fn, expressions, if and loops",
        symbol: "arrow.triangle.branch",
        level: .beginner,
        minutes: 8,
        blocks: [
            .code(#"""
            fn add(a: i32, b: i32) -> i32 {
                a + b // no semicolon: this is the return value
            }

            fn main() {
                let total = add(2, 3);
                println!("{total}");
            }
            """#),
            .text("Parameters always need types, and the return type comes after `->`. Rust is **expression-based**: the last expression in a block, written without a semicolon, becomes the value of that block."),
            .heading("if is an expression"),
            .code(#"""
            let n = 7;
            let kind = if n % 2 == 0 { "even" } else { "odd" };
            """#),
            .text("Conditions must be a `bool`; Rust won't treat a number as true or false. Both branches have to produce the same type."),
            .heading("Loops"),
            .code(#"""
            // loop repeats until you break, and can hand back a value
            let mut tries = 0;
            let result = loop {
                tries += 1;
                if tries == 3 { break tries * 10; }
            };

            // while repeats as long as a condition holds
            while tries > 0 { tries -= 1; }

            // for walks over anything iterable
            for i in 1..=3 {
                println!("{i}"); // 1, 2, 3
            }
            """#),
            .tip("`1..4` is a range that stops before 4, while `1..=4` includes 4. A `for` loop over a range or collection is the most common and safest way to loop."),
        ],
        quiz: [
            QuizQuestion(
                "Why won't this compile?",
                code: #"""
                fn double(x: i32) -> i32 {
                    x * 2;
                }
                """#,
                options: [
                    "Functions can't multiply",
                    "The semicolon makes it a statement, so nothing is returned",
                    "A parameter can't be called x",
                    "The return type must be i64",
                ],
                answer: 1,
                explanation: "`x * 2;` is a statement that produces `()`. Remove the semicolon so the expression becomes the return value."
            ),
            QuizQuestion(
                "How many times does `for i in 0..5` run?",
                options: ["4", "5", "6", "Forever"],
                answer: 1,
                explanation: "`0..5` covers 0, 1, 2, 3 and 4: five values. The end is excluded."
            ),
            QuizQuestion(
                "Which loop can return a value with `break`?",
                options: ["while", "for", "loop", "do-while"],
                answer: 2,
                explanation: "Only `loop` can return a value through `break value`. Rust has no do-while loop."
            ),
        ]
    )
}
