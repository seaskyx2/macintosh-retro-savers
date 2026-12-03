import Cocoa
import ScreenSaver

@objc(LuminTypoView)
public final class LuminTypoView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.lumintypo"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "circadian"
    private var showProgressBar: Bool = true
    private var showDate: Bool = true
    private var elapsed: Double = 0

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE  ·  MMM dd"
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
        themeID = d?.string(forKey: "theme") ?? "circadian"
        showProgressBar = d?.object(forKey: "showProgressBar") != nil ? (d?.bool(forKey: "showProgressBar") ?? true) : true
        showDate = d?.object(forKey: "showDate") != nil ? (d?.bool(forKey: "showDate") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "LuminTypo Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("circadian", "Circadian Glow (昼夜色温自适应)"),
                    AtelierOptionItem("obsidian", "Pure Noir (极简黑曜石)"),
                    AtelierOptionItem("paper", "Swiss Gallery White (瑞士画廊白)"),
                    AtelierOptionItem("amber", "Warm Tungsten (暖钨丝暗夜)")
                ],
                defaultTheme: "circadian",
                toggleATitle: "Show Minute Light Bar / 显示底部秒级进度光带",
                toggleAKey: "showProgressBar",
                toggleADefault: true,
                toggleBTitle: "Show Minimal Date / 显示极简日期",
                toggleBKey: "showDate",
                toggleBDefault: true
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

    private func resolveColors(hour: Int) -> (bg: NSColor, glow: NSColor, fg: NSColor, accent: NSColor) {
        switch themeID {
        case "obsidian":
            return (.hex(0x050507), .hex(0x181A22), .hex(0xF5F5F7), .hex(0x7B8394))
        case "paper":
            return (.hex(0xF5F4F0), .hex(0xE8E4DA), .hex(0x161618), .hex(0xD9532F))
        case "amber":
            return (.hex(0x0B0805), .hex(0x3B230B), .hex(0xFFD9A6), .hex(0xF59E0B))
        default: // circadian
            if hour >= 6 && hour < 11 {
                return (.hex(0x0C0F18), .hex(0x523B26), .hex(0xFFF6EB), .hex(0xF5B971))
            } else if hour >= 11 && hour < 17 {
                return (.hex(0x080E1A), .hex(0x19416B), .hex(0xF2F7FF), .hex(0x66B2FF))
            } else if hour >= 17 && hour < 21 {
                return (.hex(0x100B14), .hex(0x5E273B), .hex(0xFFF0F3), .hex(0xFF8A65))
            } else {
                return (.hex(0x05070E), .hex(0x162447), .hex(0xE6ECFF), .hex(0x7C9BFF))
            }
        }
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let now = Date()
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second, .nanosecond], from: now)
        let hour = comps.hour ?? 0
        let minute = comps.minute ?? 0
        let secFrac = Double(comps.second ?? 0) + Double(comps.nanosecond ?? 0) / 1_000_000_000.0

        let colors = resolveColors(hour: hour)

        ctx.setFillColor(colors.bg.cgColor)
        ctx.fill(bounds)

        // Organic breathing circadian glow
        let driftX = CGFloat(sin(elapsed * 0.18)) * bounds.width * 0.08
        let driftY = CGFloat(cos(elapsed * 0.14)) * bounds.height * 0.06
        let breath = 0.85 + 0.15 * sin(elapsed * 0.5)
        AtelierDraw.drawRadialGlow(
            in: ctx,
            center: CGPoint(x: bounds.midX + driftX, y: bounds.midY + driftY),
            radius: max(bounds.width, bounds.height) * 0.62 * CGFloat(breath),
            innerColor: colors.glow.withAlphaComponent(0.55),
            outerColor: colors.bg.withAlphaComponent(0.0)
        )

        // Anti-burn-in micro drift
        let shiftX = CGFloat(sin(elapsed * 0.07)) * bounds.width * 0.012
        let shiftY = CGFloat(cos(elapsed * 0.05)) * bounds.height * 0.012

        let fontSize = min(bounds.width * 0.22, bounds.height * 0.40)
        let font = NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .ultraLight)
        let hStr = String(format: "%02d", hour)
        let mStr = String(format: "%02d", minute)

        let colonAlpha = 0.35 + 0.65 * (0.5 + 0.5 * sin(secFrac * .pi * 2.0))
        let spacing = fontSize * 0.16

        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: colors.fg]
        let hAttr = NSAttributedString(string: hStr, attributes: attrs)
        let mAttr = NSAttributedString(string: mStr, attributes: attrs)
        let cAttr = NSAttributedString(string: ":", attributes: [.font: font, .foregroundColor: colors.fg.withAlphaComponent(CGFloat(colonAlpha))])

        let totalW = hAttr.size().width + cAttr.size().width + mAttr.size().width + spacing * 2
        let baseX = bounds.midX - totalW / 2.0 + shiftX
        let baseY = bounds.midY - hAttr.size().height / 2.0 + shiftY

        hAttr.draw(at: NSPoint(x: baseX, y: baseY))
        cAttr.draw(at: NSPoint(x: baseX + hAttr.size().width + spacing, y: baseY + fontSize * 0.04))
        mAttr.draw(at: NSPoint(x: baseX + hAttr.size().width + cAttr.size().width + spacing * 2, y: baseY))

        // Ultra-refined hairline second progress bar
        if showProgressBar {
            let barW = min(totalW * 0.85, bounds.width * 0.56)
            let barH: CGFloat = max(2.0, fontSize * 0.012)
            let barX = bounds.midX - barW / 2.0 + shiftX
            let barY = baseY - fontSize * 0.12

            AtelierDraw.fillRoundedRect(
                in: ctx,
                rect: CGRect(x: barX, y: barY, width: barW, height: barH),
                radius: barH / 2.0,
                color: colors.fg.withAlphaComponent(0.12)
            )
            let frac = CGFloat(secFrac / 60.0)
            AtelierDraw.fillRoundedRect(
                in: ctx,
                rect: CGRect(x: barX, y: barY, width: max(barH, barW * frac), height: barH),
                radius: barH / 2.0,
                color: colors.accent.withAlphaComponent(0.90)
            )
        }

        if showDate {
            let dStr = dateFormatter.string(from: now).uppercased()
            let dFont = NSFont.systemFont(ofSize: max(11, fontSize * 0.085), weight: .light)
            let dRect = CGRect(x: shiftX, y: baseY - fontSize * 0.28, width: bounds.width, height: fontSize * 0.14)
            AtelierDraw.drawCenteredString(dStr, in: dRect, font: dFont, color: colors.fg.withAlphaComponent(0.55), kern: 4.5)
        }
    }
}
