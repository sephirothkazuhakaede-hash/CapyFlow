import BitChordCore
import SwiftUI

// Ports ui/theme/Theme.kt. Android shipped SF Pro Display and hand-picked colours to look like
// Apple Music; on iOS the system font and semantic colours are that look already, so the palette
// only names the few values the app draws that iOS has no semantic colour for.

enum AppTheme {
    /// CapyFlow's purple palette for badges, controls, and selection states.
    static let accentRed = Color(red: 0x8D / 255, green: 0x5B / 255, blue: 0xC7 / 255)
    static let accent = Color(red: 0xA0 / 255, green: 0x70 / 255, blue: 0xE0 / 255)
    static let cream = Color(red: 0xF5 / 255, green: 0xEE / 255, blue: 0xFF / 255)
    static let creamElevated = Color(red: 0xE9 / 255, green: 0xD9 / 255, blue: 0xF8 / 255)
    static let cocoa = Color(red: 0x5B / 255, green: 0x3D / 255, blue: 0x78 / 255)
    static let textPrimary = Color(red: 0x6D / 255, green: 0x45 / 255, blue: 0xA0 / 255)
    static let textSecondary = Color(red: 0x8E / 255, green: 0x6C / 255, blue: 0xB8 / 255)
    static let lyricsPrimary = Color(red: 0xE0 / 255, green: 0xC6 / 255, blue: 0xFF / 255)
    static let lyricsSecondary = Color(red: 0xB9 / 255, green: 0x8D / 255, blue: 0xE6 / 255)
    static let lyricsAccent = Color(red: 0xC9 / 255, green: 0x8B / 255, blue: 0xFF / 255)
    static let background = Color(red: 0xED / 255, green: 0xE0 / 255, blue: 0xFA / 255)
    static let backgroundDeep = Color(red: 0xDC / 255, green: 0xC8 / 255, blue: 0xF0 / 255)
    static let sheetBackground = Color(red: 0x4B / 255, green: 0x35 / 255, blue: 0x66 / 255)
    static let searchFieldBackground = Color(red: 0x9A / 255, green: 0x78 / 255, blue: 0xBC / 255)
    static let searchFieldSelection = Color(red: 0x5B / 255, green: 0x3D / 255, blue: 0x78 / 255)
    static let searchFilterBackground = Color(red: 0xB9 / 255, green: 0x98 / 255, blue: 0xD4 / 255)

    /// The page gutter every shelf and row lines up on (Android's `PAGE_GUTTER`).
    static let gutter: CGFloat = 16
    /// Thumbnail corner shared by rows, the mini player and cards (Android's 8 dp).
    static let artCorner: CGFloat = 8
    /// The floating bars never run wider than this on an iPad or in landscape
    /// (Android's `FLOATING_BAR_MAX_WIDTH`).
    static let floatingBarMaxWidth: CGFloat = 640

    /// Heavy, tight typography — the backbone of the Apple Music look (Theme.kt's type scale).
    enum Typeface {
        static let display = Font.system(size: 34, weight: .heavy)
        static let headlineLarge = Font.system(size: 30, weight: .heavy)
        static let headline = Font.system(size: 22, weight: .bold)
        static let titleLarge = Font.system(size: 20, weight: .bold)
        static let title = Font.system(size: 16, weight: .semibold)
        static let body = Font.system(size: 16)
        static let bodySmall = Font.system(size: 14)
        static let label = Font.system(size: 12, weight: .semibold)
        static let labelSmall = Font.system(size: 11, weight: .semibold)
    }
}

extension ThemeMode {
    /// The colour scheme to force on the window: nil follows the system (Android's
    /// `isSystemInDarkTheme()` under `ThemeMode.SYSTEM`).
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// The UIKit style the same choice maps onto, for windows SwiftUI doesn't own (the sign-in
    /// web view, share sheets).
    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }
}
