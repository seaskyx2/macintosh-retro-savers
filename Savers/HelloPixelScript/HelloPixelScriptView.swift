import Cocoa
import ScreenSaver

@objc(HelloPixelScriptView)
public final class HelloPixelScriptView: ScreenSaverView {
    private let bundleID = "com.retromac.screensaver.hello-pixel-script"
    private var sheetController: RetroOptionsSheetController?

    private var themeID: String = "spectrum"
    private var showRainbowBar: Bool = true
    private var elapsed: Double = 0
    private let phraseDuration: Double = 7.0

    private let phrases: [(String, String)] = [
        ("HELLO.", "MACINTOSH 1984"),
        ("THINK DIFFERENT.", "HERE'S TO THE CRAZY ONES."),
        ("WELCOME TO MAC.", "INSANELY GREAT."),
        ("PIXEL BY PIXEL.", "1-BIT GRAPHICS FOREVER.")
    ]

    private let classicSixColors: [NSColor] = [
        NSColor(srgbRed: 0.38, green: 0.73, blue: 0.27, alpha: 1.0), // Green
        NSColor(srgbRed: 0.99, green: 0.72, blue: 0.15, alpha: 1.0), // Yellow
        NSColor(srgbRed: 0.96, green: 0.51, blue: 0.12, alpha: 1.0), // Orange
        NSColor(srgbRed: 0.88, green: 0.23, blue: 0.24, alpha: 1.0), // Red
        NSColor(srgbRed: 0.59, green: 0.24, blue: 0.59, alpha: 1.0), // Purple
        NSColor(srgbRed: 0.00, green: 0.62, blue: 0.86, alpha: 1.0)  // Blue
    ]

    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        self.animationTimeInterval = 1.0 / 30.0
        loadPreferences()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.animationTimeInterval = 1.0 / 30.0
        loadPreferences()
    }

    private func loadPreferences() {
        let defs = ScreenSaverDefaults(forModuleWithName: bundleID)
        themeID = defs?.string(forKey: "theme") ?? "spectrum"
        if defs?.object(forKey: "showRainbowBar") != nil {
            showRainbowBar = defs?.bool(forKey: "showRainbowBar") ?? true
        } else {
            showRainbowBar = true
        }
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if sheetController == nil {
            sheetController = RetroOptionsSheetController(
                title: "Hello Pixel Script Options",
                bundleID: bundleID,
                includeSpectrum: true,
                extraOptionTitle: "Show Retro 6-Color Stripe / 显示经典六色彩条",
                extraOptionKey: "showRainbowBar",
                extraDefault: true
            ) { [weak self] in
                self?.loadPreferences()
                self?.needsDisplay = true
            }
        }
        return sheetController?.window
    }

    public override func animateOneFrame() {
        elapsed += animationTimeInterval
        needsDisplay = true
    }

    private func currentPalette(index: Int) -> RetroPalette {
        if themeID == "spectrum" {
            return RetroPalette.spectrumOrder[index % RetroPalette.spectrumOrder.count]
        }
        return RetroPalette.byID(themeID)
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.interpolationQuality = .none
        ctx.setShouldAntialias(false)

        let idx = Int(elapsed / phraseDuration) % phrases.count
        let localT = elapsed.truncatingRemainder(dividingBy: phraseDuration)
        let palette = currentPalette(index: idx)
        let (headline, subtitle) = phrases[idx]

        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(bounds)

        // Subtle animated pixel wave dots in background
        let dotStep = max(24, floor(min(bounds.width, bounds.height) / 18.0))
        ctx.setFillColor(palette.foreground.withAlphaComponent(0.08).cgColor)
        var y = dotStep / 2
        while y < bounds.height {
            var x = dotStep / 2
            while x < bounds.width {
                let wave = sin(Double(x) * 0.015 + elapsed * 1.6) * cos(Double(y) * 0.015 - elapsed * 1.1)
                if wave > 0.35 {
                    let s = max(2, floor(dotStep * 0.14))
                    ctx.fill(CGRect(x: x, y: y, width: s, height: s))
                }
                x += dotStep
            }
            y += dotStep
        }

        // Classic 6-color stripe ribbon at bottom
        if showRainbowBar {
            let stripeH = max(3, floor(bounds.height * 0.012))
            for (i, c) in classicSixColors.enumerated() {
                ctx.setFillColor(c.cgColor)
                let sy = CGFloat(classicSixColors.count - 1 - i) * stripeH + bounds.height * 0.06
                ctx.fill(CGRect(x: bounds.width * 0.12, y: sy, width: bounds.width * 0.76, height: stripeH))
            }
        }

        // Progressive typewriter / pixel reveal of headline
        let revealRatio = min(1.0, localT / 2.0)
        let visibleCount = max(1, Int(ceil(Double(headline.count) * revealRatio)))
        let shownHeadline = String(headline.prefix(visibleCount))

        let maxTextWidth = bounds.width * 0.80
        let idealPx = floor(min(bounds.height * 0.14 / 7.0, maxTextWidth / CGFloat(max(6, headline.count) * 6)))
        let headPx = max(3, idealPx)
        let fullSize = RetroPixelFont.measure(text: headline, pixelSize: headPx)
        let startX = (bounds.width - fullSize.width) / 2.0
        let startY = (bounds.height - fullSize.height) / 2.0 + headPx * 1.5

        // Crisp drop shadow
        RetroPixelFont.draw(
            shownHeadline,
            in: ctx,
            origin: CGPoint(x: startX + headPx * 0.5, y: startY - headPx * 0.5),
            pixelSize: headPx,
            color: palette.foreground.withAlphaComponent(0.18)
        )
        RetroPixelFont.draw(
            shownHeadline,
            in: ctx,
            origin: CGPoint(x: startX, y: startY),
            pixelSize: headPx,
            color: palette.foreground
        )

        // Blinking block cursor
        if Int(elapsed * 3.0) % 2 == 0 {
            let shownSize = RetroPixelFont.measure(text: shownHeadline, pixelSize: headPx)
            ctx.setFillColor(palette.accent.cgColor)
            ctx.fill(CGRect(x: startX + shownSize.width + headPx, y: startY, width: headPx * 3, height: headPx * 7))
        }

        // Subtitle appears after headline finishes typing
        if localT > 1.8 {
            let subPx = max(2, floor(headPx * 0.36))
            let subSize = RetroPixelFont.measure(text: subtitle, pixelSize: subPx)
            RetroPixelFont.draw(
                subtitle,
                in: ctx,
                origin: CGPoint(x: (bounds.width - subSize.width) / 2.0, y: startY - subSize.height - headPx * 3.0),
                pixelSize: subPx,
                color: palette.foreground.withAlphaComponent(0.72)
            )
        }

        // Small Happy Mac emblem above headline
        let iconPx = max(2, floor(headPx * 0.42))
        let icon = RetroSprites.happyMac
        RetroDrawing.drawSprite(
            icon,
            in: ctx,
            origin: CGPoint(x: (bounds.width - CGFloat(icon.width) * iconPx) / 2.0, y: startY + fullSize.height + headPx * 3.2),
            pixelSize: iconPx,
            primary: palette.foreground
        )

        if palette.isCRT {
            RetroDrawing.drawCRTScanlines(in: ctx, rect: bounds, alpha: 0.22)
        }
    }
}
