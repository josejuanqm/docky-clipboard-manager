import AppKit
import SwiftUI

/// Body for entries that are bare hex color strings. Background uses the
/// color at 50% alpha; the label sits centered at 100% alpha so it reads
/// as a more saturated version of the same hue.
struct ColorSwatchPreview: View {
    let color: NSColor
    let label: String

    var body: some View {
        ZStack {
            Color(nsColor: color.withAlphaComponent(0.5))
            Text(label)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(Color(nsColor: color))
                .minimumScaleFactor(0.5)
                .padding(8)
        }
    }
}
