import AppKit
import SwiftUI

/// Square preview card in the horizontal scroller. Header is app icon
/// and app name (where the copy came from). Body is QLPreviewView.
/// Footer has the content detail (chars, dimensions, file size, or file
/// count) and a relative time. Hover paints a colored border. Tap
/// recopies, drag exports.
struct EntryCard: View {
    let entry: ClipboardEntry
    let history: ClipboardHistory
    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            footer
        }
        .background(.quaternary.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(
                    isHovered ? Color.accentColor.opacity(0.9) : Color.white.opacity(0.08),
                    lineWidth: isHovered ? 2 : 1
                )
        )
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .onTapGesture { history.recopy(entry) }
        .modifier(DraggableEntryModifier(entry: entry))
    }

    private var header: some View {
        HStack(spacing: 5) {
            sourceIcon
                .frame(width: 14, height: 14)
            Text(entry.source?.name ?? "Unknown")
                .font(.system(size: 10, weight: .semibold))
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 4)
            Button(action: { history.remove(entry) }) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 14, height: 14)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.35))
    }

    @ViewBuilder
    private var sourceIcon: some View {
        if let icon = entry.source?.icon {
            Image(nsImage: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            Image(systemName: "questionmark.square.dashed")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
    }

    private var content: some View {
        Group {
            if let color = entry.hexColor, let label = entry.hexColorLabel {
                ColorSwatchPreview(color: color, label: label)
            } else if let webURL = entry.url {
                LinkPreview(url: webURL)
            } else if let url = TempFileCache.shared.url(for: entry) {
                QuickLookPreview(url: url)
            } else {
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }

    private var footer: some View {
        HStack(spacing: 4) {
            Text(entry.footerDetail)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            TimelineView(.periodic(from: .now, by: 30)) { context in
                Text(relativeShort(from: entry.timestamp, to: context.date))
                    .font(.system(size: 9))
                    .foregroundStyle(.tertiary)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.35))
    }

    private func relativeShort(from: Date, to: Date) -> String {
        let interval = max(0, to.timeIntervalSince(from))
        switch interval {
        case ..<10: return "just now"
        case ..<60: return "\(Int(interval))s ago"
        case ..<3600: return "\(Int(interval / 60))m ago"
        case ..<86400: return "\(Int(interval / 3600))h ago"
        default: return "\(Int(interval / 86400))d ago"
        }
    }
}
