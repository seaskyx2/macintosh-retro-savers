import Cocoa
import ScreenSaver

@objc(MacintoshCRTClockView)
public final class MacintoshCRTClockView: ScreenSaverView {
    private let bundleID = "com.retromac.screensaver.macintosh-crt-clock"
    private var sheetController: RetroOptionsSheetController?

    private var themeID: String = "phosphor_green"
    private var showSeconds: Bool = true
    private var elapsed: Double = 0

    private let hmFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()
    private let hmsFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE MMM dd yyyy"
        return f
    }()

    public override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        self.animationTimeInterval = 1.0 / 20.0
        loadPreferences()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.animationTimeInterval = 1.0 / 20.0
        loadPreferences()
    }

    private func loadPreferences() {
        let defs = ScreenSaverDefaults(forModuleWithName: bundleID)
        themeID = defs?.string(forKey: "theme") ?? "phosphor_green"
        if defs?.object(forKey: "showSeconds") != nil {
            showSeconds = defs?.bool(forKey: "showSeconds") ?? true
        } else {
            showSeconds = true
        }
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if sheetController == nil {
            sheetController = RetroOptionsSheetController(
                title: "Macintosh CRT Clock Options",
                bundleID: bundleID,
                includeSpectrum: true,
                extraOptionTitle: "Show Seconds / 显示秒数",
                extraOptionKey: "showSeconds",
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

    private func currentPalette() -> RetroPalette {
        if themeID == "spectrum" {
            let idx = Int(elapsed / 12.0) % RetroPalette.spectrumOrder.count
            return RetroPalette.spectrumOrder[idx]
        }
        return RetroPalette.byID(themeID)
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.interpolationQuality = .none
        ctx.setShouldAntialias(false)

        let palette = currentPalette()
        let minDim = min(bounds.width, bounds.height)
        let basePx = max(2, floor(minDim / 240.0))

        // Background
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(bounds)

        // Drifting miniature classic Mac icons in background
        let floatIcons = [RetroSprites.happyMac, RetroSprites.commandKey, RetroSprites.floppyDisk, RetroSprites.pixelPup]
        let floatPx = max(2, floor(minDim / 200.0))
        for (i, sp) in floatIcons.enumerated() {
            let speed = 0.22 + Double(i) * 0.07
            let fx = (bounds.width * 0.15) + CGFloat(i) * (bounds.width * 0.22) + CGFloat(sin(elapsed * speed + Double(i))) * bounds.width * 0.06
            let fy = (bounds.height * 0.18) + CGFloat((i % 2)) * (bounds.height * 0.62) + CGFloat(cos(elapsed * speed * 0.9 + Double(i))) * bounds.height * 0.06
            RetroDrawing.drawSprite(
                sp,
                in: ctx,
                origin: CGPoint(x: fx, y: fy),
                pixelSize: floatPx,
                primary: palette.foreground.withAlphaComponent(0.14)
            )
        }

        // Classic Macintosh Alarm Clock Desk Accessory Window
        let winW = min(bounds.width * 0.78, 760 * (basePx / 2.0))
        let winH = min(bounds.height * 0.46, 320 * (basePx / 2.0))
        let gentleX = CGFloat(sin(elapsed * 0.28)) * basePx * 6
        let gentleY = CGFloat(cos(elapsed * 0.22)) * basePx * 4
        let winRect = CGRect(
            x: (bounds.width - winW) / 2.0 + gentleX,
            y: (bounds.height - winH) / 2.0 + gentleY,
            width: winW,
            height: winH
        )

        RetroDrawing.drawClassicWindowFrame(
            in: ctx,
            rect: winRect,
            title: "ALARM CLOCK",
            palette: palette,
            borderWidth: max(2, basePx),
            pixelSize: basePx
        )

        let now = Date()
        let timeString = showSeconds ? hmsFormatter.string(from: now) : hmFormatter.string(from: now)
        let dateString = dateFormatter.string(from: now).uppercased()

        let titleBarH = max(22, basePx * 12)
        let bodyH = winRect.height - titleBarH
        let clockPx = max(3, floor(min((winRect.width * 0.82) / CGFloat(timeString.count * 6), (bodyH * 0.44) / 7.0)))
        let clockSize = RetroPixelFont.measure(text: timeString, pixelSize: clockPx)

        let clockX = winRect.midX - clockSize.width / 2.0
        let clockY = winRect.minY + bodyH * 0.44

        // Soft phosphor glow for CRT palettes
        if palette.isCRT {
            RetroPixelFont.draw(
                timeString,
                in: ctx,
                origin: CGPoint(x: clockX + clockPx * 0.3, y: clockY - clockPx * 0.3),
                pixelSize: clockPx,
                color: palette.accent.withAlphaComponent(0.28)
            )
        }
        RetroPixelFont.draw(
            timeString,
            in: ctx,
            origin: CGPoint(x: clockX, y: clockY),
            pixelSize: clockPx,
            color: palette.foreground
        )

        // Date footer inside clock window
        let datePx = max(2, floor(clockPx * 0.32))
        let dateSize = RetroPixelFont.measure(text: dateString, pixelSize: datePx)
        RetroPixelFont.draw(
            dateString,
            in: ctx,
            origin: CGPoint(x: winRect.midX - dateSize.width / 2.0, y: winRect.minY + bodyH * 0.16),
            pixelSize: datePx,
            color: palette.foreground.withAlphaComponent(0.75)
        )

        // Always draw subtle CRT scanlines in CRT themes (and very light in non-CRT)
        RetroDrawing.drawCRTScanlines(in: ctx, rect: bounds, alpha: palette.isCRT ? 0.26 : 0.06)
    }
}
