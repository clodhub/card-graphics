import Foundation

private let settingWhitespace = CharacterSet(charactersIn: "\u{0009}\u{000a}\u{000b}\u{000c}\u{000d}\u{0020}\u{00a0}\u{1680}\u{2000}\u{2001}\u{2002}\u{2003}\u{2004}\u{2005}\u{2006}\u{2007}\u{2008}\u{2009}\u{200a}\u{2028}\u{2029}\u{202f}\u{205f}\u{3000}\u{feff}")

public struct ThemeReadablePair: Codable, Equatable, Sendable {
    public let foreground: String
    public let background: String
    public let ratio: Double
    public let minimum: Double
    public let passes: Bool
}

public enum ThemeError: Error, Equatable, Sendable {
    case invalidColour(value: String)
    case unreadableTheme(pairs: [ThemeReadablePair])

    public var name: String {
        switch self {
        case .invalidColour: "InvalidColour"
        case .unreadableTheme: "UnreadableTheme"
        }
    }

    public var code: Int {
        switch self {
        case .invalidColour: 2
        case .unreadableTheme: 3
        }
    }
}

public struct ThemeColour: Codable, Equatable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let alpha: Double

    public init(rgba: UInt32) {
        red = Double((rgba >> 24) & 255) / 255
        green = Double((rgba >> 16) & 255) / 255
        blue = Double((rgba >> 8) & 255) / 255
        alpha = Double(rgba & 255) / 255
    }

    public init?(hex: String) {
        guard hex.hasPrefix("#"), hex.count == 7 || hex.count == 9,
              hex.dropFirst().allSatisfy({ $0.isASCII && $0.isHexDigit }),
              let value = UInt32(hex.dropFirst(), radix: 16) else { return nil }
        self.init(rgba: hex.count == 7 ? value << 8 | 255 : value)
    }

    public var hex: String {
        let digits = [red, green, blue, alpha].map { Int(floor($0 * 255 + 0.5)) }
        return "#" + digits.prefix(digits[3] == 255 ? 3 : 4).map { String(format: "%02x", $0) }.joined()
    }

    public static func setting(_ value: String?) throws(ThemeError) -> ThemeColour? {
        guard let value else { return nil }
        if value.isEmpty || value == "none" || value == "{{primaryColour}}" { return nil }
        var text = value.trimmingCharacters(in: settingWhitespace)
        if text.prefix(3).lowercased() == "hex", let next = text.dropFirst(3).unicodeScalars.first,
           settingWhitespace.contains(next) {
            text = String(text.dropFirst(3)).trimmingCharacters(in: settingWhitespace)
        } else if text.hasPrefix("#") {
            text.removeFirst()
        }
        guard text.count == 6, let colour = ThemeColour(hex: "#" + text) else {
            throw .invalidColour(value: value)
        }
        return colour
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let colour = ThemeColour(hex: text) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected a hexadecimal colour")
        }
        self = colour
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(hex)
    }
}

private func colour(_ red: Double, _ green: Double, _ blue: Double) -> ThemeColour {
    let bytes = [red, green, blue].map { UInt32(floor($0 + 0.5)) }
    return ThemeColour(rgba: bytes[0] << 24 | bytes[1] << 16 | bytes[2] << 8 | 255)
}

private func byteChannel(_ value: Double) -> Double {
    floor(value * 255 + 0.5)
}

public func colourOver(_ foreground: ThemeColour, _ ground: ThemeColour) -> ThemeColour {
    precondition(ground.alpha == 1)
    let a = foreground.alpha
    return colour(byteChannel(foreground.red) * a + byteChannel(ground.red) * (1 - a),
                  byteChannel(foreground.green) * a + byteChannel(ground.green) * (1 - a),
                  byteChannel(foreground.blue) * a + byteChannel(ground.blue) * (1 - a))
}

public func colourMix(_ from: ThemeColour, _ to: ThemeColour, _ amount: Double) -> ThemeColour {
    precondition(amount.isFinite && (0...1).contains(amount))
    func mix(_ first: Double, _ second: Double) -> Double {
        let start = byteChannel(first)
        return start + (byteChannel(second) - start) * amount
    }
    return colour(mix(from.red, to.red), mix(from.green, to.green), mix(from.blue, to.blue))
}

private func lightnessParts(_ value: ThemeColour) -> (Double, Double, Double) {
    let red = value.red, green = value.green, blue = value.blue
    let high = max(red, green, blue), low = min(red, green, blue)
    let light = (low + high) / 2
    let difference = high - low, epsilon = 1.0 / 100000
    var hue = Double.nan, saturation = 0.0
    if difference != 0 {
        saturation = abs(light) <= epsilon || abs(1 - light) < epsilon ? 0
            : (high - light) / min(light, 1 - light)
        if high == red { hue = (green - blue) / difference + (green < blue ? 6 : 0) }
        else if high == green { hue = (blue - red) / difference + 2 }
        else { hue = (red - green) / difference + 4 }
        hue = hue * 60
    }
    if saturation < 0 { hue += 180; saturation = abs(saturation) }
    if hue >= 360 { hue -= 360 }
    if saturation <= epsilon { hue = .nan; saturation = 0 }
    return (hue, saturation * 100, light * 100)
}

private func fromLightness(_ hue: Double, _ saturation: Double, _ lightness: Double) -> ThemeColour {
    let saturation = saturation / 100, lightness = lightness / 100
    func channel(_ offset: Double) -> Double {
        let position = (offset + hue / 30).truncatingRemainder(dividingBy: 12)
        let amplitude = saturation * min(lightness, 1 - lightness)
        return lightness - amplitude * max(-1, min(position - 3, 9 - position, 1))
    }
    return colour(channel(0) * 255, channel(8) * 255, channel(4) * 255)
}

public func withLightness(_ colour: ThemeColour, _ lightness: Double) -> ThemeColour {
    precondition(lightness.isFinite && (0...1).contains(lightness))
    let (hue, saturation, _) = lightnessParts(colour)
    return fromLightness(hue.isNaN ? 0 : hue, saturation, lightness * 100)
}

public func adjustLightness(_ colour: ThemeColour, _ delta: Double) -> ThemeColour {
    precondition(delta.isFinite && (-1...1).contains(delta))
    let (hue, saturation, lightness) = lightnessParts(colour)
    return fromLightness(hue.isNaN ? 0 : hue, saturation, min(0.95, max(0.05, lightness / 100 + delta)) * 100)
}

public func contrastRatio(_ foreground: ThemeColour, _ ground: ThemeColour) -> Double {
    func luminance(_ colour: ThemeColour) -> Double {
        let red = themeLinearValue(Int(byteChannel(colour.red)))
        let green = themeLinearValue(Int(byteChannel(colour.green)))
        let blue = themeLinearValue(Int(byteChannel(colour.blue)))
        return (0.2126 * red + 0.7152 * green) + 0.0722 * blue
    }
    let first = luminance(colourOver(foreground, ground)), second = luminance(ground)
    return (max(first, second) + 0.05) / (min(first, second) + 0.05)
}

public func moreReadable(_ first: ThemeColour, _ second: ThemeColour, _ ground: ThemeColour) -> ThemeColour {
    contrastRatio(second, ground) > contrastRatio(first, ground) ? second : first
}
