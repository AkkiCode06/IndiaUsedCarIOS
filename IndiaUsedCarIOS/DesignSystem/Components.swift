//
//  Components.swift
//  Reusable Warm Editorial components: buttons, cards, fields, labels.
//  Flat by default — depth from surface color, 1px borders, and type weight.
//

import SwiftUI

// MARK: - Eyebrow label (uppercase, tracked, muted)

struct Eyebrow: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: FontScale.f13, weight: .medium))
            .tracking(1.4)
            .foregroundStyle(Theme.textMuted)
    }
}

// MARK: - Headline / body text helpers

struct Headline: View {
    let text: String
    var size: CGFloat = FontScale.f40
    init(_ text: String, size: CGFloat = FontScale.f40) {
        self.text = text; self.size = size
    }
    var body: some View {
        Text(text)
            .font(Serif.font(size))
            .foregroundStyle(Theme.textPrimary)
            .tracking(-0.5)
            .lineSpacing(2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct BodyText: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: FontScale.f17))
            .foregroundStyle(Theme.textSecondary)
            .lineSpacing(6)   // ~1.6 line-height
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    var enabled: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: FontScale.f17, weight: .medium))
            .foregroundStyle(Theme.bgPrimary)
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
            .background(
                (configuration.isPressed ? Theme.accentHover : Theme.accent)
                    .opacity(enabled ? 1 : 0.4)
            )
            .clipShape(RoundedRectangle(cornerRadius: 6))
        // No scale, no lift — per design language.
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: FontScale.f17, weight: .medium))
            .foregroundStyle(Theme.textPrimary)
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
            .background(configuration.isPressed ? Theme.bgSecondary : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Theme.border, lineWidth: 1)
            )
    }
}

// MARK: - Card (flat surface lift)

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) { content }
            .padding(Space.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.bgSecondary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Editorial text field (focus = 2px accent outline)

struct EditorialField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var autocaps: TextInputAutocapitalization = .never
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Eyebrow(label)
            TextField(placeholder, text: $text)
                .focused($focused)
                .font(.system(size: FontScale.f17))
                .foregroundStyle(Theme.textPrimary)
                .keyboardType(keyboard)
                .textInputAutocapitalization(autocaps)
                .autocorrectionDisabled()
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(Theme.bgPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(focused ? Theme.accent : Theme.border,
                                lineWidth: focused ? 2 : 1)
                )
        }
    }
}

// MARK: - Status pill / flag row

struct FlagRow: View {
    let label: String
    let value: String
    var tone: Color = Theme.textPrimary

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.system(size: FontScale.f15))
                .foregroundStyle(Theme.textSecondary)
            Spacer(minLength: Space.md)
            Text(value)
                .font(.system(size: FontScale.f15, weight: .medium))
                .foregroundStyle(tone)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Hairline divider

struct Hairline: View {
    var body: some View {
        Rectangle().fill(Theme.border).frame(height: 1)
    }
}

// MARK: - Screen background

struct EditorialBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.background(Theme.bgPrimary.ignoresSafeArea())
    }
}

extension View {
    func editorialBackground() -> some View { modifier(EditorialBackground()) }
}
