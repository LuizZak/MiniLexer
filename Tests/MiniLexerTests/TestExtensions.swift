import XCTest
import MiniLexer

extension XCTestCase {
    func assertThrowsEof<T>(_ block: @autoclosure () throws -> T, file: StaticString = #file, line: UInt = #line) {
        do {
            _=try block()
            XCTFail("Expected function to throw", file: file, line: line)
        } catch let error as LexerError {
            switch error {
            case .endOfStringError:
                // Success
                break
            default:
                XCTFail("Expected function to throw end-of-file error, but received error: '\(error)'", file: file, line: line)
            }
        } catch {
            XCTFail("Expected function to throw 'LexerError', but received: '\(error)'", file: file, line: line)
        }
    }
}
