import AppKit
import SwiftUI

/// Wraps a card in a SwiftUI `.draggable` matching the entry's content
/// type so dropping into another app gives that app the native format
/// (string, image, file URL). The drag preview re-renders the same
/// content view the EntryCard's body uses, so the user sees the
/// payload itself under the cursor instead of a snapshot of the
/// entire card chrome.
struct DraggableEntryModifier: ViewModifier {
    let entry: ClipboardEntry

    func body(content: Content) -> some View {
        switch entry.kind {
        case .text(let s):
            content.draggable(s) { preview }
        case .image(let nsImg):
            content.draggable(Image(nsImage: nsImg)) { preview }
        case .files(let urls):
            if let first = urls.first {
                content.draggable(first) { preview }
            } else {
                content
            }
        }
    }

    @ViewBuilder
    private var preview: some View {
        Group {
            if let color = entry.hexColor, let label = entry.hexColorLabel {
                ColorSwatchPreview(color: color, label: label)
            } else if let url = entry.url {
                LinkPreview(url: url)
            } else if let url = TempFileCache.shared.url(for: entry) {
                QuickLookPreview(url: url)
            } else {
                Color.clear
            }
        }
        .frame(width: 220, height: 220)
        .background(Color(nsColor: .windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
