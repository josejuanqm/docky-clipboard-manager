import AppKit
import SwiftUI

@objc(ClipboardWidget)
public final class ClipboardWidget: NSObject, DockyWidgetPlugin {
    public override init() { super.init() }

    public var identifier: String { "gt.quintero.Docky.clipboard" }
    public var displayName: String { "Clipboard" }
    public var systemImageName: String { "doc.on.clipboard" }
    public var author: String { "Jose Quintero" }
    public var version: String { "1.0.0" }
    public var defaultSpanValue: Int { 2 }
    public var supportedSpanValues: [Int] { [1, 2, 3] }
    public var expansionWidthTiles: Int { 8 }
    public var expansionHeightTiles: Int { 3 }
    public var isExpandable: Bool { true }
    public var includesInPalette: Bool { true }
    public var includesInSmartStack: Bool { true }

    public func makeView(cornerRadius: CGFloat,
                         renderedSpanValue: Int,
                         isWithinStack: Bool,
                         isExpanded: Bool,
                         isExpandedPreviewOpen: Bool) -> NSView {
        NSHostingView(rootView: ClipboardTile(
            cornerRadius: cornerRadius,
            isExpanded: isExpanded
        ))
    }
}
