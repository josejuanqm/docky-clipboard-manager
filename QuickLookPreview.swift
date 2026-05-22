import AppKit
import Foundation
import QuickLookUI
import SwiftUI

/// SwiftUI bridge around QLPreviewView. Compact style hides the toolbar
/// since our pane is tight; QuickLook gives proper rendering for source
/// code, PDFs, RTF, images, etc. without us reimplementing each format.
struct QuickLookPreview: NSViewRepresentable {
    let url: URL

    func makeNSView(context: Context) -> QLPreviewView {
        let view = QLPreviewView(frame: .zero, style: .compact) ?? QLPreviewView()
        view.shouldCloseWithWindow = false
        view.previewItem = url as QLPreviewItem
        return view
    }

    func updateNSView(_ nsView: QLPreviewView, context: Context) {
        if (nsView.previewItem as? URL) != url {
            nsView.previewItem = url as QLPreviewItem
        }
    }

    /// Clamp to the proposed size; QLPreviewView's intrinsic size for
    /// large images would otherwise force the card to grow.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: QLPreviewView, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
    }
}

/// Lazily writes a clipboard entry's content to a temp file so QLPreviewView
/// (and external drag receivers that prefer file URLs) have something real
/// to point at. Files-kind entries pass through their existing URL.
@MainActor
final class TempFileCache {
    static let shared = TempFileCache()

    private var urls: [UUID: URL] = [:]

    func url(for entry: ClipboardEntry) -> URL? {
        if let cached = urls[entry.id] { return cached }
        guard let created = create(for: entry) else { return nil }
        urls[entry.id] = created
        return created
    }

    func remove(entryID: UUID) {
        guard let url = urls.removeValue(forKey: entryID) else { return }
        if url.path.hasPrefix(FileManager.default.temporaryDirectory.path) {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func create(for entry: ClipboardEntry) -> URL? {
        switch entry.kind {
        case .text(let s):
            let url = tempURL(id: entry.id, ext: "txt")
            do {
                try s.write(to: url, atomically: true, encoding: .utf8)
                return url
            } catch {
                return nil
            }
        case .image(let img):
            let url = tempURL(id: entry.id, ext: "tiff")
            guard let data = img.tiffRepresentation else { return nil }
            do {
                try data.write(to: url)
                return url
            } catch {
                return nil
            }
        case .files(let fileURLs):
            return fileURLs.first
        }
    }

    private func tempURL(id: UUID, ext: String) -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("Docky-Clipboard-\(id.uuidString).\(ext)")
    }
}
