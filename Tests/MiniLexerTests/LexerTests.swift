import XCTest
import MiniLexer

class LexerTests: XCTestCase {
    func testInitState() {
        let lexer1 = Lexer(input: "abc")
        let lexer2 = Lexer(input: "abc", index: "abc".index(after: "abc".startIndex))

        XCTAssertEqual(lexer1.inputString, "abc")
        XCTAssertEqual(lexer1.inputIndex, "abc".startIndex)

        XCTAssertEqual(lexer2.inputString, "abc")
        XCTAssertEqual(lexer2.inputIndex, "abc".index(after: "abc".startIndex))
    }

    func testRewindToStart() {
        var sut = Lexer(input: "1234")
        sut.inputIndex = sut.inputString.index(sut.inputIndex, offsetBy: 2)

        sut.rewindToStart()

        XCTAssertEqual(sut.inputIndex, sut.inputString.startIndex)
    }

    func testIsEof() throws {
        var sut = Lexer(input: "abc")

        XCTAssertFalse(sut.isEof())

        try sut.advance()
        try sut.advance()
        try sut.advance()

        XCTAssert(sut.isEof())
    }

    func testPeek() throws {
        let sut = Lexer(input: "abc")

        XCTAssertEqual(try sut.peek(), "a")
    }

    func testPeekUsesOffsetForPeeking() throws {
        var sut = Lexer(input: "abc")
        try sut.advance()
        try sut.advance()

        XCTAssertEqual(try sut.peek(), "c")
    }

    func testPeekThrowsErrorWhenEndOfString() {
        var sut = Lexer(input: "abc")
        sut.advance(while: { _ in true })

        assertThrowsEof(try sut.peek()) // Throw on Eof
    }

    func testSafeIsNextChar() throws {
        var sut = Lexer(input: "abc")

        XCTAssert(sut.safeIsNextChar(equalTo: "a"))
        try sut.advance()
        try sut.advance()
        try sut.advance()
        XCTAssertFalse(sut.safeIsNextChar(equalTo: "-"))
    }

    func testSafeIsNextCharWithOffset() throws {
        var sut = Lexer(input: "abc")

        XCTAssert(sut.safeIsNextChar(equalTo: "b", offsetBy: 1))
        try sut.advance()
        try sut.advance()
        XCTAssertFalse(sut.safeIsNextChar(equalTo: "-", offsetBy: 1))
    }

    func testPeekForward() throws {
        let sut = Lexer(input: "abc")

        XCTAssertEqual("b", try sut.peekForward())
        XCTAssertEqual("c", try sut.peekForward(count: 2))
    }

    func testPeekForwardFailsWithErrorWhenPastEndOfString() {
        let sut = Lexer(input: "abc")

        assertThrowsEof(try sut.peekForward(count: 4))
    }

    func testFindNext() throws {
        var sut = Lexer(input: "abcb")

        XCTAssertEqual(sut.findNext("a"), sut.inputString.startIndex)
        XCTAssertEqual(sut.findNext("b"), sut.inputString.index(sut.inputString.startIndex, offsetBy: 1))
        XCTAssertEqual(sut.findNext("c"), sut.inputString.index(sut.inputString.startIndex, offsetBy: 2))
        XCTAssertNil(sut.findNext("0"))
        try sut.advance()
        try sut.advance()
        XCTAssertNil(sut.findNext("a"))
        XCTAssertEqual(sut.findNext("b"), sut.inputString.index(sut.inputString.startIndex, offsetBy: 3))
    }

    func testSkipToNext() throws {
        var sut = Lexer(input: "abc")
        let expectedIndex = sut.inputString.index(sut.inputString.startIndex, offsetBy: 2)

        try sut.skipToNext("c")

        XCTAssertEqual(sut.inputIndex, expectedIndex)
    }

    func testSkipToNextFailsIfNotFound() {
        var sut = Lexer(input: "abc")

        XCTAssertThrowsError(try sut.skipToNext("0"))
    }

    func testFindNextString() throws {
        var sut = Lexer(input: "abc sub substring def abc")

        XCTAssertEqual(sut.findNext(string: "abc"), sut.inputString.startIndex)
        XCTAssertEqual(sut.findNext(string: "substring"), sut.inputString.index(sut.inputString.startIndex, offsetBy: 8))
        XCTAssertNil(sut.findNext(string: "0"))
        XCTAssertNil(sut.findNext(string: ""))
        try sut.advance()
        XCTAssertEqual(sut.findNext(string: "abc"), sut.inputString.index(sut.inputString.startIndex, offsetBy: 22))
    }

    func testSkipToNextString() throws {
        var sut = Lexer(input: "abc sub substring def")
        let expectedIndex = sut.inputString.index(sut.inputString.startIndex, offsetBy: 8)

        try sut.skipToNext(string: "substring")

        XCTAssertEqual(sut.inputIndex, expectedIndex)
    }

    func testSkipToNextStringFailsIfNotFound() {
        var sut = Lexer(input: "abc def")

        XCTAssertThrowsError(try sut.skipToNext(string: "defg"))
    }

    func testSkipToNextStringFailsIfParameterIsEmpty() {
        var sut = Lexer(input: "abc def")

        XCTAssertThrowsError(try sut.skipToNext(string: ""))
    }

    func testNext() throws {
        var sut = Lexer(input: "abc")

        XCTAssertEqual(try sut.next(), "a")

        XCTAssertEqual(sut.inputIndex, sut.inputString.index(after: sut.inputString.startIndex))

        XCTAssertEqual(try sut.next(), "b")
        XCTAssertEqual(try sut.next(), "c")

        assertThrowsEof(try sut.peek())
    }

    func testNextUsesOffsetForReading() throws {
        var sut = Lexer(input: "abc")
        try sut.advance()
        try sut.advance()

        XCTAssertEqual(try sut.next(), "c")
    }

    func testNextThrowsWhenAtEndOfString() {
        var sut = Lexer(input: "abc")
        sut.advance(while: { _ in true })

        assertThrowsEof(try sut.peek())
    }

    func testWithTemporaryIndex() throws {
        var sut = Lexer(input: "abc")
        try sut.advance()

        let prevIndex = sut.inputIndex
        let char = try sut.withTemporaryIndex { lexer -> Lexer.Atom in
            try lexer.advance()
            return try lexer.next()
        }

        XCTAssertEqual(char, "c")
        XCTAssertEqual(sut.inputIndex, prevIndex)
    }

    func testWithTemporaryIndexRewindsOnError() throws {
        let sut = Lexer(input: "abc")
        let prevIndex = sut.inputIndex

        try? sut.withTemporaryIndex { lexer -> Void in
            try lexer.advance()
            throw lexer.endOfStringError()
        }

        XCTAssertEqual(sut.inputIndex, prevIndex)
    }
}
