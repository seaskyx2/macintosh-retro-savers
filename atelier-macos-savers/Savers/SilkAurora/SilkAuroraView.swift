import Cocoa
import ScreenSaver

@objc(SilkAuroraView)
public final class SilkAuroraView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.silkaurora"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "aurora"
    private var showClockWatermark: Bool = true
    private var elapsed: Double = 0

    private let clockFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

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
        themeID = d?.string(forKey: "theme") ?? "aurora"
        showClockWatermark = d?.object(forKey: "showClockWatermark") != nil ? (d?.bool(forKey: "showClockWatermark") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "SilkAurora Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("aurora", "Nordic Aurora (北欧极光)"),
                    AtelierOptionItem("kyoto", "Kyoto Sunset (京都暮霞)"),
                    AtelierOptionItem("cobalt", "Liquid Cobalt (液态钴蓝)"),
                    AtelierOptionItem("monochrome", "Monochrome Silk (水墨银丝)")
                ],
                defaultTheme: "aurora",
                toggleATitle: "Show Minimal Glass Clock / 显示极简玻璃态时钟水印",
                toggleAKey: "showClockWatermark",
                toggleADefault: true
            ) { [weak self] in
                self?.loadPrefs()
                self?.needsDisplay = true
            }
        }
        return optionsController?.window
    }

    public override func animateOneFrame() {
        elapsed += animationTimeInterval
        needsDisplay = true
    }

    private func paletteColors() -> (bg: NSColor, ribbons: [NSColor]) {
        switch themeID {
        case "kyoto":
            return (.hex(0x0B060A), [.hex(0xFF5E62), .hex(0xFF9966), .hex(0xC04888), .hex(0xF6D365)])
        case "cobalt":
            return (.hex(0x040914), [.hex(0x1E6BFF), .hex(0x00D4FF), .hex(0x5A3FFF), .hex(0x70E1F5)])
        case "monochrome":
            return (.hex(0x070709), [.hex(0xE2E8F0), .hex(0x94A3B8), .hex(0xCBD5E1), .hex(0x64748B)])
        default: // aurora
            return (.hex(0x03080F), [.hex(0x00F5A0), .hex(0x00D9F5), .hex(0x7B61FF), .hex(0x2AF598)])
        }
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let (bg, colors) = paletteColors()

        ctx.setFillColor(bg.cgColor)
        ctx.fill(bounds)

        ctx.saveGState()
        ctx.setBlendMode(.plusLighter)

        let ribbonCount = 16
        let steps = 56
        let w = bounds.width
        let h = bounds.height

        for i in 0..<ribbonCount {
            let fi = Double(i)
            let color = colors[i % colors.count]
            let phase = fi * 0.42 + elapsed * (0.28 + (fi.truncatingRemainder(dividingBy: 3.0)) * 0.06)
            let amp1 = Double(h) * (0.14 + 0.05 * sin(fi * 0.7 + elapsed * 0.15))
            let amp2 = Double(h) * (0.08 + 0.04 * cos(fi * 0.5 - elapsed * 0.12))
            let baseY = Double(h) * (0.36 + 0.28 * (fi / Double(ribbonCount)))

            let path = CGMutablePath()
            for s in 0...steps {
                let u = Double(s) / Double(steps)
                let x = u * Double(w)
                let y = baseY
                    + sin(u * .pi * 2.2 + phase) * amp1
                    + cos(u * .pi * 3.7 - phase * 0.72 + fi * 0.3) * amp2
                if s == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }

            // Soft wide glow stroke
            ctx.addPath(path)
            ctx.setStrokeColor(color.withAlphaComponent(0.08).cgColor)
            ctx.setLineWidth(max(12, h * 0.035))
            ctx.setLineCap(.round)
            ctx.strokePath()

            // Crisp luminous silk core
            ctx.addPath(path)
            ctx.setStrokeColor(color.withAlphaComponent(0.32).cgColor)
            ctx.setLineWidth(max(1.8, h * 0.004))
            ctx.strokePath()
        }
        ctx.restoreGState()

        if showClockWatermark {
            let text = clockFormatter.string(from: Date())
            let fSize = min(bounds.width * 0.11, bounds.height * 0.18)
            let font = NSFont.monospacedDigitSystemFont(ofSize: fSize, weight: .ultraLight)
            AtelierDraw.drawCenteredString(
                text,
                in: CGRect(x: 0, y: bounds.height * 0.06, width: bounds.width, height: fSize * 1.4),
                font: font,
                color: NSColor.white.withAlphaComponent(0.72),
                kern: 4.0
            )
        }
    }
}
