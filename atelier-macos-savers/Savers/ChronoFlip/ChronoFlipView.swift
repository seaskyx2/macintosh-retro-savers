import Cocoa
import ScreenSaver

private struct FlipTheme {
    let bg: NSColor
    let cardTop: NSColor
    let cardBottom: NSColor
    let border: NSColor
    let digit: NSColor
    let hinge: NSColor
    let accent: NSColor
    let meta: NSColor

    static func resolve(_ id: String) -> FlipTheme {
        switch id {
        case "ivory":
            return FlipTheme(
                bg: .hex(0xEAE7E0),
                cardTop: .hex(0xFAF8F4),
                cardBottom: .hex(0xF0EDE6),
                border: .hex(0xD8D3C8),
                digit: .hex(0x1D1D1F),
                hinge: .hex(0xC9C3B8),
                accent: .hex(0xE05A2B),
                meta: .hex(0x78736A)
            )
        case "leica":
            return FlipTheme(
                bg: .hex(0x141517),
                cardTop: .hex(0x232529),
                cardBottom: .hex(0x1C1E22),
                border: .hex(0x34373D),
                digit: .hex(0xECEFF4),
                hinge: .hex(0x0B0C0E),
                accent: .hex(0xE32626),
                meta: .hex(0x8A8F99)
            )
        case "cobalt":
            return FlipTheme(
                bg: .hex(0x091124),
                cardTop: .hex(0x132245),
                cardBottom: .hex(0x0E1A36),
                border: .hex(0x23386B),
                digit: .hex(0xF0F5FF),
                hinge: .hex(0x050A17),
                accent: .hex(0x63A4FF),
                meta: .hex(0x6F88BA)
            )
        case "oled":
            return FlipTheme(
                bg: .hex(0x000000),
                cardTop: .hex(0x101012),
                cardBottom: .hex(0x0B0B0D),
                border: .hex(0x1F1F24),
                digit: .hex(0xCFCFD4),
                hinge: .hex(0x000000),
                accent: .hex(0x6E6E73),
                meta: .hex(0x525257)
            )
        default: // obsidian
            return FlipTheme(
                bg: .hex(0x0B0C0E),
                cardTop: .hex(0x1A1C20),
                cardBottom: .hex(0x141619),
                border: .hex(0x2A2D34),
                digit: .hex(0xF4F5F7),
                hinge: .hex(0x07080A),
                accent: .hex(0xF5A623),
                meta: .hex(0x757A85)
            )
        }
    }
}

private struct FlipSlot {
    var current: String = "00"
    var previous: String = "00"
    var progress: Double = 1.0
}

@objc(ChronoFlipView)
public final class ChronoFlipView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.chronoflip"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "obsidian"
    private var showSeconds: Bool = true
    private var use24Hour: Bool = true

    private var hourSlot = FlipSlot()
    private var minSlot = FlipSlot()
    private var secSlot = FlipSlot()
    private var initializedSlots = false

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEEE · MMM dd, yyyy"
        return f
    }()

    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        self.animationTimeInterval = 1.0 / 60.0
        loadPrefs()
        syncTime(animate: false)
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.animationTimeInterval = 1.0 / 60.0
        loadPrefs()
        syncTime(animate: false)
    }

    private func loadPrefs() {
        let d = ScreenSaverDefaults(forModuleWithName: bundleID)
        themeID = d?.string(forKey: "theme") ?? "obsidian"
        showSeconds = d?.object(forKey: "showSeconds") != nil ? (d?.bool(forKey: "showSeconds") ?? true) : true
        use24Hour = d?.object(forKey: "use24Hour") != nil ? (d?.bool(forKey: "use24Hour") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "ChronoFlip Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("obsidian", "Obsidian Matte (哑光曜石黑)"),
                    AtelierOptionItem("ivory", "Braun Warm Ivory (博朗暖象牙白)"),
                    AtelierOptionItem("leica", "Leica Titanium (徕卡钛灰)"),
                    AtelierOptionItem("cobalt", "Midnight Cobalt (午夜深蓝)"),
                    AtelierOptionItem("oled", "Nocturne OLED (纯黑防烧屏)")
                ],
                defaultTheme: "obsidian",
                toggleATitle: "Show Seconds Flap / 显示秒数翻页卡片",
                toggleAKey: "showSeconds",
                toggleADefault: true,
                toggleBTitle: "24-Hour Format / 24 小时制",
                toggleBKey: "use24Hour",
                toggleBDefault: true
            ) { [weak self] in
                self?.loadPrefs()
                self?.syncTime(animate: false)
                self?.needsDisplay = true
            }
        }
        return optionsController?.window
    }

    private func syncTime(animate: Bool) {
        let comps = Calendar.current.dateComponents([.hour, .minute, .second], from: Date())
        let rawH = comps.hour ?? 0
        let dispH = use24Hour ? rawH : ((rawH % 12 == 0) ? 12 : rawH % 12)
        let hStr = String(format: "%02d", dispH)
        let mStr = String(format: "%02d", comps.minute ?? 0)
        let sStr = String(format: "%02d", comps.second ?? 0)

        func update(_ slot: inout FlipSlot, _ val: String) {
            if !initializedSlots || !animate {
                slot.current = val
                slot.previous = val
                slot.progress = 1.0
            } else if slot.current != val {
                slot.previous = slot.current
                slot.current = val
                slot.progress = 0.0
            }
        }

        update(&hourSlot, hStr)
        update(&minSlot, mStr)
        update(&secSlot, sStr)
        initializedSlots = true
    }

    public override func animateOneFrame() {
        syncTime(animate: true)
        let step = animationTimeInterval / 0.42
        if hourSlot.progress < 1.0 { hourSlot.progress = min(1.0, hourSlot.progress + step) }
        if minSlot.progress < 1.0 { minSlot.progress = min(1.0, minSlot.progress + step) }
        if secSlot.progress < 1.0 { secSlot.progress = min(1.0, secSlot.progress + step) }
        needsDisplay = true
    }

    private func drawFlipCard(
        in ctx: CGContext,
        rect: CGRect,
        slot: FlipSlot,
        theme: FlipTheme,
        ampmBadge: String? = nil
    ) {
        let radius = min(rect.width, rect.height) * 0.09
        let midY = rect.midY
        let topRect = CGRect(x: rect.minX, y: midY, width: rect.width, height: rect.height / 2.0)
        let bottomRect = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height / 2.0)
        let font = NSFont.monospacedDigitSystemFont(ofSize: rect.height * 0.68, weight: .bold)

        // Subtle outer drop shadow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -rect.height * 0.03), blur: rect.height * 0.08, color: NSColor.black.withAlphaComponent(0.35).cgColor)
        AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardBottom)
        ctx.restoreGState()

        // Base top half (shows NEW value)
        ctx.saveGState()
        ctx.clip(to: topRect)
        AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardTop)
        AtelierDraw.drawCenteredString(slot.current, in: rect, font: font, color: theme.digit)
        ctx.restoreGState()

        // Base bottom half (shows OLD value until second half of flip, then NEW)
        ctx.saveGState()
        ctx.clip(to: bottomRect)
        AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardBottom)
        AtelierDraw.drawCenteredString(slot.progress < 0.5 ? slot.previous : slot.previous, in: rect, font: font, color: theme.digit)
        if slot.progress >= 1.0 {
            AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardBottom)
            AtelierDraw.drawCenteredString(slot.current, in: rect, font: font, color: theme.digit)
        }
        ctx.restoreGState()

        // Animated 3D-foreshortened flap
        if slot.progress < 1.0 {
            let p = AtelierMath.easeInOutQuart(slot.progress)
            if p < 0.5 {
                // Top flap folding down from 1.0 -> 0.0 height
                let scaleY = CGFloat(1.0 - p * 2.0)
                ctx.saveGState()
                ctx.clip(to: topRect)
                ctx.translateBy(x: 0, y: midY)
                ctx.scaleBy(x: 1.0, y: max(0.01, scaleY))
                ctx.translateBy(x: 0, y: -midY)
                AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardTop)
                AtelierDraw.drawCenteredString(slot.previous, in: rect, font: font, color: theme.digit)
                // Dynamic shadow darkening as flap tilts away from light
                ctx.setFillColor(NSColor.black.withAlphaComponent(CGFloat(p * 0.55)).cgColor)
                ctx.fill(topRect)
                ctx.restoreGState()
            } else {
                // Bottom flap unfolding down from 0.0 -> 1.0 height
                let localP = (p - 0.5) * 2.0
                let scaleY = CGFloat(localP)
                ctx.saveGState()
                ctx.clip(to: bottomRect)
                ctx.translateBy(x: 0, y: midY)
                ctx.scaleBy(x: 1.0, y: max(0.01, scaleY))
                ctx.translateBy(x: 0, y: -midY)
                AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: radius, color: theme.cardBottom)
                AtelierDraw.drawCenteredString(slot.current, in: rect, font: font, color: theme.digit)
                // Specular highlight fading as flap lands
                ctx.setFillColor(NSColor.white.withAlphaComponent(CGFloat((1.0 - localP) * 0.16)).cgColor)
                ctx.fill(bottomRect)
                ctx.restoreGState()
            }
        }

        // Crisp bevel border
        AtelierDraw.strokeRoundedRect(in: ctx, rect: rect.insetBy(dx: 0.75, dy: 0.75), radius: radius, color: theme.border, lineWidth: 1.5)

        // Precision center split line & metal hinge rivets
        let splitH = max(2.0, rect.height * 0.014)
        ctx.setFillColor(theme.hinge.cgColor)
        ctx.fill(CGRect(x: rect.minX, y: midY - splitH / 2.0, width: rect.width, height: splitH))

        let rivetW = max(4.0, rect.width * 0.025)
        let rivetH = max(12.0, rect.height * 0.075)
        AtelierDraw.fillRoundedRect(in: ctx, rect: CGRect(x: rect.minX + rivetW * 0.8, y: midY - rivetH / 2.0, width: rivetW, height: rivetH), radius: rivetW / 2.5, color: theme.border)
        AtelierDraw.fillRoundedRect(in: ctx, rect: CGRect(x: rect.maxX - rivetW * 1.8, y: midY - rivetH / 2.0, width: rivetW, height: rivetH), radius: rivetW / 2.5, color: theme.border)

        if let badge = ampmBadge {
            let bFont = NSFont.systemFont(ofSize: max(10, rect.height * 0.075), weight: .semibold)
            let bRect = CGRect(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.07, width: rect.width * 0.28, height: rect.height * 0.14)
            AtelierDraw.drawCenteredString(badge, in: bRect, font: bFont, color: theme.accent, kern: 1.5)
        }
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let theme = FlipTheme.resolve(themeID)

        ctx.setFillColor(theme.bg.cgColor)
        ctx.fill(bounds)

        // Subtle ambient center vignette
        AtelierDraw.drawRadialGlow(
            in: ctx,
            center: CGPoint(x: bounds.midX, y: bounds.midY),
            radius: max(bounds.width, bounds.height) * 0.65,
            innerColor: theme.cardTop.withAlphaComponent(0.24),
            outerColor: theme.bg.withAlphaComponent(0.0)
        )

        let cardCount = showSeconds ? 3 : 2
        let gap = min(bounds.width, bounds.height) * 0.032
        let maxW = bounds.width * 0.84
        let cardW = min((maxW - gap * CGFloat(cardCount - 1)) / CGFloat(cardCount), bounds.height * 0.48)
        let cardH = cardW * 1.06
        let totalW = cardW * CGFloat(cardCount) + gap * CGFloat(cardCount - 1)
        let startX = (bounds.width - totalW) / 2.0
        let startY = (bounds.height - cardH) / 2.0 + bounds.height * 0.02

        let isPM = (Calendar.current.component(.hour, from: Date()) >= 12)
        let ampm = use24Hour ? nil : (isPM ? "PM" : "AM")

        let hourRect = CGRect(x: startX, y: startY, width: cardW, height: cardH)
        let minRect = CGRect(x: startX + cardW + gap, y: startY, width: cardW, height: cardH)
        drawFlipCard(in: ctx, rect: hourRect, slot: hourSlot, theme: theme, ampmBadge: ampm)
        drawFlipCard(in: ctx, rect: minRect, slot: minSlot, theme: theme)

        if showSeconds {
            let secRect = CGRect(x: startX + (cardW + gap) * 2.0, y: startY, width: cardW, height: cardH)
            drawFlipCard(in: ctx, rect: secRect, slot: secSlot, theme: theme)
        }

        // Minimalist date line underneath
        let dateStr = dateFormatter.string(from: Date()).uppercased()
        let dateFont = NSFont.systemFont(ofSize: max(11, cardH * 0.058), weight: .medium)
        let dateRect = CGRect(x: 0, y: startY - cardH * 0.19, width: bounds.width, height: cardH * 0.12)
        AtelierDraw.drawCenteredString(dateStr, in: dateRect, font: dateFont, color: theme.meta, kern: 3.2)
    }
}
