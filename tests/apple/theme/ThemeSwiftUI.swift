import SwiftUI
import CoreText
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public extension Color {
    init(_ colour: ThemeColour) {
        self.init(.sRGB, red: colour.red, green: colour.green, blue: colour.blue, opacity: colour.alpha)
    }
}

public struct ThemeShellAppearance {
    public let tint: Color
    public let colourScheme: ColorScheme
    public let background: Color
    public let foreground: Color
}

public extension ThemeTokens {
    var shell: ThemeShellAppearance {
        ThemeShellAppearance(tint: Color(colour.action.primary), colourScheme: scheme == "dark" ? .dark : .light,
            background: Color(colour.surface.base), foreground: Color(colourOver(colour.text.primary, colour.surface.base)))
    }
}

public enum ThemeFonts {
    public static func missing() -> [String] {
        var names: [String] = []
        for record in ThemeTokens.current.fonts {
            for file in record.files where file.platforms.contains("apple") {
                if !names.contains(file.postScriptName) { names.append(file.postScriptName) }
            }
        }
        let available = Set(CTFontManagerCopyAvailablePostScriptNames() as! [String])
        return names.filter { !available.contains($0) }
    }

    public static func font(_ step: ThemeTypeStepName, compact: Bool = false) -> Font {
        Font(platformFont(step, compact: compact))
    }

    private static func weight(_ value: Int) -> Font.Weight {
        switch value {
        case ..<150: .ultraLight
        case ..<250: .thin
        case ..<350: .light
        case ..<450: .regular
        case ..<550: .medium
        case ..<650: .semibold
        case ..<750: .bold
        case ..<850: .heavy
        default: .black
        }
    }

    private static func systemFont(_ stack: [String], size: CGFloat, weight value: Int) -> CTFont {
        let generic = stack.last ?? "sans-serif"
        #if canImport(UIKit)
        let design: UIFontDescriptor.SystemDesign = switch generic {
        case "serif", "ui-serif": .serif
        case "monospace", "ui-monospace": .monospaced
        case "ui-rounded": .rounded
        default: .default
        }
        let nativeWeight: UIFont.Weight = switch weight(value) {
        case .ultraLight: .ultraLight
        case .thin: .thin
        case .light: .light
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        case .black: .black
        default: .regular
        }
        let font = UIFont.systemFont(ofSize: size, weight: nativeWeight)
        return UIFont(descriptor: font.fontDescriptor.withDesign(design) ?? font.fontDescriptor, size: size)
        #else
        let design: NSFontDescriptor.SystemDesign = switch generic {
        case "serif", "ui-serif": .serif
        case "monospace", "ui-monospace": .monospaced
        case "ui-rounded": .rounded
        default: .default
        }
        let font = NSFont.systemFont(ofSize: size, weight: NSFont.Weight(CGFloat(value - 400) / 500))
        return NSFont(descriptor: font.fontDescriptor.withDesign(design) ?? font.fontDescriptor, size: size)! as CTFont
        #endif
    }

    static func platformFont(_ step: ThemeTypeStepName, compact: Bool, category: String? = nil) -> CTFont {
        let tokens = ThemeTokens.current
        let value = tokens.type[step]
        let size = CGFloat((compact ? value.compactSize : value.size) * 16)
        let stack = value.family == "heading" ? tokens.font.heading : tokens.font.body
        let record = tokens.fonts.first { $0.family == stack.first }
        let file = record?.files.first {
            $0.platforms.contains("apple") && Double(value.weight) >= $0.weight.min && Double(value.weight) <= $0.weight.max
        }
        let font: CTFont
        if let file {
            var variations: [NSNumber: NSNumber] = [:]
            for axis in file.axes ?? [] {
                let tag = axis.tag.utf8.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
                variations[NSNumber(value: tag)] = NSNumber(value: axis.tag == "wght" ? Double(value.weight) : axis.default)
            }
            let descriptor = CTFontDescriptorCreateWithAttributes([
                kCTFontNameAttribute: file.postScriptName, kCTFontVariationAttribute: variations,
            ] as CFDictionary)
            font = CTFontCreateWithFontDescriptor(descriptor, size, nil)
        } else {
            font = systemFont(stack, size: size, weight: value.weight)
        }
        #if canImport(UIKit)
        #if os(tvOS)
        let displayStyle: UIFont.TextStyle = .title1
        #else
        let displayStyle: UIFont.TextStyle = .largeTitle
        #endif
        let styles: [ThemeTypeStepName: UIFont.TextStyle] = [
            .display: displayStyle, .title: .title1, .heading: .title2, .subheading: .title3, .label: .headline,
            .bodyLarge: .body, .body: .body, .bodySmall: .subheadline, .caption: .caption1,
        ]
        let traits = category.map { UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(rawValue: $0)) }
        return UIFontMetrics(forTextStyle: styles[step]!).scaledFont(for: font, compatibleWith: traits)
        #else
        return font
        #endif
    }
}

private struct ThemeFontModifier: ViewModifier {
    let step: ThemeTypeStepName
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #if !os(macOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    func body(content: Content) -> some View {
        #if os(macOS)
        let compact = false
        let category: String? = nil
        #else
        let compact = horizontalSizeClass == .compact
        let categories: [DynamicTypeSize: UIContentSizeCategory] = [
            .xSmall: .extraSmall, .small: .small, .medium: .medium, .large: .large,
            .xLarge: .extraLarge, .xxLarge: .extraExtraLarge, .xxxLarge: .extraExtraExtraLarge,
            .accessibility1: .accessibilityMedium, .accessibility2: .accessibilityLarge,
            .accessibility3: .accessibilityExtraLarge, .accessibility4: .accessibilityExtraExtraLarge,
            .accessibility5: .accessibilityExtraExtraExtraLarge,
        ]
        let category = categories[dynamicTypeSize]?.rawValue
        #endif
        let font = ThemeFonts.platformFont(step, compact: compact, category: category)
        let value = ThemeTokens.current.type[step]
        let nativeLineHeight = CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font)
        return content.font(Font(font)).tracking(value.letterSpacing)
            .lineSpacing(CTFontGetSize(font) * value.lineHeight - nativeLineHeight)
    }
}

public extension View {
    func themeFont(_ step: ThemeTypeStepName) -> some View {
        modifier(ThemeFontModifier(step: step))
    }
}
