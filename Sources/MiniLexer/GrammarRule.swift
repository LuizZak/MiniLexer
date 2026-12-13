import Foundation

/// Specifies basic grammar rules that can be used to create non-recursive
/// grammar parsers.
///
/// - digit: A digit from [0-9].
/// - letter: A lowercase or uppercase letter [a-zA-Z]
/// - whitespace: A whitespace specifier [\s\t\r\n]
/// - char: A single unicode character
/// - keyword: A string keyword
/// - namedRule: Encapsulates a grammar rule with a semantic name, useful during
///     debugging.
/// - optional: Parses a rule if it's available, but safely ignores if not.
/// - oneOrMore: Attempts to parse one or more instances of a rule until it cannot
/// anymore. Fails if at least one instance of the rule cannot be parsed.
/// - zeroOrMore: Attempts to parse zero or more instances of a rule until it cannot
/// anymore. Safely bails if a first parsing instance cannot be parsed.
/// - or: Attempts to parse one of the grammar rules specified on an array.
/// Always tries to parse from the first to the last rule on the array.
/// - sequence: Attempts to parse a sequence of grammar rules, ignoring any whitespace
/// between the rules.
/// - directSequence: Attempts to parse a sequence of rules taking into consideration
/// any whitespace between the tokens. Fails if an unexpected whitespace is found
/// between rules.
public enum GrammarRule: LexerGrammarRule, Equatable, ExpressibleByUnicodeScalarLiteral, ExpressibleByArrayLiteral, Sendable {
    case digit
    case letter
    case whitespace
    case char(Lexer.Atom)
    case keyword(String)
    indirect case namedRule(name: String, GrammarRule)
    indirect case optional(GrammarRule)
    indirect case oneOrMore(GrammarRule)
    indirect case zeroOrMore(GrammarRule)
    indirect case or([GrammarRule])
    indirect case sequence([GrammarRule])
    indirect case directSequence([GrammarRule])

    @usableFromInline
    internal var requiresParenthesis: Bool {
        switch self {
        case .digit, .letter, .whitespace, .oneOrMore, .zeroOrMore, .optional,
             .keyword, .char, .namedRule, .or:
            return false
        case .sequence, .directSequence:
            return true
        }
    }

    @usableFromInline
    internal var requiresParenthesisInRegex: Bool {
        switch self {
        case .digit, .letter, .oneOrMore, .zeroOrMore, .optional,
             .keyword, .char, .namedRule, .or:
            return false
        case .whitespace, .sequence, .directSequence:
            return true
        }
    }

    @inlinable
    public var ruleDescription: String {
        switch self {
        case .digit:
            return "[0-9]"

        case .letter:
            return "[a-zA-Z]"

        case .whitespace:
            return "[\\s\\t\\r\\n]"

        case .char(let ch):
            return "'\(ch)'"

        case .keyword(let str):
            return "'\(str)'"

        case .namedRule(let name, _):
            return name

        case .optional(let rule):
            if rule.requiresParenthesis {
                return "(\(rule.ruleDescription))?"
            }

            return "\(rule.ruleDescription)?"

        case .oneOrMore(let rule):
            if rule.requiresParenthesis {
                return "(\(rule.ruleDescription))+"
            }

            return "\(rule.ruleDescription)+"

        case .zeroOrMore(let rule):
            if rule.requiresParenthesis {
                return "(\(rule.ruleDescription))*"
            }

            return "\(rule.ruleDescription)*"

        case .or(let rules):
            return "(\(rules.map { $0.ruleDescription }.joined(separator: " | ")))"

        case .sequence(let rules):
            return rules.map { $0.ruleDescription }.joined(separator: " ")

        case .directSequence(let rules):
            return rules.map { $0.ruleDescription }.joined(separator: "")
        }
    }

    public init(unicodeScalarLiteral value: Lexer.Atom) {
        self = .char(value)
    }

    public init(arrayLiteral elements: GrammarRule...) {
        // Arrays with one rule compose into an optional.
        // This is a syntactic feature mostly, and used to provide a more natural
        // grammar when using the DSL.
        if elements.count == 1 {
            self = .optional(elements[0])
        } else {
            self = .sequence(elements)
        }
    }

    @inlinable
    public func consume(from lexer: Lexer) throws -> Substring {
        return try lexer.consumeString(performing: stepThroughApplying)
    }

    @inlinable
    public func stepThroughApplying(on lexer: Lexer) throws {
        // Simplify sequence cases since we'll just have to run the lexers one
        // by one during canConsume, anyway.
        switch self {
        case .directSequence(let rules):
            for rule in rules {
                try rule.stepThroughApplying(on: lexer)
            }

            return

        case .sequence(let rules):
            guard let first = rules.first else {
                return
            }

            try first.stepThroughApplying(on: lexer)

            for rule in rules.dropFirst() {
                let whitespaceBacktrack = lexer.backtracker()

                // Skip whitespace between tokens
                lexer.skipWhitespace()

                let startIndex = lexer.inputIndex
                try rule.stepThroughApplying(on: lexer)

                // If no tokens where consumed, rewind back from whitespace
                if startIndex == lexer.inputIndex {
                    whitespaceBacktrack.backtrack(lexer: lexer)
                }
            }

            return

        default:
            break
        }

        if !canConsume(from: lexer) {
            throw lexer.unexpectedCharacterError(char: try lexer.peek(), "Expected \(self.ruleDescription)")
        }

        switch self {
        case .digit, .letter, .whitespace:
            lexer.unsafeAdvance()

        case .namedRule(_, let rule):
            try rule.stepThroughApplying(on: lexer)

        case .optional(let subRule):
            if !subRule.canConsume(from: lexer) {
                return
            }

            try? subRule.stepThroughApplying(on: lexer)

        case .char(let ch):
            try lexer.advance(expectingCurrent: ch)

        case .keyword(let str):
            if !lexer.advanceIf(equals: str) {
                throw lexer.unexpectedStringError("Expected \(ruleDescription)")
            }

        case .oneOrMore(let subRule):
            // Micro-optimization for .digit, .letter, .whitespace and .char rules
            switch subRule {
            case .digit:
                try lexer.advance(validatingCurrent: Lexer.isDigit)
                lexer.advance(while: Lexer.isDigit)

            case .letter:
                try lexer.advance(validatingCurrent: Lexer.isLetter)
                lexer.advance(while: Lexer.isLetter)

            case .whitespace:
                try lexer.advance(validatingCurrent: Lexer.isWhitespace)
                lexer.advance(while: Lexer.isWhitespace)

            case .char(let ch):
                try lexer.advance(expectingCurrent: ch)
                lexer.advance(while: { $0 == ch })

            default:
                try subRule.stepThroughApplying(on: lexer)

                repeat {
                    let backtracker = lexer.backtracker()

                    do {
                        try subRule.stepThroughApplying(on: lexer)
                    } catch {
                        backtracker.backtrack(lexer: lexer)
                        break
                    }
                } while subRule.canConsume(from: lexer)
            }

        case .zeroOrMore(let subRule):
            // Micro-optimization for .digit, .letter, .whitespace and .char rules
            switch subRule {
            case .digit:
                lexer.advance(while: Lexer.isDigit)

            case .letter:
                lexer.advance(while: Lexer.isLetter)

            case .whitespace:
                lexer.advance(while: Lexer.isWhitespace)

            case .char(let ch):
                lexer.advance(while: ch)

            default:
                if !subRule.canConsume(from: lexer) {
                    return
                }

                repeat {
                    let backtracker = lexer.backtracker()

                    do {
                        try subRule.stepThroughApplying(on: lexer)
                    } catch {
                        backtracker.backtrack(lexer: lexer)
                        break
                    }
                } while subRule.canConsume(from: lexer)
            }

        case .or(let rules):
            var indexAfter: Lexer.Index?
            for rule in rules {
                do {
                    let res = try lexer.withTemporaryIndex { lexer -> Lexer.Index in
                        try rule.stepThroughApplying(on: lexer)
                        return lexer.inputIndex
                    }

                    indexAfter = res
                    break
                } catch {

                }
            }

            guard let index = indexAfter else {
                throw lexer.syntaxError("Failed to parse with rule \(ruleDescription)")
            }

            lexer.inputIndex = index

        case .directSequence, .sequence:
            fatalError("Should have handled .directSequence/.sequence case at top")
        }
    }

    @inlinable
    public func canConsume(from lexer: Lexer) -> Bool {
        switch self {
        case .digit:
            return lexer.safeNextCharPasses(with: Lexer.isDigit)

        case .letter:
            return lexer.safeNextCharPasses(with: Lexer.isLetter)

        case .whitespace:
            return lexer.safeNextCharPasses(with: Lexer.isWhitespace)

        case .char(let ch):
            return lexer.safeIsNextChar(equalTo: ch)

        case .keyword(let word) where word.isEmpty:
            return true

        case .keyword(let word):
            return word.unicodeScalars.first == (try? lexer.peek())

        case .namedRule(_, let rule),
             .oneOrMore(let rule):
            return rule.canConsume(from: lexer)

        case .zeroOrMore, .optional:
            // Zero or more and optional can always consume
            return true

        case .or(let rules):
            for rule in rules {
                if rule.canConsume(from: lexer) {
                    return true
                }
            }

            return false

        case .sequence(let rules), .directSequence(let rules):
            return lexer.withTemporaryIndex { lexer in
                // If the first consumer works, assume the remaining will as well
                // and try on.
                // This will aid in avoiding extreme recursions.
                guard let rule = rules.first else {
                    return false
                }

                if !rule.canConsume(from: lexer) {
                    return false
                }

                do {
                    try rule.stepThroughApplying(on: lexer)
                    return true
                } catch {
                    return false
                }
            }
        }
    }

    /// Returns a regex-compatible string describing this grammar rule.
    /// Traps in case `containsRecursiveRule == true`.
    ///
    /// - seealso: `containsRecursiveRule`
    public func regexString() -> String {
        switch self {
        case .digit:
            return "[0-9]"

        case .letter:
            return "[a-zA-Z]"

        case .whitespace:
            return "\\s"

        case .char(let ch):
            return escapeRegex("\(ch)")

        case .keyword(let str):
            return escapeRegex("\(str)")

        case .namedRule(_, let rule):
            return rule.regexString()

        case .optional(let rule):
            if rule.requiresParenthesisInRegex {
                return "(\(rule.regexString()))?"
            }

            return "\(rule.regexString())?"

        case .oneOrMore(let rule):
            if rule.requiresParenthesisInRegex {
                return "(\(rule.regexString()))+"
            }

            return "\(rule.regexString())+"

        case .zeroOrMore(let rule):
            if rule.requiresParenthesisInRegex {
                return "(\(rule.regexString()))*"
            }

            return "\(rule.regexString())*"

        case .or(let rules):
            return "(\(rules.map { $0.regexString() }.joined(separator: "|")))"

        case .sequence(let rules):
            return rules.map { $0.regexString() }.joined(separator: "\\s*")

        case .directSequence(let rules):
            return rules.map { $0.regexString() }.joined(separator: "")
        }
    }

    func escapeRegex(_ string: String) -> String {
        do {
            let escapedCharacters = [
                ".", "*", "+", "?", "^", "$", "\\", "{", "}", "(", ")", "[", "]"
            ].map { "\\\($0)" }

            let pattern = "([\(escapedCharacters.joined())])"
            let regex = try NSRegularExpression(pattern: pattern)

            let range = NSRange(string.startIndex..<string.endIndex, in: string)
            return regex.stringByReplacingMatches(in: string, options: .anchored, range: range, withTemplate: "\\\\$1")
        } catch {
            return string
        }
    }
}
