//
//  DockyWidgetPlugin.swift
//  ClaudeUsageDockyWidget
//
//  Created by Jose Quintero on 21/05/26.
//

import AppKit

@objc(DockyWidgetPlugin) public protocol DockyWidgetPlugin: AnyObject {
    @objc init()

    var identifier: String { get }
    var displayName: String { get }
    var systemImageName: String { get }

    var defaultSpanValue: Int { get }
    var supportedSpanValues: [Int] { get }
    var expansionWidthTiles: Int { get }
    var expansionHeightTiles: Int { get }
    var isExpandable: Bool { get }
    var includesInPalette: Bool { get }
    var includesInSmartStack: Bool { get }

    func makeView(
        cornerRadius: CGFloat,
        renderedSpanValue: Int,
        isWithinStack: Bool,
        isExpanded: Bool,
        isExpandedPreviewOpen: Bool
    ) -> NSView
}
