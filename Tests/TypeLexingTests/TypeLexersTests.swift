//
//  TypeLexersTests.swift
//  TypeLexingTests
//
//  Created by Luiz Fernando Silva on 14/01/18.
//

import XCTest
import MiniLexer
@testable import TypeLexing

class TypeLexersTests: XCTestCase {
    func testLexInteger() throws {
        var lexerInt = Lexer(input: "128")
        var lexerNegativeInt = Lexer(input: "-128")
        var lexerSpaceBetweenSign = Lexer(input: "- 128")
        var lexerNotInt = Lexer(input: "a123")
        var lexerEmpty = Lexer(input: "")

        XCTAssertEqual(128, try Int.tokenLexer.consume(from: &lexerInt))
        XCTAssertEqual(-128, try Int.tokenLexer.consume(from: &lexerNegativeInt))
        XCTAssertThrowsError(try Int.tokenLexer.consume(from: &lexerSpaceBetweenSign))
        XCTAssertThrowsError(try Int.tokenLexer.consume(from: &lexerNotInt))
        XCTAssertThrowsError(try Int.tokenLexer.consume(from: &lexerEmpty))
    }

    func testLexInt8() throws {
        var lexerInt = Lexer(input: "128")
        var lexerNegativeInt = Lexer(input: "-128")
        var lexerSpaceBetweenSign = Lexer(input: "- 128")
        var lexerNotInt = Lexer(input: "a123")
        var lexerEmpty = Lexer(input: "")

        XCTAssertThrowsError(try Int8.tokenLexer.consume(from: &lexerInt))
        XCTAssertEqual(-128, try Int8.tokenLexer.consume(from: &lexerNegativeInt))
        XCTAssertThrowsError(try Int8.tokenLexer.consume(from: &lexerSpaceBetweenSign))
        XCTAssertThrowsError(try Int8.tokenLexer.consume(from: &lexerNotInt))
        XCTAssertThrowsError(try Int8.tokenLexer.consume(from: &lexerEmpty))
    }

    func testLexUInt8() throws {
        var lexerInt = Lexer(input: "128")
        var lexerNegativeInt = Lexer(input: "-128")
        var lexerOverflow = Lexer(input: "256")
        var lexerSpaceBetweenSign = Lexer(input: "- 128")
        var lexerNotInt = Lexer(input: "a123")
        var lexerEmpty = Lexer(input: "")

        XCTAssertEqual(128, try UInt8.tokenLexer.consume(from: &lexerInt))
        XCTAssertThrowsError(try UInt8.tokenLexer.consume(from: &lexerOverflow))
        XCTAssertThrowsError(try UInt8.tokenLexer.consume(from: &lexerNegativeInt))
        XCTAssertThrowsError(try UInt8.tokenLexer.consume(from: &lexerSpaceBetweenSign))
        XCTAssertThrowsError(try UInt8.tokenLexer.consume(from: &lexerNotInt))
        XCTAssertThrowsError(try UInt8.tokenLexer.consume(from: &lexerEmpty))
    }

    func testLexFloat() {
        var lexerInt = Lexer(input: "128")
        var lexerNegativeInt = Lexer(input: "-128")
        var lexerDecimalPlace = Lexer(input: "128.5")
        var lexerDecimalPlaceExponent = Lexer(input: "1.5e2")
        var lexerDecimalPlaceExponentCapitalE = Lexer(input: "1.5E2")
        var lexerDecimalPlacePositiveExponent = Lexer(input: "1.5e+2")
        var lexerDecimalPlaceNegativeExponent = Lexer(input: "1.5e-2")
        var lexerLargestPositiveValue = Lexer(input: "3.402823e+38")
        var lexerLargestNegativeValue = Lexer(input: "3.402823e-38")
        var lexerOverflow = Lexer(input: "3.402823e+39")
        var lexerSpaceBetweenSign = Lexer(input: "- 128")
        var lexerNotNumber = Lexer(input: "a123")
        var lexerEmpty = Lexer(input: "")

        XCTAssertEqual(128, try Float.tokenLexer.consume(from: &lexerInt))
        XCTAssertEqual(-128, try Float.tokenLexer.consume(from: &lexerNegativeInt))
        XCTAssertEqual(128.5, try Float.tokenLexer.consume(from: &lexerDecimalPlace))
        XCTAssertEqual(1.5e2, try Float.tokenLexer.consume(from: &lexerDecimalPlaceExponent))
        XCTAssertEqual(1.5E2, try Float.tokenLexer.consume(from: &lexerDecimalPlaceExponentCapitalE))
        XCTAssertEqual(1.5e+2, try Float.tokenLexer.consume(from: &lexerDecimalPlacePositiveExponent))
        XCTAssertEqual(1.5e-2, try Float.tokenLexer.consume(from: &lexerDecimalPlaceNegativeExponent))
        XCTAssertEqual(3.402823e+38, try Float.tokenLexer.consume(from: &lexerLargestPositiveValue))
        XCTAssertEqual(3.402823e-38, try Float.tokenLexer.consume(from: &lexerLargestNegativeValue))
        XCTAssertEqual(.infinity, try Float.tokenLexer.consume(from: &lexerOverflow))
        XCTAssertThrowsError(try Float.tokenLexer.consume(from: &lexerSpaceBetweenSign))
        XCTAssertThrowsError(try Float.tokenLexer.consume(from: &lexerNotNumber))
        XCTAssertThrowsError(try Float.tokenLexer.consume(from: &lexerEmpty))
    }

    func testLexDouble() {
        var lexerInt = Lexer(input: "128")
        var lexerNegativeInt = Lexer(input: "-128")
        var lexerDecimalPlace = Lexer(input: "128.5")
        var lexerDecimalPlaceExponent = Lexer(input: "1.5e2")
        var lexerDecimalPlaceExponentCapitalE = Lexer(input: "1.5E2")
        var lexerDecimalPlacePositiveExponent = Lexer(input: "1.5e+2")
        var lexerDecimalPlaceNegativeExponent = Lexer(input: "1.5e-2")
        var lexerLargestPositiveValue = Lexer(input: "1.7976931348623157e+308")
        var lexerLargestNegativeValue = Lexer(input: "1.7976931348623157e-307")
        var lexerOverflow = Lexer(input: "1.7976931348623157e+309")
        var lexerSpaceBetweenSign = Lexer(input: "- 128")
        var lexerNotNumber = Lexer(input: "a123")
        var lexerEmpty = Lexer(input: "")

        XCTAssertEqual(128, try Double.tokenLexer.consume(from: &lexerInt))
        XCTAssertEqual(-128, try Double.tokenLexer.consume(from: &lexerNegativeInt))
        XCTAssertEqual(128.5, try Double.tokenLexer.consume(from: &lexerDecimalPlace))
        XCTAssertEqual(1.5e2, try Double.tokenLexer.consume(from: &lexerDecimalPlaceExponent))
        XCTAssertEqual(1.5E2, try Double.tokenLexer.consume(from: &lexerDecimalPlaceExponentCapitalE))
        XCTAssertEqual(1.5e+2, try Double.tokenLexer.consume(from: &lexerDecimalPlacePositiveExponent))
        XCTAssertEqual(1.5e-2, try Double.tokenLexer.consume(from: &lexerDecimalPlaceNegativeExponent))
        XCTAssertEqual(1.7976931348623157e+308, try Double.tokenLexer.consume(from: &lexerLargestPositiveValue))
        XCTAssertEqual(1.7976931348623157e-307, try Double.tokenLexer.consume(from: &lexerLargestNegativeValue))
        XCTAssertEqual(.infinity, try Double.tokenLexer.consume(from: &lexerOverflow))
        XCTAssertThrowsError(try Double.tokenLexer.consume(from: &lexerSpaceBetweenSign))
        XCTAssertThrowsError(try Double.tokenLexer.consume(from: &lexerNotNumber))
        XCTAssertThrowsError(try Double.tokenLexer.consume(from: &lexerEmpty))
    }

    func testPerformance() {
        let tokenLexer = Double.tokenLexer

        measure {
            do {
                for _ in 0..<100 {
                    var lexerInt = Lexer(input: "128")
                    var lexerNegativeInt = Lexer(input: "-128")
                    var lexerDecimalPlace = Lexer(input: "128.5")
                    var lexerDecimalPlaceExponent = Lexer(input: "1.5e2")
                    var lexerDecimalPlaceExponentCapitalE = Lexer(input: "1.5E2")
                    var lexerDecimalPlacePositiveExponent = Lexer(input: "1.5e+2")
                    var lexerDecimalPlaceNegativeExponent = Lexer(input: "1.5e-2")
                    var lexerLargestPositiveValue = Lexer(input: "1.7976931348623157e+308")
                    var lexerLargestNegativeValue = Lexer(input: "1.7976931348623157e-307")

                    _ = try tokenLexer.consume(from: &lexerInt)
                    _ = try tokenLexer.consume(from: &lexerNegativeInt)
                    _ = try tokenLexer.consume(from: &lexerDecimalPlace)
                    _ = try tokenLexer.consume(from: &lexerDecimalPlaceExponent)
                    _ = try tokenLexer.consume(from: &lexerDecimalPlaceExponentCapitalE)
                    _ = try tokenLexer.consume(from: &lexerDecimalPlacePositiveExponent)
                    _ = try tokenLexer.consume(from: &lexerDecimalPlaceNegativeExponent)
                    _ = try tokenLexer.consume(from: &lexerLargestPositiveValue)
                    _ = try tokenLexer.consume(from: &lexerLargestNegativeValue)
                }
            } catch {

            }
        }
    }
}
