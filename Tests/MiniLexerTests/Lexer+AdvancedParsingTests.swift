import XCTest

@testable import MiniLexer

class Lexer_AdvancedParsingTests: XCTestCase {
    func testTryLex() {
        var sut = Lexer(input: "abc")

        XCTAssertFalse(sut.tryLex(using: { try $0.advance(expectingCurrent: "b") }))
        XCTAssertTrue(sut.tryLex(using: { try $0.advance(expectingCurrent: "a") }))
        XCTAssertTrue(sut.tryLex(using: { try $0.advance(expectingCurrent: "b") }))
    }
}
