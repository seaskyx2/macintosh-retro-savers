import Cocoa
import ScreenSaver

private struct WatchTheme {
    let canvasBg: NSColor
    let dialBg: NSColor
    let bezel: NSColor
    let majorTick: NSColor
    let minorTick: NSColor
    let handPrimary: NSColor
    let handSecond: NSColor
    let dateBg: NSColor
    let dateText: NSColor

    static func resolve(_ id: String) -> WatchTheme {
        switch id {
        case "braun_white":
            return WatchTheme(
                canvasBg: .hex(0x161719),
                dialBg: .hex(0xF6F4EE),
                bezel: .hex(0x2A2B2E),
                majorTick: .hex(0x1A1A1C),
                minorTick: .hex(0x8C8A84),
                handPrimary: .hex(0x141416),
                handSecond: .hex(0xF2B705),
                dateBg: .hex(0xE8E5DC),
                dateText: .hex(0x1A1A1C)
            )
        case "nomos_navy":
            return WatchTheme(
                canvasBg: .hex(0x070B14),
                dialBg: .hex(0x101C33),
                bezel: .hex(0x283A5E),
                majorTick: .hex(0xE6ECF5),
                minorTick: .hex(0x5B7199),
                handPrimary: .hex(0xF4F7FC),
                handSecond: .hex(0xFF5A36),
                dateBg: .hex(0x0A1224),
                dateText: .hex(0xE6ECF5)
            )
        case "bauhaus_cream":
            return WatchTheme(
                canvasBg: .hex(0x1C1915),
                dialBg: .hex(0xEFE8D8),
                bezel: .hex(0x403A31),
                majorTick: .hex(0x26221D),
                minorTick: .hex(0x9C9283),
                handPrimary: .hex(0x211E1A),
                handSecond: .hex(0xD9381E),
                dateBg: .hex(0xE2D8C3),
                dateText: .hex(0x26221D)
            )
        default: // titanium_black
            return WatchTheme(
                canvasBg: .hex(0x08090B),
                dialBg: .hex(0x14161A),
                bezel: .hex(0x2E323B),
                majorTick: .hex(0xF0F2F5),
                minorTick: .hex(0x5A606E),
                handPrimary: .hex(0xF5F6F8),
                handSecond: .hex(0xFFD000),
                dateBg: .hex(0x0C0D10),
                dateText: .hex(0xF0F2F5)
            )
        }
    }
}

@objc(BraunHorologyView)
public final class BraunHorologyView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.braunhorology"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "titanium_black"
    private var smoothSweep: Bool = true
    private var showDateWindow: Bool = true

    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        self.animationTimeInterval = 1.0 / 60.0
        loadPrefs()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.animationTimeInterval = 1.0 / 60.0
        loadPrefs()
    }

    private func loadPrefs() {
        let d = ScreenSaverDefaults(forModuleWithName: bundleID)
        themeID = d?.string(forKey: "theme") ?? "titanium_black"
        smoothSweep = d?.object(forKey: "smoothSweep") != nil ? (d?.bool(forKey: "smoothSweep") ?? true) : true
        showDateWindow = d?.object(forKey: "showDateWindow") != nil ? (d?.bool(forKey: "showDateWindow") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "BraunHorology Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("titanium_black", "Titanium Black (钛黑经典)"),
                    AtelierOptionItem("braun_white", "Braun Classic White (博朗瓷白)"),
                    AtelierOptionItem("nomos_navy", "Nomos Midnight (诺莫斯午夜蓝)"),
                    AtelierOptionItem("bauhaus_cream", "Bauhaus Warm Cream (包豪斯暖米)")
                ],
                defaultTheme: "titanium_black",
                toggleATitle: "Mechanical Smooth Sweep / 机械高频扫秒",
                toggleAKey: "smoothSweep",
                toggleADefault: true,
                toggleBTitle: "Show Date Aperture / 显示 3 点位日历窗",
                toggleBKey: "showDateWindow",
                toggleBDefault: true
            ) { [weak self] in
                self?.loadPrefs()
                self?.needsDisplay = true
            }
        }
        return optionsController?.window
    }

    public override func animateOneFrame() {
        needsDisplay = true
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let theme = WatchTheme.resolve(themeID)

        ctx.setFillColor(theme.canvasBg.cgColor)
        ctx.fill(bounds)

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) * 0.41

        // Outer case shadow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -radius * 0.05), blur: radius * 0.18, color: NSColor.black.withAlphaComponent(0.55).cgColor)
        ctx.setFillColor(theme.bezel.cgColor)
        ctx.fillEllipse(in: CGRect(x: center.x - radius * 1.045, y: center.y - radius * 1.045, width: radius * 2.09, height: radius * 2.09))
        ctx.restoreGState()

        // Dial surface
        let dialRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        ctx.setFillColor(theme.dialBg.cgColor)
        ctx.fillEllipse(in: dialRect)

        // Subtle inner dial depth ring
        ctx.setStrokeColor(theme.minorTick.withAlphaComponent(0.18).cgColor)
        ctx.setLineWidth(max(1.5, radius * 0.008))
        ctx.strokeEllipse(in: dialRect.insetBy(dx: radius * 0.03, dy: radius * 0.03))

        // 60 precision tick marks
        for i in 0..<60 {
            let angle = CGFloat.pi / 2.0 - CGFloat(i) * (CGFloat.pi * 2.0 / 60.0)
            let isMajor = (i % 5 == 0)
            let outerR = radius * 0.91
            let innerR = radius * (isMajor ? 0.78 : 0.855)
            ctx.setStrokeColor((isMajor ? theme.majorTick : theme.minorTick).cgColor)
            ctx.setLineWidth(max(1.2, radius * (isMajor ? 0.020 : 0.007)))
            ctx.setLineCap(.butt)
            ctx.move(to: CGPoint(x: center.x + cos(angle) * innerR, y: center.y + sin(angle) * innerR))
            ctx.addLine(to: CGPoint(x: center.x + cos(angle) * outerR, y: center.y + sin(angle) * outerR))
            ctx.strokePath()
        }

        // Minimalist Bauhaus hour numerals (12, 3, 6, 9)
        let numFont = NSFont.systemFont(ofSize: radius * 0.125, weight: .medium)
        let numR = radius * 0.64
        let cardinals: [(String, CGFloat)] = [("12", CGFloat.pi / 2.0), ("6", -CGFloat.pi / 2.0), ("9", CGFloat.pi)]
        for (label, ang) in cardinals {
            let pt = CGPoint(x: center.x + cos(ang) * numR, y: center.y + sin(ang) * numR)
            AtelierDraw.drawCenteredString(label, in: CGRect(x: pt.x - 40, y: pt.y - 24, width: 80, height: 48), font: numFont, color: theme.majorTick)
        }
        if !showDateWindow {
            let pt = CGPoint(x: center.x + numR, y: center.y)
            AtelierDraw.drawCenteredString("3", in: CGRect(x: pt.x - 40, y: pt.y - 24, width: 80, height: 48), font: numFont, color: theme.majorTick)
        }

        // Subtle Atelier hallmark at 12 o'clock
        let brandFont = NSFont.systemFont(ofSize: max(9, radius * 0.048), weight: .semibold)
        AtelierDraw.drawCenteredString(
            "ATELIER",
            in: CGRect(x: center.x - radius * 0.4, y: center.y + radius * 0.30, width: radius * 0.8, height: radius * 0.14),
            font: brandFont,
            color: theme.minorTick,
            kern: 3.0
        )

        // Precision 3 o'clock Date Aperture
        let now = Date()
        let cal = Calendar.current
        if showDateWindow {
            let day = cal.component(.day, from: now)
            let dw = radius * 0.21
            let dh = radius * 0.165
            let dRect = CGRect(x: center.x + radius * 0.46, y: center.y - dh / 2.0, width: dw, height: dh)
            AtelierDraw.fillRoundedRect(in: ctx, rect: dRect, radius: radius * 0.025, color: theme.dateBg)
            AtelierDraw.strokeRoundedRect(in: ctx, rect: dRect, radius: radius * 0.025, color: theme.minorTick.withAlphaComponent(0.45), lineWidth: 1.2)
            let dFont = NSFont.monospacedDigitSystemFont(ofSize: radius * 0.095, weight: .semibold)
            AtelierDraw.drawCenteredString("\(day)", in: dRect, font: dFont, color: theme.dateText)
        }

        // Compute hand angles
        let comps = cal.dateComponents([.hour, .minute, .second, .nanosecond], from: now)
        let sec = Double(comps.second ?? 0) + (smoothSweep ? Double(comps.nanosecond ?? 0) / 1_000_000_000.0 : 0.0)
        let minVal = Double(comps.minute ?? 0) + sec / 60.0
        let hourVal = Double((comps.hour ?? 0) % 12) + minVal / 60.0

        func drawHand(angle: CGFloat, length: CGFloat, tail: CGFloat, width: CGFloat, color: NSColor) {
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 2, height: -3), blur: 6, color: NSColor.black.withAlphaComponent(0.32).cgColor)
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(width)
            ctx.setLineCap(.round)
            let sx = center.x - cos(angle) * tail
            let sy = center.y - sin(angle) * tail
            let ex = center.x + cos(angle) * length
            let ey = center.y + sin(angle) * length
            ctx.move(to: CGPoint(x: sx, y: sy))
            ctx.addLine(to: CGPoint(x: ex, y: ey))
            ctx.strokePath()
            ctx.restoreGState()
        }

        let hourAngle = CGFloat.pi / 2.0 - CGFloat(hourVal / 12.0) * CGFloat.pi * 2.0
        let minAngle = CGFloat.pi / 2.0 - CGFloat(minVal / 60.0) * CGFloat.pi * 2.0
        let secAngle = CGFloat.pi / 2.0 - CGFloat(sec / 60.0) * CGFloat.pi * 2.0

        drawHand(angle: hourAngle, length: radius * 0.52, tail: radius * 0.10, width: radius * 0.040, color: theme.handPrimary)
        drawHand(angle: minAngle, length: radius * 0.77, tail: radius * 0.12, width: radius * 0.026, color: theme.handPrimary)
        drawHand(angle: secAngle, length: radius * 0.84, tail: radius * 0.21, width: radius * 0.013, color: theme.handSecond)

        // Precision center pinion cap
        let capR = radius * 0.042
        ctx.setFillColor(theme.handSecond.cgColor)
        ctx.fillEllipse(in: CGRect(x: center.x - capR, y: center.y - capR, width: capR * 2, height: capR * 2))
        let innerCapR = radius * 0.018
        ctx.setFillColor(theme.dialBg.cgColor)
        ctx.fillEllipse(in: CGRect(x: center.x - innerCapR, y: center.y - innerCapR, width: innerCapR * 2, height: innerCapR * 2))
    }
}
