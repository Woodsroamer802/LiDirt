import SwiftUI
import UIKit

enum LiDirtTypography {
    /// Headers — SF Pro Display.
    static let brand = display(size: 34, weight: .bold)
    static let title = display(size: 24, weight: .semibold)
    static let headline = display(size: 18, weight: .semibold)
    static let navigation = display(size: 17, weight: .semibold)
    static let largeTitle = display(size: 34, weight: .bold)
    static let pageTitle = display(size: 28, weight: .bold)
    static let wordmark = display(size: 17, weight: .bold)

    /// Body copy stays on the system San Francisco face.
    static let body = Font.system(size: 16, weight: .regular, design: .default)
    static let caption = Font.system(size: 13, weight: .medium, design: .default)

    /// Section labels — SF Pro Text.
    static let sectionLabel = text(size: 10, weight: .bold)
    static let sectionEyebrow = text(size: 11, weight: .bold)
    static let formSection = text(size: 13, weight: .semibold)

    /// Numbers — SF Mono.
    static let mono = mono(size: 14, weight: .medium)
    static let score = mono(size: 56, weight: .bold)
    static let metric = mono(size: 28, weight: .bold)
    static let countdown = mono(size: 120, weight: .heavy)

    static func display(size: CGFloat, weight: Font.Weight) -> Font {
        named(displayName(for: weight), size: size, fallback: .system(size: size, weight: weight, design: .default))
    }

    static func text(size: CGFloat, weight: Font.Weight) -> Font {
        named(textName(for: weight), size: size, fallback: .system(size: size, weight: weight, design: .default))
    }

    static func mono(size: CGFloat, weight: Font.Weight) -> Font {
        named(monoName(for: weight), size: size, fallback: .system(size: size, weight: weight, design: .monospaced))
    }

    static func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(formSection)
            .foregroundStyle(LiDirtColors.textMuted)
    }

    static func applyNavigationAppearance() {
        let titleFont = uiFont(displayName(for: .semibold), size: 17, fallbackWeight: .semibold)
        let largeTitleFont = uiFont(displayName(for: .bold), size: 34, fallbackWeight: .bold)
        let buttonFont = uiFont(displayName(for: .semibold), size: 17, fallbackWeight: .semibold)

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(LiDirtColors.gunmetal)
        appearance.titleTextAttributes = [
            .font: titleFont,
            .foregroundColor: UIColor(LiDirtColors.textPrimary)
        ]
        appearance.largeTitleTextAttributes = [
            .font: largeTitleFont,
            .foregroundColor: UIColor(LiDirtColors.textPrimary)
        ]

        let navigationBar = UINavigationBar.appearance()
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.compactScrollEdgeAppearance = appearance

        let buttonAttributes: [NSAttributedString.Key: Any] = [.font: buttonFont]
        UIBarButtonItem.appearance().setTitleTextAttributes(buttonAttributes, for: .normal)
        UIBarButtonItem.appearance().setTitleTextAttributes(buttonAttributes, for: .highlighted)
        UIBarButtonItem.appearance().setTitleTextAttributes(buttonAttributes, for: .disabled)
    }

    private static func named(_ postScriptName: String, size: CGFloat, fallback: Font) -> Font {
        UIFont(name: postScriptName, size: size) != nil
            ? Font.custom(postScriptName, size: size)
            : fallback
    }

    private static func uiFont(_ postScriptName: String, size: CGFloat, fallbackWeight: UIFont.Weight) -> UIFont {
        UIFont(name: postScriptName, size: size) ?? .systemFont(ofSize: size, weight: fallbackWeight)
    }

    private static func displayName(for weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight: return "SFProDisplay-Ultralight"
        case .thin: return "SFProDisplay-Thin"
        case .light: return "SFProDisplay-Light"
        case .medium: return "SFProDisplay-Medium"
        case .semibold: return "SFProDisplay-Semibold"
        case .bold: return "SFProDisplay-Bold"
        case .heavy: return "SFProDisplay-Heavy"
        case .black: return "SFProDisplay-Black"
        default: return "SFProDisplay-Regular"
        }
    }

    private static func textName(for weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight: return "SFProText-Ultralight"
        case .thin: return "SFProText-Thin"
        case .light: return "SFProText-Light"
        case .medium: return "SFProText-Medium"
        case .semibold: return "SFProText-Semibold"
        case .bold: return "SFProText-Bold"
        case .heavy: return "SFProText-Heavy"
        case .black: return "SFProText-Black"
        default: return "SFProText-Regular"
        }
    }

    private static func monoName(for weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin, .light: return "SFMono-Light"
        case .medium: return "SFMono-Medium"
        case .semibold: return "SFMono-Semibold"
        case .bold: return "SFMono-Bold"
        case .heavy, .black: return "SFMono-Heavy"
        default: return "SFMono-Regular"
        }
    }
}

struct LiDirtPrimaryButtonStyle: ButtonStyle {
    var disabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(LiDirtTypography.headline)
            .foregroundStyle(LiDirtColors.gunmetalDeep)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(disabled
                          ? LiDirtColors.textMuted
                          : (configuration.isPressed
                             ? LiDirtColors.constructionYellowPressed
                             : LiDirtColors.constructionYellow))
            )
            .opacity(configuration.isPressed && !disabled ? 0.92 : 1)
    }
}

struct LiDirtSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(LiDirtTypography.headline)
            .foregroundStyle(LiDirtColors.constructionYellow)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(LiDirtColors.constructionYellow, lineWidth: 1.5)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LiDirtColors.gunmetalElevated.opacity(configuration.isPressed ? 0.8 : 1))
                    )
            )
    }
}
