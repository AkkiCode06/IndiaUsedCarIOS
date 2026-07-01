//
//  Theme.swift
//  Warm Editorial design system — palette, type, spacing.
//
//  Terracotta-on-cream, flat surfaces, typographic depth. One accent per viewport.
//

import SwiftUI

// MARK: - Palette

extension Color {
    init(hex: String) {
        let s = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgb: UInt64 = 0
        s.scanHexInt64(&rgb)
        self.init(
            .sRGB,
            red:   Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue:  Double(rgb & 0xFF) / 255,
            opacity: 1
        )
    }
}

enum Theme {
    static let bgPrimary    = Color(hex: "f4f3ee")   // cream, page
    static let bgSecondary  = Color(hex: "eeede6")   // subtle surface lift
    static let bgInverse    = Color(hex: "191817")   // near-black, inverse sections
    static let textPrimary  = Color(hex: "191817")   // ink
    static let textSecondary = Color(hex: "5a554e")  // warm gray
    static let textMuted    = Color(hex: "8a847a")
    static let accent       = Color(hex: "c96442")   // terracotta
    static let accentHover  = Color(hex: "b55738")
    static let accentSoft   = Color(hex: "e89268")   // callouts
    static let border       = Color(hex: "d8d3c8")
    static let success      = Color(hex: "6b7a3d")
    static let warning      = Color(hex: "c98a42")
    static let danger       = Color(hex: "a53e2a")
}

// MARK: - Typography

/// Serif display face. Iowan Old Style ships with iOS; falls back to Georgia.
enum Serif {
    static func font(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .custom("Iowan Old Style", size: size).weight(weight)
    }
}

/// Modular scale (1.25): 13 / 15 / 17 / 21 / 26 / 32 / 40 / 50 / 62.
enum FontScale {
    static let f13: CGFloat = 13
    static let f15: CGFloat = 15
    static let f17: CGFloat = 17
    static let f21: CGFloat = 21
    static let f26: CGFloat = 26
    static let f32: CGFloat = 32
    static let f40: CGFloat = 40
    static let f50: CGFloat = 50
    static let f62: CGFloat = 62
}

// MARK: - Spacing (8px baseline)

enum Space {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let section: CGFloat = 96
}

// MARK: - Formatting

enum Fmt {
    private static let inrFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_IN")
        f.maximumFractionDigits = 0
        return f
    }()

    static func inr(_ value: Double) -> String {
        "₹" + (inrFormatter.string(from: NSNumber(value: value)) ?? String(Int(value)))
    }

    static func km(_ value: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "en_IN")
        return (f.string(from: NSNumber(value: value)) ?? String(value)) + " km"
    }
}
