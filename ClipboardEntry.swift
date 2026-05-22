import AppKit
import Foundation

struct ClipboardEntry: Identifiable {
    let id = UUID()
    let kind: Kind
    let timestamp: Date
    let source: SourceApp?

    enum Kind {
        case text(String)
        case image(NSImage)
        case files([URL])
    }

    /// Captured at the moment the clipboard changed, best-effort
    /// attribution of which app the user copied from.
    struct SourceApp {
        let bundleIdentifier: String?
        let name: String
        let icon: NSImage?
    }

    var summary: String {
        switch kind {
        case .text(let s):
            return s.replacingOccurrences(of: "\n", with: " ")
                .trimmingCharacters(in: .whitespaces)
        case .image(let img):
            let size = img.size
            return "Image \(Int(size.width))×\(Int(size.height))"
        case .files(let urls):
            return urls.count == 1
                ? urls[0].lastPathComponent
                : "\(urls.count) files"
        }
    }

    var systemIcon: String {
        switch kind {
        case .text: return "text.alignleft"
        case .image: return "photo"
        case .files: return "doc"
        }
    }

    /// If the entry is plain text containing exactly a hex color literal
    /// (`#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`), parse it. Used by the
    /// card body to render a tinted swatch instead of the QuickLook view.
    var hexColor: NSColor? {
        guard case .text(let raw) = kind else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("#") else { return nil }
        let hex = String(trimmed.dropFirst())
        guard [3, 4, 6, 8].contains(hex.count),
              hex.allSatisfy(\.isHexDigit) else { return nil }
        return Self.parseHexColor(hex)
    }

    var hexColorLabel: String? {
        guard case .text(let raw) = kind, hexColor != nil else { return nil }
        return raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }

    /// Returns a URL if the entry is plain text containing exactly one
    /// http/https URL (no surrounding text). Used by the card body to
    /// render an LPLinkView rich preview.
    var url: URL? {
        guard case .text(let raw) = kind else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.contains(where: \.isWhitespace),
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              url.host?.isEmpty == false else { return nil }
        return url
    }

    /// String for the card footer's left side: character count, image
    /// dimensions, single file size, or file count.
    var footerDetail: String {
        switch kind {
        case .text(let s):
            let n = s.count
            return "\(n.formatted()) char\(n == 1 ? "" : "s")"
        case .image(let img):
            return "\(Int(img.size.width))×\(Int(img.size.height))"
        case .files(let urls):
            if urls.count == 1 {
                if let size = try? urls[0].resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    return ByteCountFormatter.string(
                        fromByteCount: Int64(size),
                        countStyle: .file
                    )
                }
                return "1 file"
            }
            return "\(urls.count) files"
        }
    }

    private static func parseHexColor(_ hex: String) -> NSColor? {
        let chars = Array(hex)
        let r, g, b, a: UInt8
        switch chars.count {
        case 3:
            r = byte(chars[0], chars[0])
            g = byte(chars[1], chars[1])
            b = byte(chars[2], chars[2])
            a = 255
        case 4:
            r = byte(chars[0], chars[0])
            g = byte(chars[1], chars[1])
            b = byte(chars[2], chars[2])
            a = byte(chars[3], chars[3])
        case 6:
            r = byte(chars[0], chars[1])
            g = byte(chars[2], chars[3])
            b = byte(chars[4], chars[5])
            a = 255
        case 8:
            r = byte(chars[0], chars[1])
            g = byte(chars[2], chars[3])
            b = byte(chars[4], chars[5])
            a = byte(chars[6], chars[7])
        default:
            return nil
        }
        return NSColor(
            srgbRed: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }

    private static func byte(_ hi: Character, _ lo: Character) -> UInt8 {
        UInt8(String([hi, lo]), radix: 16) ?? 0
    }
}
