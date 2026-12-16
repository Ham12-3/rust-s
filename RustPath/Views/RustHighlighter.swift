import SwiftUI

/// A small, dependency-free syntax highlighter for the Rust snippets in the lessons.
/// It isn't a full parser, just enough to make examples easy to read.
enum RustHighlighter {
    enum Palette {
        static let plain = Color(red: 0.86, green: 0.87, blue: 0.89)
        static let keyword = Color(red: 0.98, green: 0.47, blue: 0.36)
        static let string = Color(red: 0.62, green: 0.84, blue: 0.48)
        static let comment = Color(red: 0.50, green: 0.53, blue: 0.58)
        static let number = Color(red: 0.84, green: 0.66, blue: 0.98)
        static let typeName = Color(red: 0.40, green: 0.78, blue: 0.95)
        static let macro = Color(red: 0.98, green: 0.80, blue: 0.40)
        static let function = Color(red: 0.55, green: 0.70, blue: 1.00)
        static let attribute = Color(red: 0.70, green: 0.70, blue: 0.75)
    }

    static let keywords: Set<String> = [
        "as", "async", "await", "break", "const", "continue", "crate", "dyn", "else", "enum",
        "extern", "false", "fn", "for", "if", "impl", "in", "let", "loop", "match", "mod",
        "move", "mut", "pub", "ref", "return", "self", "Self", "static", "struct", "super",
        "trait", "true", "type", "unsafe", "use", "where", "while",
    ]

    static func highlight(_ code: String) -> AttributedString {
        let chars = Array(code)
        var result = AttributedString()
        var plainBuffer = ""

        func flushPlain() {
            guard !plainBuffer.isEmpty else { return }
            var run = AttributedString(plainBuffer)
            run.foregroundColor = Palette.plain
            result += run
            plainBuffer = ""
        }

        func emit(_ text: String, _ color: Color) {
            flushPlain()
            var run = AttributedString(text)
            run.foregroundColor = color
            result += run
        }

        func nextNonSpace(after index: Int) -> Character? {
            var k = index
            while k < chars.count, chars[k] == " " { k += 1 }
            return k < chars.count ? chars[k] : nil
        }

        var i = 0
        while i < chars.count {
            let c = chars[i]

            // Line comment
            if c == "/", i + 1 < chars.count, chars[i + 1] == "/" {
                var j = i
                while j < chars.count, chars[j] != "\n" { j += 1 }
                emit(String(chars[i..<j]), Palette.comment)
                i = j
                continue
            }

            // Attribute such as #[derive(Debug)]
            if c == "#", i + 1 < chars.count, chars[i + 1] == "[" {
                var j = i
                while j < chars.count, chars[j] != "]", chars[j] != "\n" { j += 1 }
                j = min(j + 1, chars.count)
                emit(String(chars[i..<j]), Palette.attribute)
                i = j
                continue
            }

            // String literal
            if c == "\"" {
                var j = i + 1
                while j < chars.count, chars[j] != "\"" {
                    if chars[j] == "\\" { j += 1 }
                    j += 1
                }
                j = min(j + 1, chars.count)
                emit(String(chars[i..<j]), Palette.string)
                i = j
                continue
            }

            // Char literal like 'R' (but not lifetimes like 'a)
            if c == "'", i + 2 < chars.count, chars[i + 2] == "'" {
                emit(String(chars[i...(i + 2)]), Palette.string)
                i += 3
                continue
            }

            // Number
            if c.isNumber {
                var j = i
                while j < chars.count, chars[j].isNumber || chars[j].isLetter || chars[j] == "_" { j += 1 }
                // Include a decimal part, but not a range like 0..5
                if j + 1 < chars.count, chars[j] == ".", chars[j + 1].isNumber {
                    j += 1
                    while j < chars.count, chars[j].isNumber || chars[j] == "_" { j += 1 }
                }
                emit(String(chars[i..<j]), Palette.number)
                i = j
                continue
            }

            // Identifier, keyword, macro, type or function call
            if c.isLetter || c == "_" {
                var j = i
                while j < chars.count, chars[j].isLetter || chars[j].isNumber || chars[j] == "_" { j += 1 }
                let word = String(chars[i..<j])

                if j < chars.count, chars[j] == "!", !(j + 1 < chars.count && chars[j + 1] == "=") {
                    emit(word + "!", Palette.macro)
                    i = j + 1
                    continue
                }

                if keywords.contains(word) {
                    emit(word, Palette.keyword)
                } else if word.first?.isUppercase == true {
                    emit(word, Palette.typeName)
                } else if nextNonSpace(after: j) == "(" {
                    emit(word, Palette.function)
                } else {
                    plainBuffer.append(word)
                }
                i = j
                continue
            }

            plainBuffer.append(c)
            i += 1
        }

        flushPlain()
        return result
    }
}
