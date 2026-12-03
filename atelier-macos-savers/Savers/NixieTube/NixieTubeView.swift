import Cocoa
import ScreenSaver

private struct NixieTheme {
    let bgTop: NSColor
    let bgBot: NSColor
    let glassTint: NSColor
    let baseMetal: NSColor
    let baseTrim: NSColor
    let glowCore: NSColor
    let glowOuter: NSColor
    let ghostWire: NSColor
    let isDivergence: Bool

    static func resolve(_ id: String) -> NixieTheme {
        switch id {
        case "divergence":
            return NixieTheme(
                bgTop: .hex(0x090708), bgBot: .hex(0x17100D),
                glassTint: .hex(0x2B1910, alpha: 0.35),
                baseMetal: .hex(0x1E1B1A), baseTrim: .hex(0x4F392A),
                glowCore: .hex(0xFFD699), glowOuter: .hex(0xFF5500),
                ghostWire: .hex(0x3D2316), isDivergence: true
            )
        case "blue_vfd":
            return NixieTheme(
                bgTop: .hex(0x05090E), bgBot: .hex(0x0D1824),
                glassTint: .hex(0x0E2936, alpha: 0.36),
                baseMetal: .hex(0x182028), baseTrim: .hex(0x334859),
                glowCore: .hex(0xC4FFF7), glowOuter: .hex(0x00E5CC),
                ghostWire: .hex(0x1A333D), isDivergence: false
            )
        case "warm_tungsten":
            return NixieTheme(
                bgTop: .hex(0x0C0907), bgBot: .hex(0x1E1611),
                glassTint: .hex(0x2E2218, alpha: 0.35),
                baseMetal: .hex(0x261E18), baseTrim: .hex(0x6E533B),
                glowCore: .hex(0xFFE7B8), glowOuter: .hex(0xFF9124),
                ghostWire: .hex(0x3A2D22), isDivergence: false
            )
        default: // in18_amber
            return NixieTheme(
                bgTop: .hex(0x070606), bgBot: .hex(0x16100C),
                glassTint: .hex(0x26170E, alpha: 0.34),
                baseMetal: .hex(0x1D1B1A), baseTrim: .hex(0x524033),
                glowCore: .hex(0xFFDFAD), glowOuter: .hex(0xFF6A14),
                ghostWire: .hex(0x382419), isDivergence: false
            )
        }
    }
}

@objc(NixieTubeView)
public final class NixieTubeView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.nixietube"
    private var optionsController: AtelierOptionsController?

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "yyyy · MM · dd  EEEE"
        return df
    }()

    private var themeID: String = "in18_amber"
    private var showSeconds: Bool = true
    private var antiPoisoning: Bool = true

    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        self.animationTimeInterval = 1.0 / 30.0
        loadPrefs()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.animationTimeInterval = 1.0 / 30.0
        loadPrefs()
    }

    private func loadPrefs() {
        let d = ScreenSaverDefaults(forModuleWithName: bundleID)
        themeID = d?.string(forKey: "theme") ?? "in18_amber"
        showSeconds = d?.object(forKey: "showSeconds") != nil ? (d?.bool(forKey: "showSeconds") ?? true) : true
        antiPoisoning = d?.object(forKey: "antiPoisoning") != nil ? (d?.bool(forKey: "antiPoisoning") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "NixieTube Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("in18_amber", "IN-18 Classic Amber (苏联经典琥珀管)"),
                    AtelierOptionItem("divergence", "Steins Divergence (世界线变动率彩蛋)"),
                    AtelierOptionItem("blue_vfd", "Futaba Ice VFD (复古冰蓝荧光管)"),
                    AtelierOptionItem("warm_tungsten", "Warm Tungsten (黑胶暖钨丝)")
                ],
                defaultTheme: "in18_amber",
                toggleATitle: "Show Seconds Tubes / 显示秒数辉光管",
                toggleAKey: "showSeconds",
                toggleADefault: true,
                toggleBTitle: "Anti-Cathode Poisoning Cycle / 每 10 分钟防阴极中毒轮播",
                toggleBKey: "antiPoisoning",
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

    private func drawTube(in ctx: CGContext, rect: CGRect, glyph: String, theme: NixieTheme, pulse: CGFloat) {
        let radius = rect.width * 0.42
        let baseH = rect.height * 0.14
        let glassRect = CGRect(x: rect.minX, y: rect.minY + baseH * 0.75, width: rect.width, height: rect.height - baseH * 0.75)

        // Ambient warm halo around active tube
        AtelierDraw.drawRadialGlow(
            in: ctx,
            center: CGPoint(x: glassRect.midX, y: glassRect.midY),
            radius: rect.width * 1.15,
            innerColor: theme.glowOuter.withAlphaComponent(0.24 * pulse),
            outerColor: theme.glowOuter.withAlphaComponent(0.0)
        )

        // Glass dome
        AtelierDraw.fillRoundedRect(in: ctx, rect: glassRect, radius: radius, color: theme.glassTint)

        // Subtle hexagonal/wire mesh inside tube
        let insetRect = glassRect.insetBy(dx: 3, dy: 3)
        guard insetRect.width > 0, insetRect.height > 0 else { return }
        ctx.saveGState()
        let clipRadius = max(0, min(radius - 2, min(insetRect.width, insetRect.height) * 0.5))
        let glassPath = CGPath(roundedRect: insetRect, cornerWidth: clipRadius, cornerHeight: clipRadius, transform: nil)
        ctx.addPath(glassPath)
        ctx.clip()

        ctx.setStrokeColor(NSColor.black.withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(1.0)
        let step = max(6.0, rect.width * 0.09)
        var x = glassRect.minX - glassRect.height
        while x < glassRect.maxX + glassRect.height {
            ctx.move(to: CGPoint(x: x, y: glassRect.minY))
            ctx.addLine(to: CGPoint(x: x + glassRect.height * 0.5, y: glassRect.maxY))
            ctx.move(to: CGPoint(x: x + glassRect.height * 0.5, y: glassRect.minY))
            ctx.addLine(to: CGPoint(x: x, y: glassRect.maxY))
            x += step
        }
        ctx.strokePath()

        // Ghost unlit stacked cathode digits
        let digitFont = NSFont.monospacedDigitSystemFont(ofSize: rect.height * 0.52, weight: .ultraLight)
        for ghost in ["8", "3", "0"] where ghost != glyph {
            AtelierDraw.drawCenteredString(
                ghost,
                in: glassRect.offsetBy(dx: 0, dy: -2),
                font: digitFont,
                color: theme.ghostWire.withAlphaComponent(0.26)
            )
        }

        // Lit cathode filament with lightweight multi-layer neon bloom (avoids expensive CPU shadow blurs)
        let litRect = glassRect.offsetBy(dx: 0, dy: -2)
        AtelierDraw.drawRadialGlow(
            in: ctx,
            center: CGPoint(x: litRect.midX, y: litRect.midY),
            radius: rect.width * 0.55,
            innerColor: theme.glowOuter.withAlphaComponent(0.32 * pulse),
            outerColor: theme.glowOuter.withAlphaComponent(0.0)
        )
        let haloFont = NSFont.monospacedDigitSystemFont(ofSize: rect.height * 0.52, weight: .regular)
        AtelierDraw.drawCenteredString(glyph, in: litRect, font: haloFont, color: theme.glowOuter.withAlphaComponent(0.55 * pulse))
        AtelierDraw.drawCenteredString(glyph, in: litRect, font: digitFont, color: theme.glowCore)

        // Specular glass highlights
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.14).cgColor)
        ctx.fill(CGRect(x: glassRect.minX + rect.width * 0.12, y: glassRect.minY + baseH * 0.4, width: rect.width * 0.09, height: glassRect.height * 0.65))
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.06).cgColor)
        ctx.fill(CGRect(x: glassRect.maxX - rect.width * 0.16, y: glassRect.minY + baseH * 0.5, width: rect.width * 0.04, height: glassRect.height * 0.55))

        ctx.restoreGState()

        // Glass outline
        AtelierDraw.strokeRoundedRect(in: ctx, rect: glassRect, radius: radius, color: NSColor.white.withAlphaComponent(0.18), lineWidth: 1.4)

        // Ceramic & anodized socket base
        let baseRect = CGRect(x: rect.minX - rect.width * 0.04, y: rect.minY, width: rect.width * 1.08, height: baseH)
        let baseRadius = min(5.0, baseH * 0.35)
        AtelierDraw.fillRoundedRect(in: ctx, rect: baseRect, radius: baseRadius, color: theme.baseMetal)
        AtelierDraw.strokeRoundedRect(in: ctx, rect: baseRect, radius: baseRadius, color: theme.baseTrim, lineWidth: 1.5)
    }

    public override func draw(_ rect: NSRect) {
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let theme = NixieTheme.resolve(themeID)
        AtelierDraw.drawLinearGradient(in: ctx, rect: bounds, topColor: theme.bgTop, bottomColor: theme.bgBot)

        let now = Date()
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second, .nanosecond], from: now)
        let h = comps.hour ?? 0
        let m = comps.minute ?? 0
        let s = comps.second ?? 0
        let nano = Double(comps.nanosecond ?? 0) / 1_000_000_000.0
        let pulse = CGFloat(0.94 + 0.06 * sin((Double(s) + nano) * 3.14))

        // Anti-cathode poisoning sweep for 2 seconds every 10 minutes
        let poisoningActive = antiPoisoning && (m % 10 == 0) && s < 2
        let showingDivergence = theme.isDivergence && (s % 12 < 3)
        let slotStrings: [String]
        if showingDivergence {
            slotStrings = showSeconds ? ["1", "0", "4", "8", "5", "9"] : ["1", "0", "4", "8"]
        } else if poisoningActive {
            let sweep = String(Int((Double(s) + nano) * 7.0) % 10)
            slotStrings = showSeconds ? [sweep, sweep, sweep, sweep, sweep, sweep] : [sweep, sweep, sweep, sweep]
        } else {
            let tStr = showSeconds ? String(format: "%02d%02d%02d", h, m, s) : String(format: "%02d%02d", h, m)
            slotStrings = tStr.map { String($0) }
        }

        let tubeCount = slotStrings.count
        let separatorCount = (tubeCount / 2) - 1
        let maxW = bounds.width * 0.86
        let tubeW = min(bounds.height * 0.25, maxW / (CGFloat(tubeCount) * 1.18 + CGFloat(separatorCount) * 0.45))
        let tubeH = tubeW * 1.85
        let gap = tubeW * 0.18
        let sepW = tubeW * 0.42
        let totalW = CGFloat(tubeCount) * tubeW + CGFloat(tubeCount - separatorCount - 1) * gap + CGFloat(separatorCount) * sepW

        // Wooden/anodized chassis bar beneath all tubes
        let chassisRect = CGRect(x: bounds.midX - totalW * 0.56, y: bounds.midY - tubeH * 0.52 - tubeW * 0.20, width: totalW * 1.12, height: tubeW * 0.26)
        let chassisRadius = min(8.0, chassisRect.height * 0.35)
        AtelierDraw.fillRoundedRect(in: ctx, rect: chassisRect, radius: chassisRadius, color: theme.baseMetal)
        AtelierDraw.strokeRoundedRect(in: ctx, rect: chassisRect, radius: chassisRadius, color: theme.baseTrim.withAlphaComponent(0.75), lineWidth: 1.5)

        var cursorX = bounds.midX - totalW / 2.0
        let baseY = bounds.midY - tubeH * 0.50

        for idx in 0..<tubeCount {
            let tRect = CGRect(x: cursorX, y: baseY, width: tubeW, height: tubeH)
            drawTube(in: ctx, rect: tRect, glyph: slotStrings[idx], theme: theme, pulse: pulse)
            cursorX += tubeW

            if idx % 2 == 1 && idx < tubeCount - 1 {
                let colonX = cursorX + sepW / 2.0
                let dotR = max(2.2, tubeW * 0.055)
                let neonOn = showingDivergence ? (idx == 1) : ((s % 2 == 0) || nano < 0.65)
                let dotAlpha: CGFloat = neonOn ? 0.92 : 0.25
                let dotYs = (showingDivergence && idx == 1) ? [baseY + tubeH * 0.24] : [baseY + tubeH * 0.36, baseY + tubeH * 0.60]
                for dy in dotYs {
                    AtelierDraw.drawRadialGlow(
                        in: ctx,
                        center: CGPoint(x: colonX, y: dy),
                        radius: dotR * 4.5,
                        innerColor: theme.glowOuter.withAlphaComponent(0.55 * dotAlpha),
                        outerColor: theme.glowOuter.withAlphaComponent(0.0)
                    )
                    ctx.setFillColor(theme.glowCore.withAlphaComponent(dotAlpha).cgColor)
                    ctx.fillEllipse(in: CGRect(x: colonX - dotR, y: dy - dotR, width: dotR * 2, height: dotR * 2))
                }
                cursorX += sepW
            } else if idx < tubeCount - 1 {
                cursorX += gap
            }
        }

        // Subtle date caption below chassis
        let caption = showingDivergence ? "DIVERGENCE METER  ·  STEINS GATE" : Self.dateFormatter.string(from: now).uppercased()
        AtelierDraw.drawCenteredString(
            caption,
            in: CGRect(x: bounds.midX - 240, y: chassisRect.minY - 36, width: 480, height: 24),
            font: NSFont.monospacedSystemFont(ofSize: max(6, tubeW * 0.13), weight: .medium),
            color: theme.glowOuter.withAlphaComponent(0.55),
            kern: 2.5
        )
    }
}
