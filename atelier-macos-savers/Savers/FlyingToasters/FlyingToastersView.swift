import Cocoa
import ScreenSaver

private struct ToasterTheme {
    let bg: NSColor
    let chromeLight: NSColor
    let chromeMid: NSColor
    let chromeDark: NSColor
    let wing: NSColor
    let toastCrust: NSColor
    let toastCrumb: NSColor
    let star: NSColor
    let isCRT: Bool

    static func resolve(_ id: String) -> ToasterTheme {
        switch id {
        case "classic_bw":
            return ToasterTheme(
                bg: .hex(0x000000), chromeLight: .hex(0xFFFFFF), chromeMid: .hex(0xB8B8B8), chromeDark: .hex(0x404040),
                wing: .hex(0xFFFFFF), toastCrust: .hex(0xCCCCCC), toastCrumb: .hex(0xEEEEEE),
                star: .hex(0xFFFFFF), isCRT: false
            )
        case "cobalt_mac":
            return ToasterTheme(
                bg: .hex(0x1445BA), chromeLight: .hex(0xFFFFFF), chromeMid: .hex(0xB3CEFF), chromeDark: .hex(0x2856C4),
                wing: .hex(0xF5F8FF), toastCrust: .hex(0xE89D4A), toastCrumb: .hex(0xFFE09E),
                star: .hex(0xB8D4FF), isCRT: false
            )
        case "amber_crt":
            return ToasterTheme(
                bg: .hex(0x120B04), chromeLight: .hex(0xFFCB6B), chromeMid: .hex(0xD98A2B), chromeDark: .hex(0x5C3409),
                wing: .hex(0xFFE099), toastCrust: .hex(0xBA6814), toastCrumb: .hex(0xFFB338),
                star: .hex(0xFFB338), isCRT: true
            )
        default: // starlight
            return ToasterTheme(
                bg: .hex(0x060812), chromeLight: .hex(0xF2F5FA), chromeMid: .hex(0x9BA6BA), chromeDark: .hex(0x2F3647),
                wing: .hex(0xFFFFFF), toastCrust: .hex(0xB87333), toastCrumb: .hex(0xF5C97B),
                star: .hex(0xD4E2FF), isCRT: false
            )
        }
    }
}

private struct Flyer {
    let isToast: Bool
    let xSeed: CGFloat
    let ySeed: CGFloat
    let speed: CGFloat
    let scale: CGFloat
    let phase: Double
}

@objc(FlyingToastersView)
public final class FlyingToastersView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.flyingtoasters"
    private var optionsController: AtelierOptionsController?

    private static let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "HH:mm"
        return df
    }()

    private var themeID: String = "starlight"
    private var showClock: Bool = true
    private var useCRT: Bool = false
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    private let flyers: [Flyer] = [
        Flyer(isToast: false, xSeed: 0.15, ySeed: 0.78, speed: 78, scale: 1.15, phase: 0.0),
        Flyer(isToast: true,  xSeed: 0.42, ySeed: 0.65, speed: 66, scale: 0.95, phase: 0.8),
        Flyer(isToast: false, xSeed: 0.68, ySeed: 0.88, speed: 92, scale: 1.25, phase: 1.7),
        Flyer(isToast: false, xSeed: 0.88, ySeed: 0.42, speed: 72, scale: 0.90, phase: 2.5),
        Flyer(isToast: true,  xSeed: 0.25, ySeed: 0.30, speed: 62, scale: 0.85, phase: 3.1),
        Flyer(isToast: false, xSeed: 0.56, ySeed: 0.22, speed: 84, scale: 1.05, phase: 4.0),
        Flyer(isToast: true,  xSeed: 0.95, ySeed: 0.12, speed: 74, scale: 1.00, phase: 5.2),
        Flyer(isToast: false, xSeed: 0.05, ySeed: 0.48, speed: 68, scale: 0.82, phase: 6.0)
    ]

    // 16x14 toaster body sprite ('L'=light, 'M'=mid, 'D'=dark, 'S'=slot)
    private let toasterBody: [String] = [
        "....LLLLLLLL....",
        "..LLMMMMMMMMLL..",
        ".LMSSMMMMSSMMML.",
        ".LMMMMMMMMMMMML.",
        "LMMMMLLLLLLMMMML",
        "LMMMLMMMMMMLMMML",
        "LMMMLMMMMMMLMMML",
        "LMMMDDDDDDDDMMML",
        "LMMMMMMMMMMMMMML",
        "DMMMMDDDDDDMMMMD",
        ".DDDDDDDDDDDDDD.",
        "..DDD......DDD.."
    ]

    private let wingUp: [String] = [
        "WWWW............",
        ".WWWWW..........",
        "..WWWWWW........",
        "...WWWWWW.......",
        "....WWWW........"
    ]

    private let wingDown: [String] = [
        "....WWWW........",
        "...WWWWWW.......",
        "..WWWWWW........",
        ".WWWWW..........",
        "WWWW............"
    ]

    private let toastSprite: [String] = [
        "..CCCCCCCCCC..",
        ".CRRRRRRRRRRC.",
        "CRRRRRRRRRRRRC",
        "CRRRRRRRRRRRRC",
        ".CRRRRRRRRRRC.",
        ".CRRRRRRRRRRC.",
        ".CRRRRRRRRRRC.",
        ".CRRRRRRRRRRC.",
        "..CCCCCCCCCC.."
    ]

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
        themeID = d?.string(forKey: "theme") ?? "starlight"
        showClock = d?.object(forKey: "showClock") != nil ? (d?.bool(forKey: "showClock") ?? true) : true
        useCRT = d?.object(forKey: "useCRT") != nil ? (d?.bool(forKey: "useCRT") ?? false) : false
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "FlyingToasters Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("starlight", "After Dark Starlight (星夜镀铬)"),
                    AtelierOptionItem("classic_bw", "1989 Classic 1-Bit (初代黑白像素)"),
                    AtelierOptionItem("cobalt_mac", "Sequoia Cobalt (苹果钴蓝)"),
                    AtelierOptionItem("amber_crt", "Amber CRT (琥珀复古显像管)")
                ],
                defaultTheme: "starlight",
                toggleATitle: "Show Corner Pixel Clock / 显示右下角时钟",
                toggleAKey: "showClock",
                toggleADefault: true,
                toggleBTitle: "Enable CRT Scanlines / 启用 CRT 扫描线",
                toggleBKey: "useCRT",
                toggleBDefault: false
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

    private func drawSprite(
        _ rows: [String],
        in ctx: CGContext,
        originX: CGFloat,
        topY: CGFloat,
        px: CGFloat,
        palette: [Character: NSColor]
    ) {
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() {
                guard let color = palette[ch] else { continue }
                ctx.setFillColor(color.cgColor)
                ctx.fill(CGRect(
                    x: originX + CGFloat(c) * px,
                    y: topY - CGFloat(r + 1) * px,
                    width: px + 0.35,
                    height: px + 0.35
                ))
            }
        }
    }

    public override func draw(_ rect: NSRect) {
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let theme = ToasterTheme.resolve(themeID)
        let elapsed = CACurrentMediaTime() - startTime
        ctx.setFillColor(theme.bg.cgColor)
        ctx.fill(bounds)

        // Twinkling pixel starfield
        for i in 0..<50 {
            let sx = CGFloat((i * 83 + 17) % 100) / 100.0 * bounds.width
            let sy = CGFloat((i * 59 + 23) % 100) / 100.0 * bounds.height
            let twinkle = 0.35 + 0.65 * abs(sin(elapsed * 1.3 + Double(i)))
            ctx.setFillColor(theme.star.withAlphaComponent(CGFloat(twinkle) * 0.75).cgColor)
            let s: CGFloat = (i % 6 == 0) ? 3.0 : 2.0
            ctx.fill(CGRect(x: sx, y: sy, width: s, height: s))
        }

        let basePx = max(3.5, min(bounds.width, bounds.height) / 155.0)
        let palette: [Character: NSColor] = [
            "L": theme.chromeLight,
            "M": theme.chromeMid,
            "D": theme.chromeDark,
            "S": theme.bg,
            "W": theme.wing,
            "C": theme.toastCrust,
            "R": theme.toastCrumb
        ]

        let margin = basePx * 45.0
        let wrapW = bounds.width + margin * 2.0
        let wrapH = bounds.height + margin * 2.0

        for f in flyers {
            let px = basePx * f.scale
            let dx = CGFloat(elapsed) * f.speed * (basePx / 4.5)
            let dy = CGFloat(elapsed) * f.speed * 0.62 * (basePx / 4.5)

            var x = (f.xSeed * wrapW - dx).truncatingRemainder(dividingBy: wrapW)
            if x < -margin { x += wrapW }
            var y = (f.ySeed * wrapH - dy).truncatingRemainder(dividingBy: wrapH)
            if y < -margin { y += wrapH }

            if f.isToast {
                drawSprite(toastSprite, in: ctx, originX: x, topY: y, px: px, palette: palette)
            } else {
                let flapCycle = Int((elapsed * 6.0 + f.phase).truncatingRemainder(dividingBy: 2.0))
                let wingRows = flapCycle == 0 ? wingUp : wingDown
                drawSprite(wingRows, in: ctx, originX: x + px * 11, topY: y + px * 3, px: px, palette: palette)
                drawSprite(toasterBody, in: ctx, originX: x, topY: y, px: px, palette: palette)
                drawSprite(wingRows, in: ctx, originX: x - px * 4, topY: y + px * 1, px: px, palette: palette)
            }
        }

        if showClock {
            let clockStr = Self.timeFormatter.string(from: Date())
            let clockW = max(56.0, min(140.0, bounds.width * 0.11))
            let clockH = max(20.0, clockW * 0.35)
            let clockPad = max(10.0, clockW * 0.22)
            let clockRect = CGRect(x: bounds.maxX - clockW - clockPad, y: clockPad, width: clockW, height: clockH)
            AtelierDraw.fillRoundedRect(in: ctx, rect: clockRect, radius: clockH * 0.22, color: theme.bg.withAlphaComponent(0.75))
            AtelierDraw.strokeRoundedRect(in: ctx, rect: clockRect, radius: clockH * 0.22, color: theme.chromeMid.withAlphaComponent(0.4), lineWidth: 1.2)
            AtelierDraw.drawCenteredString(
                clockStr,
                in: clockRect,
                font: NSFont.monospacedDigitSystemFont(ofSize: max(10.0, clockH * 0.5), weight: .semibold),
                color: theme.chromeLight
            )
        }

        if useCRT || theme.isCRT {
            AtelierDraw.drawScanlines(in: ctx, rect: bounds, alpha: 0.22)
        }
    }
}
