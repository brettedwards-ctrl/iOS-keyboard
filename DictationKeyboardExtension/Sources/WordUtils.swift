import Foundation

struct WordUtils {
    static func deleteLastWord(from text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return "" }

        let components = trimmed.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard !components.isEmpty else { return "" }

        let withoutLast = components.dropLast().joined(separator: " ")
        return withoutLast.isEmpty ? "" : withoutLast + " "
    }

    static func getWords(from text: String) -> [String] {
        return text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    }
}
