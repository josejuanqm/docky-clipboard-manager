import Foundation
import LinkPresentation
import SwiftUI

/// Rich URL preview using Apple's LinkPresentation framework. Same view
/// type Messages uses for iMessage links. Fetches OG metadata (title,
/// image, icon) and renders it. Metadata is cached per URL so scrolling
/// past a card doesn't re-fetch.
struct LinkPreview: NSViewRepresentable {
    let url: URL

    func makeNSView(context: Context) -> LPLinkView {
        let initial = LPLinkMetadata()
        initial.originalURL = url
        let view = LPLinkView(metadata: initial)
        view.translatesAutoresizingMaskIntoConstraints = false
        Task { @MainActor in
            if let metadata = await LinkMetadataCache.shared.metadata(for: url) {
                view.metadata = metadata
            }
        }
        return view
    }

    func updateNSView(_ nsView: LPLinkView, context: Context) {
        if nsView.metadata.originalURL != url {
            let placeholder = LPLinkMetadata()
            placeholder.originalURL = url
            nsView.metadata = placeholder
            Task { @MainActor in
                if let metadata = await LinkMetadataCache.shared.metadata(for: url) {
                    nsView.metadata = metadata
                }
            }
        }
    }

    /// LPLinkView's intrinsic size grows with the OG image. Clamp so the
    /// card stays square instead of bulging vertically.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: LPLinkView, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
    }
}

/// Memoizes LPMetadataProvider results so a URL is only fetched once per
/// process lifetime. Concurrent requests for the same URL await the same
/// in-flight task.
@MainActor
final class LinkMetadataCache {
    static let shared = LinkMetadataCache()

    private var cached: [URL: LPLinkMetadata] = [:]
    private var inFlight: [URL: Task<LPLinkMetadata?, Never>] = [:]

    func metadata(for url: URL) async -> LPLinkMetadata? {
        if let hit = cached[url] { return hit }
        if let existing = inFlight[url] { return await existing.value }

        let task = Task { () -> LPLinkMetadata? in
            await withCheckedContinuation { (cont: CheckedContinuation<LPLinkMetadata?, Never>) in
                let provider = LPMetadataProvider()
                provider.timeout = 6
                provider.startFetchingMetadata(for: url) { metadata, _ in
                    cont.resume(returning: metadata)
                }
            }
        }
        inFlight[url] = task
        let result = await task.value
        inFlight.removeValue(forKey: url)
        if let result { cached[url] = result }
        return result
    }
}
