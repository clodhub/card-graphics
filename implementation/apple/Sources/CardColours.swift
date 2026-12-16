import Foundation

public struct CardColours: Codable, Equatable, Sendable {
    public let paper, paperText, paperAccent: ThemeColour
}

public struct CardReadablePair: Codable, Equatable, Sendable {
    public let foreground, background: String
    public let ratio, minimum: Double
    public let passes: Bool
}

public struct CardThemeError: Error, Equatable, Sendable {
    public let data: [CardReadablePair]
    public var name: String { "UnreadableCardTheme" }
    public var code: Int { 1 }
}

public func cardColours(_ tokens: ThemeTokens) throws(CardThemeError) -> CardColours {
    let c = tokens.colour, base = c.surface.base, dark = tokens.scheme == "dark"
    let panel = colourOver(c.surface.default, base), text = colourOver(c.text.primary, base)
    let paper = colourOver(extraColour(tokens, "paper") ?? (dark ? text : panel), base)
    let ink = colourOver(extraColour(tokens, "paperText") ?? (dark ? base : text), paper)
    let written = extraColour(tokens, "paperAccent")
    var accent = written ?? ink
    if written == nil {
        let error = colourOver(c.status.error, paper)
        for step in 0...10 {
            let mixed = colourMix(error, ink, Double(step) / 10)
            if contrastRatio(mixed, paper) >= 4.5 { accent = mixed; break }
        }
    }
    let result = CardColours(paper: paper, paperText: ink, paperAccent: colourOver(accent, paper))
    let pairs = [("paperText", result.paperText), ("paperAccent", result.paperAccent)].compactMap { name, colour in
        let ratio = contrastRatio(colour, paper)
        return ratio < 4.5 ? CardReadablePair(foreground: name, background: "paper", ratio: ratio,
            minimum: 4.5, passes: false) : nil
    }
    if !pairs.isEmpty { throw CardThemeError(data: pairs) }
    return result
}
