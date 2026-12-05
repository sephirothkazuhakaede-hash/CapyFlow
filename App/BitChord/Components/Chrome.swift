import BitChordCore
import SwiftUI

// Ports the app's chrome: ui/components/{FrostedTopBar, TopFadeBlur, BottomFadeScrim,
// SearchField, QueueActionNotice, ArtworkBackdrop}.kt. Android faked Apple's materials with a
// haze library; SwiftUI's materials are the real thing.

/// A frosted bar background (FrostedTopBar.kt), or a solid one with "Reduce dynamic blur" on.
struct FrostedBackground: View {
    var reduceBlur = false

    var body: some View {
        if reduceBlur {
            Rectangle().fill(AppTheme.background)
        } else {
            Rectangle().fill(.bar)
        }
    }
}

/// Fades the page out under the floating bars at the foot of the screen (BottomFadeScrim.kt).
struct BottomFadeScrim: View {
    var height: CGFloat = 120

    var body: some View {
        LinearGradient(
            colors: [AppTheme.background.opacity(0), AppTheme.background.opacity(0.85)],
            startPoint: .top, endPoint: .bottom
        )
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Fades content out under the status bar (TopFadeBlur.kt).
struct TopFadeScrim: View {
    var height: CGFloat = 60

    var body: some View {
        LinearGradient(
            colors: [AppTheme.background.opacity(0.9), AppTheme.background.opacity(0)],
            startPoint: .top, endPoint: .bottom
        )
        .frame(height: height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The search field (SearchField.kt): magnifier, text, clear button; submit runs the search.
struct SearchField: View {
    @Binding var text: String
    var prompt: String = L10n.searchHint
    var focus: FocusState<Bool>.Binding
    var onSubmit: () -> Void = {}

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: AppSymbol.search).foregroundStyle(.secondary)
            ZStack(alignment: .leading) {
                Text(text.isEmpty ? prompt : text)
                    .foregroundStyle(text.isEmpty ? .secondary : AppTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                ClearSearchTextField(text: $text, prompt: prompt, focus: focus, onSubmit: onSubmit)
                    .opacity(0.01)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityIdentifier("search.field")
            }
            .font(.body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = true }
            if !text.isEmpty {
                Button {
                    text = ""
                    // Clearing is to type something else: focus and the keyboard stay (Android's
                    // focusRequester.requestFocus() + keyboardController.show()).
                    focus.wrappedValue = true
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.clearSearch)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(AppTheme.searchFieldBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// The toast a queue action leaves above the mini player (QueueActionNotice.kt): "Song added to
/// queue", "Only the host can do that". It clears itself after a moment.
private struct ClearSearchTextField: UIViewRepresentable {
    @Binding var text: String
    let prompt: String
    var focus: FocusState<Bool>.Binding
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField(frame: .zero)
        field.delegate = context.coordinator
        field.backgroundColor = .clear
        field.layer.backgroundColor = UIColor.clear.cgColor
        field.background = nil
        field.disabledBackground = nil
        field.isOpaque = false
        field.borderStyle = .none
        field.layer.borderWidth = 0
        field.layer.borderColor = UIColor.clear.cgColor
        field.textColor = UIColor(AppTheme.textPrimary)
        field.tintColor = UIColor(AppTheme.accent)
        field.font = UIFont.preferredFont(forTextStyle: .body)
        field.placeholder = prompt
        field.returnKeyType = .search
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.addTarget(context.coordinator, action: #selector(Coordinator.textChanged(_:)), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text { field.text = text }
        if focus.wrappedValue, !field.isFirstResponder { field.becomeFirstResponder() }
        if !focus.wrappedValue, field.isFirstResponder { field.resignFirstResponder() }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: ClearSearchTextField

        init(_ parent: ClearSearchTextField) { self.parent = parent }

        @objc func textChanged(_ field: UITextField) { parent.text = field.text ?? "" }

        func textFieldDidBeginEditing(_ textField: UITextField) { parent.focus.wrappedValue = true }
        func textFieldDidEndEditing(_ textField: UITextField) { parent.focus.wrappedValue = false }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            parent.onSubmit()
            textField.resignFirstResponder()
            return true
        }
    }
}

struct QueueNoticeView: View {
    let notice: QueueNotice

    var body: some View {
        HStack(spacing: 8) {
            if let symbol = notice.symbol {
                Image(systemName: symbol)
            }
            Text(notice.message)
                .lineLimit(2)
        }
        .font(AppTheme.Typeface.bodySmall.weight(.semibold))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.thinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5))
        .accessibilityIdentifier("queueNotice")
    }
}

/// Blurred, dimmed artwork filling a page's background (ArtworkBackdrop.kt), for Now Playing and
/// page headers.
struct ArtworkBackdrop: View {
    let artwork: String?
    var blurRadius: CGFloat = 60
    var dim: Double = 0.35

    var body: some View {
        GeometryReader { proxy in
            ArtworkImage(artwork, pixels: ArtworkSize.header, cornerRadius: 0)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .blur(radius: blurRadius, opaque: true)
                .overlay(Color.black.opacity(dim))
                .clipped()
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
