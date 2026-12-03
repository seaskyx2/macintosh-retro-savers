import Cocoa
import ScreenSaver

@objc(ClassicDesktop1984View)
public final class ClassicDesktop1984View: ScreenSaverView {
    private let bundleID = "com.retromac.screensaver.classic-desktop-1984"
    private var sheetController: RetroOptionsSheetController?

    private var themeID: String = "platinum"
    private var showMenuClock: Bool = true
    private var elapsed: Double = 0
    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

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
        themeID = defs?.string(forKey: "theme") ?? "platinum"
        if defs?.object(forKey: "showMenuClock") != nil {
            showMenuClock = defs?.bool(forKey: "showMenuClock") ?? true
        } else {
            showMenuClock = true
        }
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if sheetController == nil {
            sheetController = RetroOptionsSheetController(
                title: "Classic Desktop 1984 Options",
                bundleID: bundleID,
                includeSpectrum: true,
                extraOptionTitle: "Show Live Menu Bar Clock / 菜单栏实时时钟",
                extraOptionKey: "showMenuClock",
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
            let idx = Int(elapsed / 14.0) % RetroPalette.spectrumOrder.count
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
        let px = max(2, floor(minDim / 260.0))

        // 1. Classic 1-bit stipple desktop pattern
        RetroDrawing.drawStippleBackground(
            in: ctx,
            rect: bounds,
            colorA: palette.background,
            colorB: palette.muted.withAlphaComponent(0.35),
            cellSize: max(2, px)
        )

        // 2. Classic Top Menu Bar
        let menuH = max(24, px * 11)
        let menuRect = CGRect(x: 0, y: bounds.height - menuH, width: bounds.width, height: menuH)
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(menuRect)
        ctx.setFillColor(palette.foreground.cgColor)
        ctx.fill(CGRect(x: 0, y: menuRect.minY, width: bounds.width, height: max(2, px * 0.7)))

        let menuItems = "MAC   FILE   EDIT   VIEW   SPECIAL"
        RetroPixelFont.draw(
            menuItems,
            in: ctx,
            origin: CGPoint(x: px * 6, y: menuRect.minY + (menuH - 7 * px) / 2),
            pixelSize: px,
            color: palette.foreground
        )

        if showMenuClock {
            let clockText = timeFormatter.string(from: Date())
            let cSize = RetroPixelFont.measure(text: clockText, pixelSize: px)
            RetroPixelFont.draw(
                clockText,
                in: ctx,
                origin: CGPoint(x: bounds.width - cSize.width - px * 6, y: menuRect.minY + (menuH - cSize.height) / 2),
                pixelSize: px,
                color: palette.foreground
            )
        }

        // 3. Desktop Icons on right column (Macintosh HD + Trash)
        let iconPx = max(2, floor(minDim / 180.0))
        let iconW = 16 * iconPx
        let rightX = bounds.width - iconW - iconPx * 6
        RetroDrawing.drawSprite(
            RetroSprites.floppyDisk,
            in: ctx,
            origin: CGPoint(x: rightX, y: bounds.height - menuH - iconW - iconPx * 6),
            pixelSize: iconPx,
            primary: palette.foreground
        )
        RetroDrawing.drawSprite(
            RetroSprites.trashCan,
            in: ctx,
            origin: CGPoint(x: rightX, y: iconPx * 6),
            pixelSize: iconPx,
            primary: palette.foreground
        )

        // 4. Cycle through 3 animated classic Finder windows
        let cycle = elapsed.truncatingRemainder(dividingBy: 21.0)
        let activeStage = Int(cycle / 7.0) // 0: Welcome, 1: Finder Icons, 2: MacPaint Doodle

        // Background Finder Window
        let win1W = min(bounds.width * 0.56, 560 * (px / 2.0))
        let win1H = min((bounds.height - menuH) * 0.54, 340 * (px / 2.0))
        let driftX = CGFloat(sin(elapsed * 0.45)) * px * 8
        let driftY = CGFloat(cos(elapsed * 0.35)) * px * 5
        let win1 = CGRect(
            x: bounds.width * 0.14 + driftX,
            y: bounds.height * 0.28 + driftY,
            width: win1W,
            height: win1H
        )
        RetroDrawing.drawClassicWindowFrame(
            in: ctx,
            rect: win1,
            title: "MACINTOSH HD",
            palette: palette,
            borderWidth: max(2, px * 0.8),
            pixelSize: px
        )

        // Draw 4 icons inside Macintosh HD window
        let innerIconPx = max(2, floor(min(win1W, win1H) / 68.0))
        let innerSprites = [RetroSprites.folder, RetroSprites.paintBrush, RetroSprites.commandKey, RetroSprites.watch]
        let cellW = win1.width / 4.0
        for (idx, sp) in innerSprites.enumerated() {
            let sx = win1.minX + cellW * CGFloat(idx) + (cellW - CGFloat(sp.width) * innerIconPx) / 2.0
            let sy = win1.midY - CGFloat(sp.height) * innerIconPx * 0.45
            RetroDrawing.drawSprite(sp, in: ctx, origin: CGPoint(x: sx, y: sy), pixelSize: innerIconPx, primary: palette.foreground)
        }

        // Foreground Animated Window
        let win2W = min(bounds.width * 0.46, 460 * (px / 2.0))
        let win2H = min((bounds.height - menuH) * 0.44, 280 * (px / 2.0))
        let win2 = CGRect(
            x: bounds.width * 0.36 - driftX * 0.6,
            y: bounds.height * 0.16 - driftY * 0.6,
            width: win2W,
            height: win2H
        )

        let title2: String
        switch activeStage {
        case 0: title2 = "WELCOME"
        case 1: title2 = "ABOUT SYSTEM 1.0"
        default: title2 = "MACPAINT"
        }

        RetroDrawing.drawClassicWindowFrame(
            in: ctx,
            rect: win2,
            title: title2,
            palette: palette,
            borderWidth: max(2, px * 0.8),
            pixelSize: px
        )

        let bodyRect = CGRect(x: win2.minX + px * 4, y: win2.minY + px * 4, width: win2.width - px * 8, height: win2.height - max(22, px * 12) - px * 8)

        if activeStage == 0 {
            let spPx = max(2, floor(bodyRect.height / 24.0))
            let sp = RetroSprites.happyMac
            RetroDrawing.drawSprite(
                sp,
                in: ctx,
                origin: CGPoint(x: bodyRect.midX - CGFloat(sp.width) * spPx / 2, y: bodyRect.midY - CGFloat(sp.height) * spPx * 0.15),
                pixelSize: spPx,
                primary: palette.foreground
            )
            let msg = "WELCOME TO MACINTOSH."
            let mPx = max(1.5, px * 0.9)
            let mSize = RetroPixelFont.measure(text: msg, pixelSize: mPx)
            RetroPixelFont.draw(
                msg,
                in: ctx,
                origin: CGPoint(x: bodyRect.midX - mSize.width / 2, y: bodyRect.minY + mPx * 3),
                pixelSize: mPx,
                color: palette.foreground
            )
        } else if activeStage == 1 {
            let lines = [
                "SYSTEM SOFTWARE 1.0",
                "MEMORY: 128K RAM",
                "DISPLAY: 1-BIT PIXEL",
                "DESIGNED IN 1984"
            ]
            let lPx = max(1.5, px * 0.85)
            let lineGap = lPx * 11
            let startY = bodyRect.midY + lineGap * 1.2
            for (i, line) in lines.enumerated() {
                let sz = RetroPixelFont.measure(text: line, pixelSize: lPx)
                RetroPixelFont.draw(
                    line,
                    in: ctx,
                    origin: CGPoint(x: bodyRect.midX - sz.width / 2, y: startY - CGFloat(i) * lineGap),
                    pixelSize: lPx,
                    color: i == 0 ? palette.accent : palette.foreground
                )
            }
        } else {
            // Animated geometric MacPaint sketch drawing progressively
            let localT = (cycle - 14.0) / 7.0
            let steps = Int(min(48.0, max(1.0, localT * 56.0)))
            ctx.setStrokeColor(palette.foreground.cgColor)
            ctx.setLineWidth(max(1.5, px * 0.8))
            for i in 0..<steps {
                let a = Double(i) * 0.28
                let r = Double(min(bodyRect.width, bodyRect.height)) * 0.42 * (Double(i) / 48.0)
                let x = bodyRect.midX + CGFloat(cos(a) * r)
                let y = bodyRect.midY + CGFloat(sin(a) * r)
                if i == 0 {
                    ctx.move(to: CGPoint(x: x, y: y))
                } else {
                    ctx.addLine(to: CGPoint(x: x, y: y))
                }
            }
            ctx.strokePath()
        }

        // 5. Floating retro arrow cursor
        let cursorX = bounds.midX + CGFloat(cos(elapsed * 0.85)) * bounds.width * 0.26
        let cursorY = bounds.midY + CGFloat(sin(elapsed * 0.65)) * bounds.height * 0.22
        RetroDrawing.drawSprite(
            RetroSprites.arrowCursor,
            in: ctx,
            origin: CGPoint(x: cursorX, y: cursorY),
            pixelSize: max(2, px),
            primary: palette.foreground,
            secondary: palette.background
        )

        if palette.isCRT {
            RetroDrawing.drawCRTScanlines(in: ctx, rect: bounds, alpha: 0.22)
        }
    }
}
