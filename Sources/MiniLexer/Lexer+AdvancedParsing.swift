// MARK: - Advanced parsing operators
public extension Lexer {
    /// Tries to read from the current position using a given block, and skips
    /// advancing if either the block throws or returns `false`.
    ///
    /// Can be used w/ `consumeString` to read optional sections with certain
    /// gramatical rules.
    ///
    /// Returns `true`, if read was successful (`block` did not throw and returned
    /// `true`).
    @discardableResult
    @inlinable
    mutating func optional(using block: (inout Lexer) throws -> Bool) -> Bool {
        var copy = self
        guard let (res, index) = try? copy.withIndexAfter(performing: block), res else {
            return false
        }

        inputIndex = index

        return true
    }

    /// Attempts to lex using a given closure, returning `true` if the block succeeds,
    /// or `false`, leaving the state unchanged if it throws.
    @inlinable
    mutating func tryLex(using block: (inout Lexer) throws -> Void) -> Bool {
        var copy = self
        do {
            try block(&copy)
            self = copy
            return true
        } catch {
            return false
        }
    }

    /// Tries to read exactly `count` rounds lexer w/ the given `block`, stopping
    /// at the first read attempt that results in a thrown error, or when it
    /// returns `false`.
    ///
    /// The read head is then reset to before the last attempt.
    /// If `!= count` rounds have been performed before the block failed/returned
    /// `false`, an error is thrown.
    @inlinable
    mutating func expect(exactly count: Int, of block: (inout Lexer) throws -> Bool) throws {
        try expect(between: count, max: count, of: block)
    }

    /// Tries to read as much as possible of the lexer w/ the given `block`,
    /// stopping at the first read attempt that results in a thrown error, or
    /// when it returns `false`.
    ///
    /// The read head is then reset to before the last attempt.
    /// If `< count` rounds have been performed before the block failed/returned
    /// `false`, an error is thrown.
    @inlinable
    mutating func expect(atLeast count: Int, of block: (inout Lexer) throws -> Bool) throws {
        try expect(between: count, max: Int.max, of: block)
    }

    /// Tries to read between the given range #-count of rounds of the lexer w/
    /// the given `block`, stopping at the first read attempt that results in a
    /// thrown error, or when it returns `false`.
    ///
    /// The read head is then reset to before the last attempt.
    /// If `< min` or `> max` rounds have been performed before the block
    /// failed/returned `false`, an error is thrown.
    @inlinable
    mutating func expect(between min: Int, max: Int, of block: (inout Lexer) throws -> Bool) throws {
        let n = performGreedyRounds(block: { (l, r) in try r < max && block(&l) })

        if n < min || n > max {
            if min == max {
                throw LexerError.miscellaneous("Expected \(min) rounds, received \(n)")
            }
            if max == Int.max {
                throw LexerError.miscellaneous("Expected at least \(min) rounds, received \(n)")
            }
            throw LexerError.miscellaneous("Expected between \(min) and \(max) rounds, received \(n)")
        }
    }

    /// Reads the current position as much as possible using the giving throwing
    /// block, returning the number of rounds that where performed.
    ///
    /// Tries to read as much as possible of the lexer w/ the given `block`,
    /// stopping at the first read attempt that results in a thrown error, or
    /// when it returns `false`.
    ///
    /// The read head is then reset to before the last attempt.
    @inlinable
    mutating func performGreedyRounds(block: (inout Lexer, Int) throws -> Bool) -> Int {
        var rounds = 0

        repeat {
            let lastIndex = inputIndex
            do {
                let passed = try block(&self, rounds)
                if !passed {
                    inputIndex = lastIndex
                    break
                }
                rounds += 1
            } catch {
                inputIndex = lastIndex
                break
            }
        } while true

        return rounds
    }

    /// Given a list of lexer-consuming closures, returns when the first closure
    /// successfully parses without throwing errors, throwing an error of its
    /// own if none of the parsers succeeded.
    ///
    /// The method automatically deals w/ backtracking to the current position
    /// when parsing fails across closure attempts.
    @inlinable
    mutating func matchFirst(withEither options: (inout Lexer) throws -> Void...) throws {
        guard let last = options.last else {
            throw LexerError.genericParseError
        }

        for option in options.dropLast() {
            let copy = self
            do {
                return try option(&self)
            } catch {
                self = copy
            }
        }

        var copy = self
        try last(&copy)
        self = copy
    }
}
