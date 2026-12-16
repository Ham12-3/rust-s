import Foundation

extension LessonLibrary {
    static let ownership = Lesson(
        id: "ownership",
        number: 5,
        title: "Ownership",
        subtitle: "Moves, clones and drops",
        symbol: "key",
        level: .intermediate,
        minutes: 10,
        blocks: [
            .text("Ownership is Rust's most distinctive feature. It is how Rust keeps memory safe **without a garbage collector**. There are three rules:"),
            .text("1. Each value has a single **owner**.\n2. There can only be one owner at a time.\n3. When the owner goes out of scope, the value is **dropped** and its memory is freed."),
            .heading("Moves"),
            .code(#"""
            let s1 = String::from("hello");
            let s2 = s1; // ownership moves from s1 to s2

            // println!("{s1}"); // error: borrow of moved value `s1`
            println!("{s2}");
            """#),
            .text("A `String` keeps its text on the heap. If Rust just copied the pointer, two owners would both try to free the same memory. Instead, ownership **moves** and `s1` can no longer be used."),
            .heading("Clone and Copy"),
            .code(#"""
            let a = String::from("hi");
            let b = a.clone(); // deep copy: both are valid

            let x = 5;
            let y = x;         // integers are Copy: both are valid
            println!("{a} {b} {x} {y}");
            """#),
            .text("Simple types that live entirely on the stack, like integers, floats, `bool` and `char`, implement the `Copy` trait. Assigning them copies the value instead of moving it."),
            .heading("Ownership and functions"),
            .code(#"""
            fn take(s: String) {
                println!("{s}");
            } // s is dropped here

            fn main() {
                let name = String::from("Ferris");
                take(name);
                // name can't be used any more: it moved into take
            }
            """#),
            .tip("If you find yourself cloning just to keep the compiler happy, you probably want a **reference** instead. That's the next lesson."),
        ],
        quiz: [
            QuizQuestion(
                "What happens here?",
                code: #"""
                let a = String::from("x");
                let b = a;
                println!("{a}");
                """#,
                options: ["It prints x", "It prints nothing", "Compile error: a was moved", "It panics at runtime"],
                answer: 2,
                explanation: "`let b = a;` moves ownership of the String into `b`, so `a` can't be used afterwards."
            ),
            QuizQuestion(
                "When is a value dropped?",
                options: ["When the program ends", "When its owner goes out of scope", "When you call free()", "When the garbage collector runs"],
                answer: 1,
                explanation: "Rust frees a value as soon as its owner goes out of scope. There is no garbage collector."
            ),
            QuizQuestion(
                "Which of these types is Copy?",
                options: ["String", "Vec<i32>", "i32", "Box<i32>"],
                answer: 2,
                explanation: "Plain numbers are Copy. String, Vec and Box own heap memory, so they move instead."
            ),
        ]
    )

    static let borrowing = Lesson(
        id: "borrowing",
        number: 6,
        title: "Borrowing & References",
        subtitle: "&, &mut, the rules and slices",
        symbol: "arrow.left.arrow.right",
        level: .intermediate,
        minutes: 10,
        blocks: [
            .text("A **reference** lets you use a value without taking ownership of it. Making a reference is called **borrowing**."),
            .code(#"""
            fn length(s: &String) -> usize {
                s.len()
            }

            fn main() {
                let name = String::from("Ferris");
                let n = length(&name); // lend name, don't give it away
                println!("{name} has {n} letters");
            }
            """#),
            .heading("Mutable references"),
            .code(#"""
            fn shout(s: &mut String) {
                s.push_str("!");
            }

            let mut msg = String::from("hello");
            shout(&mut msg);
            """#),
            .heading("The borrowing rules"),
            .text("At any moment you can have **either** one mutable reference **or** any number of immutable references, never both. References must also always be valid: Rust won't let a reference outlive the data it points to."),
            .code(#"""
            let mut v = vec![1, 2, 3];
            let first = &v[0];
            // v.push(4); // error: v is still borrowed by `first`
            println!("{first}");
            v.push(4);    // fine: `first` isn't used after this
            """#),
            .text("These rules rule out **data races** at compile time. The borrow checker feels strict at first, but it is catching real bugs."),
            .heading("Slices"),
            .code(#"""
            let text = String::from("hello world");
            let hello: &str = &text[0..5];
            let world = &text[6..];
            """#),
            .tip("Prefer `&str` over `&String` for parameters: it accepts both string literals and borrowed Strings."),
        ],
        quiz: [
            QuizQuestion(
                "How many mutable references to one value can exist at the same time?",
                options: ["Zero", "One", "Two", "As many as you like"],
                answer: 1,
                explanation: "Only one mutable reference may be active at a time, and not alongside any immutable ones."
            ),
            QuizQuestion(
                "What does `&x` do?",
                options: ["Copies x", "Moves x", "Borrows x without taking ownership", "Frees x"],
                answer: 2,
                explanation: "`&x` creates an immutable reference. The original owner keeps ownership."
            ),
            QuizQuestion(
                "Which parameter type is the most flexible for reading text?",
                options: ["String", "&String", "&str", "&mut String"],
                answer: 2,
                explanation: "`&str` accepts string literals and borrowed Strings alike, without taking ownership."
            ),
        ]
    )

    static let structs = Lesson(
        id: "structs",
        number: 7,
        title: "Structs & Methods",
        subtitle: "Custom types with impl blocks",
        symbol: "square.stack.3d.up",
        level: .intermediate,
        minutes: 9,
        blocks: [
            .code(#"""
            struct User {
                name: String,
                age: u32,
                active: bool,
            }

            let user = User {
                name: String::from("Ada"),
                age: 36,
                active: true,
            };
            println!("{} is {}", user.name, user.age);
            """#),
            .text("A **struct** groups related values under named fields. Mutability applies to the whole value: write `let mut user` to be able to change any field."),
            .heading("Methods with impl"),
            .code(#"""
            struct Rectangle {
                width: f64,
                height: f64,
            }

            impl Rectangle {
                // associated function: Rectangle::square(3.0)
                fn square(size: f64) -> Self {
                    Self { width: size, height: size }
                }

                // method that reads the instance
                fn area(&self) -> f64 {
                    self.width * self.height
                }

                // method that changes the instance
                fn scale(&mut self, factor: f64) {
                    self.width *= factor;
                    self.height *= factor;
                }
            }

            let mut r = Rectangle::square(2.0);
            r.scale(1.5);
            println!("{}", r.area()); // 9
            """#),
            .text("Methods take `self` in one of three forms: `&self` to read, `&mut self` to change, or `self` to take ownership. Functions without `self`, like `square`, are often used as constructors."),
            .heading("Deriving traits"),
            .code(#"""
            #[derive(Debug, Clone, PartialEq)]
            struct Point { x: i32, y: i32 }

            let p = Point { x: 1, y: 2 };
            println!("{p:?}"); // Point { x: 1, y: 2 }
            """#),
            .tip("`#[derive(Debug)]` lets you print a struct with `{:?}`, which is a big help while learning."),
        ],
        quiz: [
            QuizQuestion(
                "Which method signature lets a method change the struct it's called on, without taking ownership?",
                options: ["fn grow(self)", "fn grow(&self)", "fn grow(&mut self)", "fn grow()"],
                answer: 2,
                explanation: "`&mut self` borrows the instance mutably, so the method can change its fields."
            ),
            QuizQuestion(
                "How do you call an associated function `new` on `User`?",
                options: ["User.new()", "User::new()", "new User()", "User->new()"],
                answer: 1,
                explanation: "Associated functions are called on the type with `::`."
            ),
            QuizQuestion(
                "What does `#[derive(Debug)]` give you?",
                options: ["Printing with {:?}", "Faster compiles", "Automatic cloning", "Unit tests"],
                answer: 0,
                explanation: "Deriving `Debug` generates code so the value can be printed with `{:?}` or `{:#?}`."
            ),
        ]
    )

    static let enums = Lesson(
        id: "enums",
        number: 8,
        title: "Enums & Pattern Matching",
        subtitle: "enum, match, Option and if let",
        symbol: "list.bullet.indent",
        level: .intermediate,
        minutes: 10,
        blocks: [
            .code(#"""
            enum Shape {
                Circle(f64),
                Rect { w: f64, h: f64 },
                Dot,
            }

            fn area(shape: &Shape) -> f64 {
                match shape {
                    Shape::Circle(r) => 3.14159 * r * r,
                    Shape::Rect { w, h } => w * h,
                    Shape::Dot => 0.0,
                }
            }
            """#),
            .text("An **enum** is a type that is exactly one of several variants, and each variant can carry its own data. `match` compares a value against patterns and runs the first arm that fits."),
            .warning("`match` must be **exhaustive**. If you add a new variant and forget to handle it, the code won't compile, so the compiler points you to every place that needs updating."),
            .heading("Option instead of null"),
            .code(#"""
            fn find_index(items: &[i32], target: i32) -> Option<usize> {
                for (i, item) in items.iter().enumerate() {
                    if *item == target { return Some(i); }
                }
                None
            }

            match find_index(&[4, 8, 15], 8) {
                Some(i) => println!("found at {i}"),
                None => println!("not found"),
            }
            """#),
            .text("Rust has no `null`. A value that might be missing is an `Option<T>`: either `Some(value)` or `None`. The type system makes you handle both."),
            .heading("if let"),
            .code(#"""
            let maybe_name: Option<&str> = Some("Ferris");
            if let Some(name) = maybe_name {
                println!("Hi, {name}!");
            }
            """#),
            .tip("Use `_ =>` as a catch-all arm, and `if let` when you only care about one pattern."),
        ],
        quiz: [
            QuizQuestion(
                "What does Rust use instead of null?",
                options: ["0", "Option<T>", "Empty", "nil"],
                answer: 1,
                explanation: "`Option<T>` is either `Some(value)` or `None`, and you must handle both cases."
            ),
            QuizQuestion(
                "What happens if a `match` doesn't cover every variant?",
                options: ["It returns None", "It panics at runtime", "It fails to compile", "The first arm runs"],
                answer: 2,
                explanation: "Matches must be exhaustive. Missing a variant is a compile error."
            ),
            QuizQuestion(
                "Which pattern matches anything?",
                options: ["*", "_", "..", "?"],
                answer: 1,
                explanation: "The underscore `_` is the wildcard pattern."
            ),
        ]
    )
}
