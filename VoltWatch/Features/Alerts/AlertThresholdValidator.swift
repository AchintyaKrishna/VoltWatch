import Foundation

enum ValidationResult: Equatable {
    case valid(threshold: Int)
    case invalid(message: String)

    var threshold: Int? {
        guard case .valid(let t) = self else { return nil }
        return t
    }

    var errorMessage: String? {
        guard case .invalid(let m) = self else { return nil }
        return m
    }

    var isValid: Bool {
        if case .valid = self { return true }
        return false
    }
}

enum AlertThresholdValidator {

    static let validRange: ClosedRange<Int> = 1...99

    static func validate(_ input: String) -> ValidationResult {
        let trimmed = input.trimmingCharacters(in: .whitespaces)

        guard !trimmed.isEmpty else {
            return .invalid(message: "Enter a percentage between 1 and 99.")
        }

        guard let value = Int(trimmed) else {
            return .invalid(message: "Please enter a whole number.")
        }

        guard validRange.contains(value) else {
            if value <= 0 {
                return .invalid(message: "Threshold must be at least 1%.")
            } else {
                return .invalid(message: "Threshold must be less than 100%.")
            }
        }

        return .valid(threshold: value)
    }

    static func sanitise(_ input: String) -> String {
        input.filter(\.isNumber)
    }
}
