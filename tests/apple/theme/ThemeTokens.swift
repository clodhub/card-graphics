import Foundation

public struct ThemeSurfaces: Codable, Equatable, Sendable {
    public var base, `default`, raised: ThemeColour
}

public struct ThemeTextColours: Codable, Equatable, Sendable {
    public var primary, secondary, muted: ThemeColour
}

public struct ThemeActions: Codable, Equatable, Sendable {
    public var primary, onPrimary, primaryHover, primaryPressed: ThemeColour
}

public struct ThemeBorders: Codable, Equatable, Sendable {
    public var `default`: ThemeColour
}

public struct ThemeStatuses: Codable, Equatable, Sendable {
    public var error, success, warning, info: ThemeColour
}

public struct ThemeColours: Codable, Equatable, Sendable {
    public var surface: ThemeSurfaces
    public var text: ThemeTextColours
    public var action: ThemeActions
    public var border: ThemeBorders
    public var status: ThemeStatuses
    public var extra: [String: ThemeColour]

    func value(_ path: String) -> ThemeColour {
        switch path {
        case "surface.base": surface.base
        case "surface.default": surface.default
        case "surface.raised": surface.raised
        case "text.primary": text.primary
        case "text.secondary": text.secondary
        case "text.muted": text.muted
        case "action.primary": action.primary
        case "action.onPrimary": action.onPrimary
        case "action.primaryHover": action.primaryHover
        case "action.primaryPressed": action.primaryPressed
        case "border.default": border.default
        case "status.error": status.error
        case "status.success": status.success
        case "status.warning": status.warning
        case "status.info": status.info
        default: preconditionFailure("Unknown theme colour \(path)")
        }
    }
}

public struct ThemeFontStacks: Codable, Equatable, Sendable {
    public let heading, body: [String]
}

public enum ThemeTypeStepName: String, CaseIterable, Sendable {
    case display, title, heading, subheading, label, bodyLarge, body, bodySmall, caption
}

public struct ThemeTypeStep: Codable, Equatable, Sendable {
    public let family: String
    public let size, compactSize: Double
    public let weight: Int
    public let lineHeight: Double
    public let letterSpacing: CGFloat
}

public struct ThemeTypeScale: Codable, Equatable, Sendable {
    public let display, title, heading, subheading, label, bodyLarge, body, bodySmall, caption: ThemeTypeStep

    public subscript(_ name: ThemeTypeStepName) -> ThemeTypeStep {
        switch name {
        case .display: display
        case .title: title
        case .heading: heading
        case .subheading: subheading
        case .label: label
        case .bodyLarge: bodyLarge
        case .body: body
        case .bodySmall: bodySmall
        case .caption: caption
        }
    }
}

public struct ThemeGap: Codable, Equatable, Sendable {
    public let gap: CGFloat
}

public struct ThemeControlSpace: Codable, Equatable, Sendable {
    public let gap, padding: CGFloat
}

public struct ThemePanelSpace: Codable, Equatable, Sendable {
    public let padding: CGFloat
}

public struct ThemeSpacing: Codable, Equatable, Sendable {
    public let inline: ThemeGap
    public let control: ThemeControlSpace
    public let panel: ThemePanelSpace
    public let section: ThemeGap
}

public struct ThemeRadii: Codable, Equatable, Sendable {
    public let tag, control, panel, pill: CGFloat
}

public struct ThemeShadow: Codable, Equatable, Sendable {
    public let colour: ThemeColour
    public let x, y, blur, spread: CGFloat
    public let inset: Bool
}

public struct ThemeShadows: Codable, Equatable, Sendable {
    public let raised, floating, overlay: [ThemeShadow]
}

public struct ThemeDurations: Codable, Equatable, Sendable {
    public let short, medium, long: Double
}

public struct ThemeEasings: Codable, Equatable, Sendable {
    public let standard, enter, exit: [Double]
}

public struct ThemeMotion: Codable, Equatable, Sendable {
    public let duration: ThemeDurations
    public let easing: ThemeEasings
}

public struct ThemeFontAxis: Codable, Equatable, Sendable {
    public let tag: String
    public let min, max, `default`: Double
}

public struct ThemeFontWeightRange: Codable, Equatable, Sendable {
    public let min, max: Double
}

public struct ThemeFontFile: Codable, Equatable, Sendable {
    public let packaged, installed, format, sha256, postScriptName, style: String
    public let weight: ThemeFontWeightRange
    public let axes: [ThemeFontAxis]?
    public let platforms: [String]
}

public struct ThemeFontLicence: Codable, Equatable, Sendable {
    public let spdx, packaged, installed, notice, sha256, copyright: String
    public let reservedNames: [String]
}

public struct ThemeFontSource: Codable, Equatable, Sendable {
    public let repository, revision, path, purl: String
}

public struct ThemeFontRecord: Codable, Equatable, Sendable {
    public let family: String
    public let fallbacks: [String]
    public let files: [ThemeFontFile]
    public let licence: ThemeFontLicence
    public let source: ThemeFontSource
}

public struct ThemeTokens: Codable, Equatable, Sendable {
    public let name, scheme: String
    public var colour: ThemeColours
    public var derived: [String]
    public let font: ThemeFontStacks
    public let type: ThemeTypeScale
    public let space: ThemeSpacing
    public let radius: ThemeRadii
    public let shadow: ThemeShadows
    public let motion: ThemeMotion
    public let fonts: [ThemeFontRecord]

    public static let current = try! resolved(primaryColour: ThemeInstalled.primaryColour)

    public static func resolved(primaryColour: String? = nil) throws(ThemeError) -> ThemeTokens {
        try ThemeInstalled.base.resolved(primaryColour: primaryColour)
    }

    private static let roles = [
        "surface.base", "surface.default", "surface.raised", "text.primary", "text.secondary", "text.muted",
        "action.primary", "action.onPrimary", "action.primaryHover", "action.primaryPressed", "border.default",
        "status.error", "status.success", "status.warning", "status.info",
    ]

    func resolved(primaryColour: String?) throws(ThemeError) -> ThemeTokens {
        guard let primary = try ThemeColour.setting(primaryColour) else { return self }
        var result = self
        let direction = scheme == "dark" ? 1.0 : -1.0
        result.colour.action.primary = primary
        result.colour.action.primaryHover = adjustLightness(primary, direction * 0.1)
        result.colour.action.primaryPressed = adjustLightness(primary, direction * 0.2)
        result.derived += ["colour.action.primaryHover", "colour.action.primaryPressed"]
        if derived.contains("colour.status.info") { result.colour.status.info = primary }
        let fills = [result.colour.action.primary, result.colour.action.primaryHover, result.colour.action.primaryPressed]
        func lowest(_ text: ThemeColour) -> Double {
            fills.map { contrastRatio(text, $0) }.min()!
        }
        if lowest(colour.action.onPrimary) < 4.5 {
            let black = ThemeColour(rgba: 0x000000ff), white = ThemeColour(rgba: 0xffffffff)
            result.colour.action.onPrimary = lowest(black) > lowest(white) ? black : white
            result.derived.append("colour.action.onPrimary")
        }
        result.derived = Self.roles.map { "colour." + $0 }.filter { result.derived.contains($0) }
        let failing = result.readablePairs().filter { !$0.passes }
        if !failing.isEmpty { throw .unreadableTheme(pairs: failing) }
        return result
    }

    func readablePairs() -> [ThemeReadablePair] {
        let base = colour.surface.base
        let panel = colourOver(colour.surface.default, base)
        let raised = colourOver(colour.surface.raised, panel)
        let grounds = ["surface.base": base, "surface.default": panel, "surface.raised": raised,
                       "action.primary": colour.action.primary, "action.primaryHover": colour.action.primaryHover,
                       "action.primaryPressed": colour.action.primaryPressed]
        let text = ["text.primary", "text.secondary", "text.muted", "action.primary", "action.primaryHover", "action.primaryPressed"]
        let status = ["status.error", "status.success", "status.warning", "status.info"]
        let pairs = text.flatMap { foreground in
            ["surface.base", "surface.default", "surface.raised"].map { (foreground, $0) }
        } + ["action.primary", "action.primaryHover", "action.primaryPressed"].map { ("action.onPrimary", $0) }
            + status.flatMap { foreground in ["surface.base", "surface.default"].map { (foreground, $0) } }
        return pairs.map { foreground, background in
            let ratio = contrastRatio(colour.value(foreground), grounds[background]!)
            return ThemeReadablePair(foreground: "colour." + foreground, background: "colour." + background,
                                     ratio: floor(ratio * 100) / 100, minimum: 4.5, passes: ratio >= 4.5)
        }
    }
}

public func extraColour(_ tokens: ThemeTokens, _ name: String) -> ThemeColour? {
    tokens.colour.extra[name]
}
