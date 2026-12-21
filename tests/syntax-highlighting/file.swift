import Foundation
import RegexBuilder

let task = Task { @MainActor in
  let test = SyntaxHighlightingTest<Int, Double, Expression>()
  test.🤯()
  return true
}

print(await task.value ? "🤩" : 10_000_000.description)

@MainActor
class SyntaxHighlightingTest<each Value> where repeat each Value: Comparable {

  @Limited(0...5) var number = 0

  func tuple() {
    let point = (x: 42, y: 0)
    switch point {
    case (0, 0):
      /* Origin */
      print("""
      "This" is a multiline string,
      triggered by the origin \((0, 0))!
      """)
    case let (x, 0):
      print(x)
    default:
      break
    }
  }

  #if os(Linux)
  func returnsFunc() -> (Int, Int) -> Bool {
    { ($0 % 2 == 0 && $1 % 2 == 0) || Bool.random() }
  }
  #endif

  func regex() {
    let regex = #/(0|(1(01*0)*1))/# // copied from Wikipedia
    let MORE = Regex {
      Capture {
        ZeroOrMore { "." }
        ","
      }
    }
    let arr: [Any] = [regex, MORE]
    print(arr.map(\.self).description + "\n")
  }

  func macros() {
    _ = #Predicate<String> { str in
      str.count > 5
    }
    assert(#line == 51)
  }

  internal func 🤯() {
    let regex: Regex = /2/ // This should actually be recognized as a regex literal (currently,
                           // only extended regex literals with #/current/# are being recognized as such)
    let current = 100/20/2 // This, however, is a poorly formatted division, no regex
    print("Result: \(current)".contains(regex))
  }

}

@propertyWrapper
public struct Limited {

  public private(set) var range: any RangeExpression
  fileprivate var value: Int

  public var wrappedValue: Int {
    get { value }
    set {
      guard let range = range as? ClosedRange<Int> else {
        return
      }
      value = Self.fit(newValue, into: range)
    }
  }

  init(wrappedValue: Int, _ range: any RangeExpression<Int>) {
    self.range = range
    self.value = Self.fit(wrappedValue, into: range as! ClosedRange<Int>)
  }

  static func fit(_ value: Int, into range: ClosedRange<Int>) -> Int {
    if range ~= value {
      value
    } else if range.upperBound <= value {
      range.upperBound
    } else {
      range.lowerBound
    }
  }

}

indirect enum Expression: Comparable {

  case num(Int)
  case add(Expression, Expression)
  case multiply(Expression, Expression)

  static var importantExpression: Self {
    add(.multiply(.num(0), .num(1)), .num(2))
  }

}
