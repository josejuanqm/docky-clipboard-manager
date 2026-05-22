import AppKit
import SwiftUI

struct ClipboardTile: View {
    let cornerRadius: CGFloat
    let isExpanded: Bool

    @ObservedObject private var history = ClipboardHistory.shared

    var body: some View {
        Group {
            if isExpanded {
                expandedView
            } else {
                compactView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var compactView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "doc.on.clipboard")
                    .font(.caption.bold())
                Text("\(history.entries.count) item\(history.entries.count == 1 ? "" : "s")")
                    .font(.caption.bold())
            }
            if let newest = history.entries.first {
                Text(newest.summary)
                    .lineLimit(3)
                    .truncationMode(.tail)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            } else {
                Text("Copy something to start")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor), in: RoundedRectangle(cornerRadius: cornerRadius))
        .contentShape(Rectangle())
        .onTapGesture {
            if let newest = history.entries.first {
                history.recopy(newest)
            }
        }
    }

    private var expandedView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Clipboard")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.primary.opacity(0.5))
                Spacer()
                if !history.entries.isEmpty {
                    Button {
                        history.clear()
                    } label: {
                        Text("Clear")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(.quaternary.opacity(0.5), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)

            if history.entries.isEmpty {
                Spacer()
                Text("Copy something to start")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                GeometryReader { geo in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(history.entries) { entry in
                                EntryCard(entry: entry, history: history)
                                    .frame(width: geo.size.height, height: geo.size.height)
                            }
                        }
                        .padding(.horizontal, 2)
                    }
                }
            }
        }
        .padding(10)
    }
}
