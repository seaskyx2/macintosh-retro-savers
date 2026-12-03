import Cocoa
import ScreenSaver

private struct LoFiTheme {
    let roomWall: NSColor
    let roomTrim: NSColor
    let skyTop: NSColor
    let skyBot: NSColor
    let cityBack: NSColor
    let cityFront: NSColor
    let neonA: NSColor
    let neonB: NSColor
    let lampWarm: NSColor
    let rain: NSColor
    let catBody: NSColor

    static func resolve(_ id: String) -> LoFiTheme {
        switch id {
        case "cyber_violet":
            return LoFiTheme(
                roomWall: .hex(0x0E0B1A), roomTrim: .hex(0x1E1833),
                skyTop: .hex(0x160C2E), skyBot: .hex(0x3B1A5A),
                cityBack: .hex(0x231442), cityFront: .hex(0x130B26),
                neonA: .hex(0xFF47C2), neonB: .hex(0x38F2FF),
                lampWarm: .hex(0xFFB86C), rain: .hex(0x9AE8FF), catBody: .hex(0x1A1526)
            )
        case "cozy_amber":
            return LoFiTheme(
                roomWall: .hex(0x140E0A), roomTrim: .hex(0x291C13),
                skyTop: .hex(0x131722), skyBot: .hex(0x292D3E),
                cityBack: .hex(0x1B1F2E), cityFront: .hex(0x10131C),
                neonA: .hex(0xFFB347), neonB: .hex(0x70C1B3),
                lampWarm: .hex(0xFFD27D), rain: .hex(0xB8CFE5), catBody: .hex(0x2B1E17)
            )
        default: // tokyo_neon
            return LoFiTheme(
                roomWall: .hex(0x090C14), roomTrim: .hex(0x171E2E),
                skyTop: .hex(0x091124), skyBot: .hex(0x1B2B4B),
                cityBack: .hex(0x13203B), cityFront: .hex(0x0B1324),
                neonA: .hex(0xFF5E7E), neonB: .hex(0x47E5FF),
                lampWarm: .hex(0xFFC86B), rain: .hex(0x88D4FF), catBody: .hex(0x121622)
            )
        }
    }
}

@objc(LoFiPixelWindowView)
public final class LoFiPixelWindowView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.lofipixelwindow"
    private var optionsController: AtelierOptionsController?

    private static let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "HH:mm"
        return df
    }()

    private var themeID: String = "tokyo_neon"
    private var showDeskClock: Bool = true
    private var showPixelTrain: Bool = true
    private var startTime: CFTimeInterval = CACurrentMediaTime()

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
        themeID = d?.string(forKey: "theme") ?? "tokyo_neon"
        showDeskClock = d?.object(forKey: "showDeskClock") != nil ? (d?.bool(forKey: "showDeskClock") ?? true) : true
        showPixelTrain = d?.object(forKey: "showPixelTrain") != nil ? (d?.bool(forKey: "showPixelTrain") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "LoFiPixelWindow Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("tokyo_neon", "Tokyo Rainy Night (东京霓虹夜雨)"),
                    AtelierOptionItem("cyber_violet", "Cyberpunk Violet (赛博暗紫夜色)"),
                    AtelierOptionItem("cozy_amber", "Cozy Amber Study (复古暖橙书房)")
                ],
                defaultTheme: "tokyo_neon",
                toggleATitle: "Show Windowsill Pixel Clock / 显示窗台数字时钟",
                toggleAKey: "showDeskClock",
                toggleADefault: true,
                toggleBTitle: "Show Elevated Pixel Train / 显示高架桥霓虹列车",
                toggleBKey: "showPixelTrain",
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
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let theme = LoFiTheme.resolve(themeID)
        let elapsed = CACurrentMediaTime() - startTime
        let now = Date()

        // Room wall backdrop
        ctx.setFillColor(theme.roomWall.cgColor)
        ctx.fill(bounds)

        // Centered wide pixel window
        let winW = min(bounds.width * 0.78, bounds.height * 1.24)
        let winH = winW * 0.56
        let winRect = CGRect(x: bounds.midX - winW / 2, y: bounds.midY - winH * 0.36, width: winW, height: winH)
        let px = max(3.0, winW / 120.0)

        // Window exterior clipped area
        ctx.saveGState()
        ctx.clip(to: winRect)

        AtelierDraw.drawLinearGradient(in: ctx, rect: winRect, topColor: theme.skyTop, bottomColor: theme.skyBot)

        // Distant stars / moon
        ctx.setFillColor(NSColor.hex(0xFFF6D6, alpha: 0.75).cgColor)
        ctx.fill(CGRect(x: winRect.maxX - px * 22, y: winRect.maxY - px * 15, width: px * 5, height: px * 5))
        ctx.setFillColor(theme.skyTop.cgColor)
        ctx.fill(CGRect(x: winRect.maxX - px * 20, y: winRect.maxY - px * 14, width: px * 4, height: px * 4))

        // Back skyline silhouettes
        let backHeights: [CGFloat] = [26, 38, 22, 44, 30, 36, 48, 28, 34, 42, 25, 32]
        let bWidth = winRect.width / CGFloat(backHeights.count)
        for (i, bh) in backHeights.enumerated() {
            let bx = winRect.minX + CGFloat(i) * bWidth
            let rectB = CGRect(x: bx, y: winRect.minY, width: bWidth + 1, height: bh * px)
            ctx.setFillColor(theme.cityBack.cgColor)
            ctx.fill(rectB)
        }

        // Front skyline with lit pixel windows + neon signs
        let frontHeights: [CGFloat] = [18, 30, 16, 35, 24, 28, 19, 32, 22, 27]
        let fWidth = winRect.width / CGFloat(frontHeights.count)
        for (i, fh) in frontHeights.enumerated() {
            let fx = winRect.minX + CGFloat(i) * fWidth
            let bRect = CGRect(x: fx, y: winRect.minY, width: fWidth + 1, height: fh * px)
            ctx.setFillColor(theme.cityFront.cgColor)
            ctx.fill(bRect)

            let cols = max(2, Int(fWidth / (px * 3)))
            let rows = max(2, Int((fh * px) / (px * 4)))
            for r in 1..<rows {
                for c in 0..<cols {
                    let seed = (i * 31 + r * 17 + c * 13) % 11
                    if seed < 4 {
                        let flicker = seed == 0 ? (0.45 + 0.55 * abs(sin(elapsed * 1.4 + Double(i + r)))) : 0.85
                        let col = (seed % 2 == 0) ? theme.neonA : theme.neonB
                        ctx.setFillColor(col.withAlphaComponent(0.75 * flicker).cgColor)
                        ctx.fill(CGRect(
                            x: fx + px * 1.5 + CGFloat(c) * px * 2.8,
                            y: winRect.minY + CGFloat(r) * px * 3.5,
                            width: px * 1.4,
                            height: px * 1.6
                        ))
                    }
                }
            }
        }

        // Elevated pixel viaduct & passing train
        let railY = winRect.minY + px * 11
        ctx.setFillColor(NSColor.hex(0x070A12).cgColor)
        ctx.fill(CGRect(x: winRect.minX, y: railY, width: winRect.width, height: px * 2.2))

        if showPixelTrain {
            let span = winRect.width + px * 42
            let trainX = winRect.minX + CGFloat((elapsed * 26.0).truncatingRemainder(dividingBy: Double(span))) - px * 38
            for car in 0..<4 {
                let cx = trainX + CGFloat(car) * px * 9.2
                ctx.setFillColor(NSColor.hex(0x283247).cgColor)
                ctx.fill(CGRect(x: cx, y: railY + px * 2.2, width: px * 8.4, height: px * 3.4))
                ctx.setFillColor(theme.lampWarm.withAlphaComponent(0.9).cgColor)
                for w in 0..<3 {
                    ctx.fill(CGRect(x: cx + px * (1.0 + CGFloat(w) * 2.4), y: railY + px * 3.2, width: px * 1.5, height: px * 1.4))
                }
            }
        }

        // Slanted pixel rain streaks
        ctx.setStrokeColor(theme.rain.withAlphaComponent(0.32).cgColor)
        ctx.setLineWidth(max(1.0, px * 0.42))
        for drop in 0..<55 {
            let rx = ((drop * 47 + 13) % 100)
            let speed = 34.0 + Double((drop % 4) * 9)
            let fall = (elapsed * speed + Double(drop * 19)).truncatingRemainder(dividingBy: Double(winRect.height + px * 12))
            let x0 = winRect.minX + CGFloat(rx) / 100.0 * winRect.width
            let y0 = winRect.maxY - CGFloat(fall)
            ctx.move(to: CGPoint(x: x0, y: y0))
            ctx.addLine(to: CGPoint(x: x0 - px * 1.2, y: y0 - px * 4.5))
        }
        ctx.strokePath()

        ctx.restoreGState()

        // Window frame & mullions
        let frameThick = px * 2.6
        ctx.setStrokeColor(theme.roomTrim.cgColor)
        ctx.setLineWidth(frameThick)
        ctx.stroke(winRect.insetBy(dx: -frameThick / 2, dy: -frameThick / 2))

        // Vertical window divider
        ctx.setFillColor(theme.roomTrim.cgColor)
        ctx.fill(CGRect(x: winRect.midX - px * 1.0, y: winRect.minY, width: px * 2.0, height: winRect.height))
        ctx.fill(CGRect(x: winRect.minX, y: winRect.minY + winRect.height * 0.62, width: winRect.width, height: px * 1.6))

        // Deep wooden windowsill
        let sillRect = CGRect(x: winRect.minX - px * 5, y: winRect.minY - px * 4.5, width: winRect.width + px * 10, height: px * 4.5)
        ctx.setFillColor(theme.roomTrim.blended(withFraction: 0.25, of: .white)?.cgColor ?? theme.roomTrim.cgColor)
        ctx.fill(sillRect)
        ctx.setFillColor(NSColor.black.withAlphaComponent(0.35).cgColor)
        ctx.fill(CGRect(x: sillRect.minX, y: sillRect.minY - px * 2.0, width: sillRect.width, height: px * 2.0))

        // Warm desk lamp on left windowsill
        let lampX = winRect.minX + px * 12
        let sillTop = sillRect.maxY
        AtelierDraw.drawRadialGlow(
            in: ctx,
            center: CGPoint(x: lampX + px * 2, y: sillTop + px * 12),
            radius: px * 26,
            innerColor: theme.lampWarm.withAlphaComponent(0.38),
            outerColor: theme.lampWarm.withAlphaComponent(0.0)
        )
        ctx.setFillColor(NSColor.hex(0x2F2928).cgColor)
        ctx.fill(CGRect(x: lampX, y: sillTop, width: px * 6, height: px * 1.5))
        ctx.fill(CGRect(x: lampX + px * 2.4, y: sillTop + px * 1.5, width: px * 1.2, height: px * 8))
        ctx.setFillColor(theme.lampWarm.cgColor)
        ctx.fill(CGRect(x: lampX - px * 1.5, y: sillTop + px * 9.5, width: px * 9, height: px * 4.5))

        // Sitting Pixel Cat on right windowsill
        let catX = winRect.maxX - px * 19
        ctx.setFillColor(theme.catBody.cgColor)
        ctx.fill(CGRect(x: catX, y: sillTop, width: px * 7, height: px * 6)) // body
        ctx.fill(CGRect(x: catX + px * 1, y: sillTop + px * 6, width: px * 5, height: px * 4.5)) // head
        ctx.fill(CGRect(x: catX + px * 1, y: sillTop + px * 10.5, width: px * 1.5, height: px * 2)) // left ear
        ctx.fill(CGRect(x: catX + px * 4.5, y: sillTop + px * 10.5, width: px * 1.5, height: px * 2)) // right ear
        // Gently swaying tail
        let tailOffset = CGFloat(sin(elapsed * 2.2)) * px * 1.5
        ctx.fill(CGRect(x: catX + px * 7, y: sillTop + px * 1.5, width: px * 3.5, height: px * 1.3))
        ctx.fill(CGRect(x: catX + px * 9.5 + tailOffset * 0.4, y: sillTop + px * 2.5, width: px * 1.4, height: px * 3.2))
        // Blinking cat eyes
        let blink = Int(elapsed * 1.2) % 9 == 0
        if !blink {
            ctx.setFillColor(theme.lampWarm.cgColor)
            ctx.fill(CGRect(x: catX + px * 1.8, y: sillTop + px * 8, width: px * 1.0, height: px * 1.0))
            ctx.fill(CGRect(x: catX + px * 4.2, y: sillTop + px * 8, width: px * 1.0, height: px * 1.0))
        }

        // Minimal windowsill digital clock
        if showDeskClock {
            let clockStr = Self.timeFormatter.string(from: now)
            let cRect = CGRect(x: bounds.midX - px * 11, y: sillTop, width: px * 22, height: px * 7.5)
            AtelierDraw.fillRoundedRect(in: ctx, rect: cRect, radius: px * 1.2, color: NSColor.hex(0x0D1017))
            AtelierDraw.strokeRoundedRect(in: ctx, rect: cRect, radius: px * 1.2, color: theme.neonB.withAlphaComponent(0.35), lineWidth: 1.2)
            AtelierDraw.drawCenteredString(
                clockStr,
                in: cRect,
                font: NSFont.monospacedDigitSystemFont(ofSize: px * 4.4, weight: .medium),
                color: theme.lampWarm
            )
        }
    }
}
