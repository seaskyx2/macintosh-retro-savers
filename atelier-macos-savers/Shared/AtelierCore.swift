import Cocoa
import ScreenSaver

// MARK: - Math & Easing Utilities

public enum AtelierMath {
    public static func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        return max(lo, min(hi, v))
    }

    public static func easeOutCubic(_ t: Double) -> Double {
        let c = max(0.0, min(1.0, t))
        return 1.0 - pow(1.0 - c, 3.0)
    }

    public static func easeInOutQuart(_ t: Double) -> Double {
        let c = max(0.0, min(1.0, t))
        return c < 0.5 ? 8.0 * c * c * c * c : 1.0 - pow(-2.0 * c + 2.0, 4.0) / 2.0
    }

    public static func easeInQuad(_ t: Double) -> Double {
        let c = max(0.0, min(1.0, t))
        return c * c
    }

    public static func easeOutBounceSubtle(_ t: Double) -> Double {
        let c = max(0.0, min(1.0, t))
        let overshoot = 1.0 - pow(1.0 - c, 3.0)
        return min(1.0, overshoot)
    }
}

// MARK: - Color Helpers

public extension NSColor {
    static func hex(_ rgb: UInt32, alpha: CGFloat = 1.0) -> NSColor {
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        return NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
    }
}

// MARK: - Drawing Primitives

public enum AtelierDraw {
    public static func fillRoundedRect(
        in ctx: CGContext,
        rect: CGRect,
        radius: CGFloat,
        color: NSColor
    ) {
        guard rect.width > 0, rect.height > 0 else { return }
        let r = max(0, min(radius, min(rect.width, rect.height) * 0.5))
        let path = CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
        ctx.addPath(path)
        ctx.setFillColor(color.cgColor)
        ctx.fillPath()
    }

    public static func strokeRoundedRect(
        in ctx: CGContext,
        rect: CGRect,
        radius: CGFloat,
        color: NSColor,
        lineWidth: CGFloat
    ) {
        guard rect.width > 0, rect.height > 0 else { return }
        let r = max(0, min(radius, min(rect.width, rect.height) * 0.5))
        let path = CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
        ctx.addPath(path)
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(lineWidth)
        ctx.strokePath()
    }

    public static func drawRadialGlow(
        in ctx: CGContext,
        center: CGPoint,
        radius: CGFloat,
        innerColor: NSColor,
        outerColor: NSColor
    ) {
        let colors = [innerColor.cgColor, outerColor.cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let grad = CGGradient(colorsSpace: space, colors: colors, locations: locations) else { return }
        ctx.drawRadialGradient(
            grad,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: max(1, radius),
            options: [.drawsAfterEndLocation]
        )
    }

    public static func drawLinearGradient(
        in ctx: CGContext,
        rect: CGRect,
        topColor: NSColor,
        bottomColor: NSColor
    ) {
        let colors = [bottomColor.cgColor, topColor.cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let grad = CGGradient(colorsSpace: space, colors: colors, locations: locations) else { return }
        ctx.saveGState()
        ctx.clip(to: rect)
        ctx.drawLinearGradient(
            grad,
            start: CGPoint(x: rect.midX, y: rect.minY),
            end: CGPoint(x: rect.midX, y: rect.maxY),
            options: []
        )
        ctx.restoreGState()
    }

    public static func drawCenteredString(
        _ text: String,
        in rect: CGRect,
        font: NSFont,
        color: NSColor,
        kern: CGFloat = 0
    ) {
        var attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        if kern != 0 {
            attrs[.kern] = kern
        }
        let attrStr = NSAttributedString(string: text, attributes: attrs)
        let size = attrStr.size()
        let x = rect.midX - size.width / 2.0
        let y = rect.midY - size.height / 2.0
        attrStr.draw(at: NSPoint(x: x, y: y))
    }

    public static func drawScanlines(in ctx: CGContext, rect: CGRect, alpha: CGFloat = 0.20) {
        ctx.setFillColor(NSColor(srgbRed: 0, green: 0, blue: 0, alpha: alpha).cgColor)
        var y = rect.minY
        while y < rect.maxY {
            ctx.fill(CGRect(x: rect.minX, y: y, width: rect.width, height: 2))
            y += 4
        }
    }
}

// MARK: - Unified Native Options Sheet Controller

public struct AtelierOptionItem {
    public let id: String
    public let title: String
    public init(_ id: String, _ title: String) {
        self.id = id
        self.title = title
    }
}

public final class AtelierOptionsController: NSObject {
    public let window: NSWindow
    private let defaults: ScreenSaverDefaults?
    private let themePopup: NSPopUpButton
    private let toggleA: NSButton?
    private let toggleAKey: String?
    private let toggleB: NSButton?
    private let toggleBKey: String?
    private let onApply: () -> Void

    public init(
        title: String,
        bundleID: String,
        themes: [AtelierOptionItem],
        defaultTheme: String,
        toggleATitle: String? = nil,
        toggleAKey: String? = nil,
        toggleADefault: Bool = true,
        toggleBTitle: String? = nil,
        toggleBKey: String? = nil,
        toggleBDefault: Bool = true,
        onApply: @escaping () -> Void
    ) {
        self.defaults = ScreenSaverDefaults(forModuleWithName: bundleID)
        self.toggleAKey = toggleAKey
        self.toggleBKey = toggleBKey
        self.onApply = onApply

        var height: CGFloat = 142
        if toggleATitle != nil { height += 30 }
        if toggleBTitle != nil { height += 30 }

        self.window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: height),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        self.window.title = title

        let content = NSView(frame: NSRect(x: 0, y: 0, width: 380, height: height))
        self.window.contentView = content

        var cursorY = height - 42
        let label = NSTextField(labelWithString: "Visual Theme / 美学主题:")
        label.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        label.frame = NSRect(x: 22, y: cursorY, width: 336, height: 20)
        content.addSubview(label)

        cursorY -= 32
        let popup = NSPopUpButton(frame: NSRect(x: 22, y: cursorY, width: 336, height: 26), pullsDown: false)
        for item in themes {
            popup.addItem(withTitle: item.title)
            popup.lastItem?.representedObject = item.id
        }
        let saved = defaults?.string(forKey: "theme") ?? defaultTheme
        for idx in 0..<popup.numberOfItems {
            if let rep = popup.item(at: idx)?.representedObject as? String, rep == saved {
                popup.selectItem(at: idx)
                break
            }
        }
        content.addSubview(popup)
        self.themePopup = popup

        if let titleA = toggleATitle, let keyA = toggleAKey {
            cursorY -= 32
            let cb = NSButton(checkboxWithTitle: titleA, target: nil, action: nil)
            cb.frame = NSRect(x: 22, y: cursorY, width: 336, height: 22)
            let val = defaults?.object(forKey: keyA) != nil ? (defaults?.bool(forKey: keyA) ?? toggleADefault) : toggleADefault
            cb.state = val ? .on : .off
            content.addSubview(cb)
            self.toggleA = cb
        } else {
            self.toggleA = nil
        }

        if let titleB = toggleBTitle, let keyB = toggleBKey {
            cursorY -= 30
            let cb = NSButton(checkboxWithTitle: titleB, target: nil, action: nil)
            cb.frame = NSRect(x: 22, y: cursorY, width: 336, height: 22)
            let val = defaults?.object(forKey: keyB) != nil ? (defaults?.bool(forKey: keyB) ?? toggleBDefault) : toggleBDefault
            cb.state = val ? .on : .off
            content.addSubview(cb)
            self.toggleB = cb
        } else {
            self.toggleB = nil
        }

        super.init()

        let okBtn = NSButton(title: "Done", target: self, action: #selector(handleDone))
        okBtn.bezelStyle = .rounded
        okBtn.keyEquivalent = "\r"
        okBtn.frame = NSRect(x: 274, y: 16, width: 84, height: 30)
        content.addSubview(okBtn)
    }

    @objc private func handleDone() {
        if let selected = themePopup.selectedItem?.representedObject as? String {
            defaults?.set(selected, forKey: "theme")
        }
        if let keyA = toggleAKey, let cbA = toggleA {
            defaults?.set(cbA.state == .on, forKey: keyA)
        }
        if let keyB = toggleBKey, let cbB = toggleB {
            defaults?.set(cbB.state == .on, forKey: keyB)
        }
        defaults?.synchronize()
        onApply()
        if let parent = window.sheetParent {
            parent.endSheet(window)
        } else {
            NSApp.endSheet(window)
            window.orderOut(nil)
        }
    }
}
