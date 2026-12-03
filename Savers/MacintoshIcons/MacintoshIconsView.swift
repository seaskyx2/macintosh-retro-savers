import Cocoa
import ScreenSaver

@objc(MacintoshIconsView)
public final class MacintoshIconsView: ScreenSaverView {
    private let bundleID = "com.retromac.screensaver.macintosh-icons"
    private var sheetController: RetroOptionsSheetController?

    private var themeID: String = "spectrum"
    private var showLabels: Bool = true

    private var elapsed: Double = 0
    private var sceneIndex: Int = 0
    private let sceneDuration: Double = 6.5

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
        if defs?.object(forKey: "showLabels") != nil {
            showLabels = defs?.bool(forKey: "showLabels") ?? true
        } else {
            showLabels = true
        }
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if sheetController == nil {
            sheetController = RetroOptionsSheetController(
                title: "Macintosh Icons Options",
                bundleID: bundleID,
                includeSpectrum: true,
                extraOptionTitle: "Show Retro Icon Caption / 显示图标名称",
                extraOptionKey: "showLabels",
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
        if elapsed >= sceneDuration {
            elapsed = 0
            sceneIndex = (sceneIndex + 1) % RetroSprites.gallery.count
        }
        needsDisplay = true
    }

    private func currentPalette() -> RetroPalette {
        if themeID == "spectrum" {
            return RetroPalette.spectrumOrder[sceneIndex % RetroPalette.spectrumOrder.count]
        }
        return RetroPalette.byID(themeID)
    }

    private func easeOutCubic(_ t: Double) -> Double {
        let clamped = max(0.0, min(1.0, t))
        return 1.0 - pow(1.0 - clamped, 3.0)
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.interpolationQuality = .none
        ctx.setShouldAntialias(false)

        let palette = currentPalette()
        let sprite = RetroSprites.gallery[sceneIndex]

        // Background
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(bounds)

        // Subtle giant pixel grid texture
        let gridUnit = max(12, floor(min(bounds.width, bounds.height) / 36.0))
        ctx.setStrokeColor(palette.foreground.withAlphaComponent(0.05).cgColor)
        ctx.setLineWidth(1)
        var gx: CGFloat = 0
        while gx < bounds.width {
            ctx.move(to: CGPoint(x: gx, y: 0))
            ctx.addLine(to: CGPoint(x: gx, y: bounds.height))
            gx += gridUnit
        }
        var gy: CGFloat = 0
        while gy < bounds.height {
            ctx.move(to: CGPoint(x: 0, y: gy))
            ctx.addLine(to: CGPoint(x: bounds.width, y: gy))
            gy += gridUnit
        }
        ctx.strokePath()

        // Oversized hero icon sliding in from alternating corners
        let minDim = min(bounds.width, bounds.height)
        let pixelSize = max(4, floor((minDim * 0.56) / CGFloat(sprite.height)))
        let spriteW = CGFloat(sprite.width) * pixelSize
        let spriteH = CGFloat(sprite.height) * pixelSize

        let enterT = easeOutCubic(elapsed / 0.85)
        let exitT = elapsed > (sceneDuration - 0.75) ? easeOutCubic((elapsed - (sceneDuration - 0.75)) / 0.75) : 0.0

        let targetX = (bounds.width - spriteW) / 2.0
        let targetY = (bounds.height - spriteH) / 2.0 + (showLabels ? pixelSize * 0.6 : 0)

        let dirX: CGFloat = (sceneIndex % 2 == 0) ? 1.0 : -1.0
        let dirY: CGFloat = (sceneIndex % 3 == 0) ? 1.0 : -1.0
        let startX = targetX + dirX * bounds.width * 0.45
        let startY = targetY + dirY * bounds.height * 0.30
        let endX = targetX - dirX * bounds.width * 0.55
        let endY = targetY - dirY * bounds.height * 0.25

        let curX: CGFloat
        let curY: CGFloat
        if exitT > 0 {
            curX = targetX + (endX - targetX) * CGFloat(exitT)
            curY = targetY + (endY - targetY) * CGFloat(exitT)
        } else {
            let bob = sin(elapsed * 2.2) * (pixelSize * 0.35)
            curX = startX + (targetX - startX) * CGFloat(enterT)
            curY = startY + (targetY - startY) * CGFloat(enterT) + CGFloat(bob)
        }

        // Crisp offset shadow
        RetroDrawing.drawSprite(
            sprite,
            in: ctx,
            origin: CGPoint(x: curX + pixelSize, y: curY - pixelSize),
            pixelSize: pixelSize,
            primary: palette.foreground.withAlphaComponent(0.16)
        )

        // Main oversized icon
        RetroDrawing.drawSprite(
            sprite,
            in: ctx,
            origin: CGPoint(x: curX, y: curY),
            pixelSize: pixelSize,
            primary: palette.foreground
        )

        // Caption label in classic pixel font
        if showLabels && enterT > 0.4 && exitT < 0.4 {
            let labelPx = max(2, floor(minDim / 150.0))
            let title = sprite.name.uppercased()
            let size = RetroPixelFont.measure(text: title, pixelSize: labelPx)
            let lx = (bounds.width - size.width) / 2.0
            let ly = max(labelPx * 4, curY - size.height - pixelSize * 1.4)
            RetroPixelFont.draw(
                title,
                in: ctx,
                origin: CGPoint(x: lx, y: ly),
                pixelSize: labelPx,
                color: palette.foreground.withAlphaComponent(0.75)
            )
        }

        // Animated classic arrow cursor gliding in to click before transition
        if elapsed > 2.2 && elapsed < sceneDuration - 0.35 {
            let cursorPhase = (elapsed - 2.2) / (sceneDuration - 2.55)
            let glide = easeOutCubic(min(1.0, cursorPhase * 1.6))
            let cPx = max(2, floor(minDim / 120.0))
            let cStart = CGPoint(x: bounds.width * 0.85, y: bounds.height * 0.15)
            let cEnd = CGPoint(x: targetX + spriteW * 0.62, y: targetY + spriteH * 0.35)
            let cx = cStart.x + (cEnd.x - cStart.x) * CGFloat(glide)
            let cy = cStart.y + (cEnd.y - cStart.y) * CGFloat(glide)

            // Click pulse ring near end of scene
            if elapsed > sceneDuration - 1.1 && elapsed < sceneDuration - 0.7 {
                let ringT = CGFloat((elapsed - (sceneDuration - 1.1)) / 0.4)
                let r = cPx * (4 + ringT * 12)
                ctx.setStrokeColor(palette.accent.withAlphaComponent(1.0 - ringT).cgColor)
                ctx.setLineWidth(max(2, cPx * 0.8))
                ctx.stroke(CGRect(x: cx - r, y: cy + CGFloat(RetroSprites.arrowCursor.height) * cPx - r, width: r * 2, height: r * 2))
            }

            RetroDrawing.drawSprite(
                RetroSprites.arrowCursor,
                in: ctx,
                origin: CGPoint(x: cx, y: cy),
                pixelSize: cPx,
                primary: palette.foreground,
                secondary: palette.background
            )
        }

        if palette.isCRT {
            RetroDrawing.drawCRTScanlines(in: ctx, rect: bounds, alpha: 0.22)
        }
    }
}
