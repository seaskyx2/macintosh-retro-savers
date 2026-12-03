import Cocoa
import ScreenSaver

private struct MacPalette {
    let bg: NSColor
    let fg: NSColor
    let accent: NSColor
    let crt: Bool

    static let spectrum: [MacPalette] = [
        MacPalette(bg: .hex(0x1649C9), fg: .hex(0xF5F8FF), accent: .hex(0x8AC4FF), crt: false),
        MacPalette(bg: .hex(0xEA5B26), fg: .hex(0xFFF6EB), accent: .hex(0xFFD06B), crt: false),
        MacPalette(bg: .hex(0x148765), fg: .hex(0xEDFCF6), accent: .hex(0x88F2C6), crt: false),
        MacPalette(bg: .hex(0xE8E7E1), fg: .hex(0x151517), accent: .hex(0x3B73E0), crt: false),
        MacPalette(bg: .hex(0x07130A), fg: .hex(0x4AF572), accent: .hex(0xB3FFC4), crt: true),
        MacPalette(bg: .hex(0x140D04), fg: .hex(0xFFB330), accent: .hex(0xFFE08C), crt: true)
    ]

    static func resolve(_ id: String, index: Int) -> MacPalette {
        switch id {
        case "platinum": return spectrum[3]
        case "cobalt": return spectrum[0]
        case "green_crt": return spectrum[4]
        case "amber_crt": return spectrum[5]
        default: return spectrum[index % spectrum.count]
        }
    }
}

@objc(MacintoshAtelierView)
public final class MacintoshAtelierView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.macintoshatelier"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "spectrum"
    private var showMenuClock: Bool = true
    private var elapsed: Double = 0
    private let sceneDuration: Double = 6.5

    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    private let sprites: [(String, [String])] = [
        ("HAPPY MAC", [
            "..############..",".#............#.",".#.##########.#.",".#.#........#.#.",
            ".#.#..#..#..#.#.",".#.#........#.#.",".#.#..#..#..#.#.",".#.#...##...#.#.",
            ".#.#........#.#.",".#.##########.#.",".#............#.",".#..###...##..#.",
            ".#............#.","..############..","...#........#...","..############.."
        ]),
        ("FLOPPY DISK", [
            ".#############..",".#..#######..##.",".#..#....##...#.",".#..#....##...#.",
            ".#..#....##...#.",".#..#######...#.",".#............#.",".#.##########.#.",
            ".#.#........#.#.",".#.#.######.#.#.",".#.#........#.#.",".#.#.######.#.#.",
            ".#.#........#.#.",".#.#........#.#.",".#.##########.#.",".##############."
        ]),
        ("COMMAND", [
            "..####....####..",".#....#..#....#.",".#....#..#....#.",".#....#..#....#.",
            "..#####..#####..","......#..#......","......#..#......","......#..#......",
            "......#..#......","......#..#......","......#..#......","..#####..#####..",
            ".#....#..#....#.",".#....#..#....#.",".#....#..#....#.","..####....####.."
        ]),
        ("SYSTEM BOMB", [
            "...........#.#..","..........#.#...",".........#...#..","........##......",
            ".......####.....","......######....","....##########..","...############.",
            "..#####..######.","..####....#####.","..####....#####.","..#####..######.",
            "...############.","....##########..",".....########...","......######...."
        ]),
        ("PIXEL PUP", [
            "................","....###.........","...#####........","..##.#.###......",
            "..########......","...#######..##..","....##########..","....####..####..",
            "....##..#.####..","....##########..","....##......##..","....##......##..",
            "...###.....###..","................","................","................"
        ])
    ]

    private let cursorRows = [
        "#...........","##..........","#o#.........","#oo#........",
        "#ooo#.......","#oooo#......","#ooooo#.....","#oooooo#....",
        "#ooooooo#...","#oooooooo#..","#ooooo#####.","#oo#oo#.....",
        "#o#.#oo#....","##..#oo#....",".....#oo#...","......##...."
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
        themeID = d?.string(forKey: "theme") ?? "spectrum"
        showMenuClock = d?.object(forKey: "showMenuClock") != nil ? (d?.bool(forKey: "showMenuClock") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "Macintosh 1984 Atelier Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("spectrum", "Spectrum Auto-Cycle (彩虹流转)"),
                    AtelierOptionItem("platinum", "Classic Platinum 1984 (经典灰白)"),
                    AtelierOptionItem("cobalt", "Sequoia Cobalt (红杉钴蓝)"),
                    AtelierOptionItem("green_crt", "Phosphor Green CRT (荧光绿 CRT)"),
                    AtelierOptionItem("amber_crt", "Amber Terminal CRT (琥珀终端 CRT)")
                ],
                defaultTheme: "spectrum",
                toggleATitle: "Show 1984 Menu Bar & Clock / 显示顶部复古菜单栏与时钟",
                toggleAKey: "showMenuClock",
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

    private func drawBitmap(_ rows: [String], in ctx: CGContext, origin: CGPoint, px: CGFloat, primary: NSColor, secondary: NSColor? = nil) {
        let h = rows.count
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() {
                if ch == "#" { ctx.setFillColor(primary.cgColor) }
                else if ch == "o", let s = secondary { ctx.setFillColor(s.cgColor) }
                else { continue }
                let x = origin.x + CGFloat(c) * px
                let y = origin.y + CGFloat(h - 1 - r) * px
                ctx.fill(CGRect(x: floor(x), y: floor(y), width: ceil(px), height: ceil(px)))
            }
        }
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.interpolationQuality = .none
        ctx.setShouldAntialias(false)

        let sceneIdx = Int(elapsed / sceneDuration)
        let localT = elapsed.truncatingRemainder(dividingBy: sceneDuration)
        let palette = MacPalette.resolve(themeID, index: sceneIdx)

        ctx.setFillColor(palette.bg.cgColor)
        ctx.fill(bounds)

        // Crisp subtle pixel matrix backdrop
        let gridStep = max(16, floor(min(bounds.width, bounds.height) / 30.0))
        ctx.setStrokeColor(palette.fg.withAlphaComponent(0.06).cgColor)
        ctx.setLineWidth(1)
        var gx: CGFloat = 0
        while gx < bounds.width { ctx.move(to: CGPoint(x: gx, y: 0)); ctx.addLine(to: CGPoint(x: gx, y: bounds.height)); gx += gridStep }
        var gy: CGFloat = 0
        while gy < bounds.height { ctx.move(to: CGPoint(x: 0, y: gy)); ctx.addLine(to: CGPoint(x: bounds.width, y: gy)); gy += gridStep }
        ctx.strokePath()

        // Optional authentic 1984 System 1 top menu bar
        let menuH: CGFloat = showMenuClock ? max(26, bounds.height * 0.042) : 0
        if showMenuClock {
            let mRect = CGRect(x: 0, y: bounds.height - menuH, width: bounds.width, height: menuH)
            ctx.setFillColor(palette.bg.cgColor)
            ctx.fill(mRect)
            ctx.setFillColor(palette.fg.cgColor)
            ctx.fill(CGRect(x: 0, y: mRect.minY, width: bounds.width, height: 2))

            let mFont = NSFont.monospacedSystemFont(ofSize: max(11, menuH * 0.48), weight: .bold)
            let leftStr = NSAttributedString(string: "   File   Edit   View   Special", attributes: [.font: mFont, .foregroundColor: palette.fg])
            leftStr.draw(at: NSPoint(x: 18, y: mRect.minY + (menuH - leftStr.size().height) / 2.0))

            let clockStr = NSAttributedString(string: timeFormatter.string(from: Date()), attributes: [.font: mFont, .foregroundColor: palette.fg])
            clockStr.draw(at: NSPoint(x: bounds.width - clockStr.size().width - 18, y: mRect.minY + (menuH - clockStr.size().height) / 2.0))
        }

        // Alternate between Oversized Susan-Kare Icon Stage & 1984 Striped Finder Window Stage
        let isWindowStage = (sceneIdx % 3 == 2)
        let usableH = bounds.height - menuH
        let enter = AtelierMath.easeOutCubic(localT / 0.8)

        if !isWindowStage {
            let (name, rows) = sprites[sceneIdx % sprites.count]
            let px = max(4, floor((min(bounds.width, usableH) * 0.54) / 16.0))
            let sw = 16.0 * px
            let tx = (bounds.width - sw) / 2.0
            let ty = (usableH - sw) / 2.0 + px * 0.5
            let sx = tx + (sceneIdx % 2 == 0 ? bounds.width * 0.38 : -bounds.width * 0.38)
            let cx = sx + (tx - sx) * CGFloat(enter)
            let cy = ty + CGFloat(sin(elapsed * 2.1)) * px * 0.3

            drawBitmap(rows, in: ctx, origin: CGPoint(x: cx + px, y: cy - px), px: px, primary: palette.fg.withAlphaComponent(0.18))
            drawBitmap(rows, in: ctx, origin: CGPoint(x: cx, y: cy), px: px, primary: palette.fg)

            let capFont = NSFont.monospacedSystemFont(ofSize: max(12, px * 1.15), weight: .bold)
            AtelierDraw.drawCenteredString(
                name,
                in: CGRect(x: 0, y: max(16, cy - px * 2.5), width: bounds.width, height: px * 2.0),
                font: capFont,
                color: palette.fg.withAlphaComponent(0.78),
                kern: 4.0
            )
        } else {
            // Classic 1984 Pinstriped Finder Window with "hello." reveal
            let winW = min(bounds.width * 0.62, 620)
            let winH = min(usableH * 0.54, 340)
            let wx = (bounds.width - winW) / 2.0
            let wy = (usableH - winH) / 2.0 - CGFloat((1.0 - enter) * 40.0)
            let wRect = CGRect(x: wx, y: wy, width: winW, height: winH)

            ctx.setFillColor(palette.fg.withAlphaComponent(0.32).cgColor)
            ctx.fill(wRect.offsetBy(dx: 8, dy: -8))
            ctx.setFillColor(palette.bg.cgColor)
            ctx.fill(wRect)
            ctx.setStrokeColor(palette.fg.cgColor)
            ctx.setLineWidth(3)
            ctx.stroke(wRect)

            let tbH: CGFloat = 32
            let tbY = wRect.maxY - tbH
            ctx.setFillColor(palette.fg.cgColor)
            ctx.fill(CGRect(x: wRect.minX, y: tbY, width: wRect.width, height: 2))
            var sy = tbY + 6
            while sy < wRect.maxY - 5 {
                ctx.fill(CGRect(x: wRect.minX + 10, y: sy, width: wRect.width - 20, height: 2))
                sy += 5
            }

            let titleFont = NSFont.monospacedSystemFont(ofSize: 13, weight: .bold)
            let tBg = CGRect(x: wRect.midX - 85, y: tbY + 4, width: 170, height: tbH - 8)
            ctx.setFillColor(palette.bg.cgColor)
            ctx.fill(tBg)
            AtelierDraw.drawCenteredString("MACINTOSH 1984", in: tBg, font: titleFont, color: palette.fg)

            let hello = "hello."
            let chars = max(1, Int(ceil(Double(hello.count) * min(1.0, localT / 1.8))))
            let shown = String(hello.prefix(chars))
            let hFont = NSFont.systemFont(ofSize: min(winW * 0.20, 96), weight: .bold)
            AtelierDraw.drawCenteredString(
                shown,
                in: CGRect(x: wRect.minX, y: wRect.minY + 24, width: wRect.width, height: wRect.height - tbH - 24),
                font: hFont,
                color: palette.fg
            )
        }

        // Gliding 1-bit arrow cursor
        let cPx = max(2, floor(min(bounds.width, bounds.height) / 150.0))
        let cx = bounds.midX + CGFloat(cos(elapsed * 0.7)) * bounds.width * 0.28
        let cy = usableH * 0.5 + CGFloat(sin(elapsed * 0.55)) * usableH * 0.24
        drawBitmap(cursorRows, in: ctx, origin: CGPoint(x: cx, y: cy), px: cPx, primary: palette.fg, secondary: palette.bg)

        if palette.crt {
            AtelierDraw.drawScanlines(in: ctx, rect: bounds, alpha: 0.24)
        }
    }
}
