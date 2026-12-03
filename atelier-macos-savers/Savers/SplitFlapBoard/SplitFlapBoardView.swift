import Cocoa
import ScreenSaver

private struct FlapTheme {
    let boardBg: NSColor
    let frameBg: NSColor
    let tileTop: NSColor
    let tileBot: NSColor
    let text: NSColor
    let accentText: NSColor
    let accentTile: NSColor
    let hinge: NSColor

    static func resolve(_ id: String) -> FlapTheme {
        switch id {
        case "swiss_rail":
            return FlapTheme(
                boardBg: .hex(0x0B1526), frameBg: .hex(0x14243D),
                tileTop: .hex(0x162945), tileBot: .hex(0x112138),
                text: .hex(0xF5F7FA), accentText: .hex(0xFFFFFF),
                accentTile: .hex(0xD62828), hinge: .hex(0x070E1A)
            )
        case "vintage_ivory":
            return FlapTheme(
                boardBg: .hex(0xCFC9BC), frameBg: .hex(0xDDD7CA),
                tileTop: .hex(0xF7F3EA), tileBot: .hex(0xEAE4D7),
                text: .hex(0x1E1D1B), accentText: .hex(0xFFFDF8),
                accentTile: .hex(0xC94C2B), hinge: .hex(0xBDB5A5)
            )
        case "amber_terminal":
            return FlapTheme(
                boardBg: .hex(0x0B0907), frameBg: .hex(0x16120E),
                tileTop: .hex(0x211A14), tileBot: .hex(0x18130E),
                text: .hex(0xFFB338), accentText: .hex(0x1A1105),
                accentTile: .hex(0xFFB338), hinge: .hex(0x080604)
            )
        default: // solari_black
            return FlapTheme(
                boardBg: .hex(0x0B0C0F), frameBg: .hex(0x14161B),
                tileTop: .hex(0x20232B), tileBot: .hex(0x191B22),
                text: .hex(0xF5F6F8), accentText: .hex(0x111214),
                accentTile: .hex(0xFFD028), hinge: .hex(0x090A0C)
            )
        }
    }
}

@objc(SplitFlapBoardView)
public final class SplitFlapBoardView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.splitflapboard"
    private var optionsController: AtelierOptionsController?

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "EEE dd MMM"
        return df
    }()

    private var themeID: String = "solari_black"
    private var showSeconds: Bool = true
    private var waveFlip: Bool = true
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    private let alphabet = Array(" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:.-/")

    private let boards: [[String]] = [
        [
            "TOKYO HND      ON TIME",
            "ZURICH ZRH     BOARDNG",
            "CUPERTINO      1984-01",
            "KYOTO          AUTUMN ",
            "STAY HUNGRY    FOOLISH"
        ],
        [
            "LONDON LHR     GATE 04",
            "SAN FRANCISCO  ON TIME",
            "PARIS CDG      18:45  ",
            "REYKJAVIK      AURORA ",
            "TIME FLIES     KEEP ON"
        ],
        [
            "NEW YORK JFK   ON TIME",
            "SINGAPORE      TERMINL",
            "MILAN MXP      DESIGN ",
            "BERLIN BER     BAUHAUS",
            "GOOD EVENING   TRAVELR"
        ]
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
        themeID = d?.string(forKey: "theme") ?? "solari_black"
        showSeconds = d?.object(forKey: "showSeconds") != nil ? (d?.bool(forKey: "showSeconds") ?? true) : true
        waveFlip = d?.object(forKey: "waveFlip") != nil ? (d?.bool(forKey: "waveFlip") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "SplitFlapBoard Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("solari_black", "Solari Charcoal (经典机场炭黑)"),
                    AtelierOptionItem("swiss_rail", "Swiss Railway Navy (瑞士铁路深蓝)"),
                    AtelierOptionItem("vintage_ivory", "Vintage Station Ivory (复古车站米白)"),
                    AtelierOptionItem("amber_terminal", "Amber Departure (琥珀航站楼)")
                ],
                defaultTheme: "solari_black",
                toggleATitle: "Show Seconds Counter / 显示秒数翻牌格",
                toggleAKey: "showSeconds",
                toggleADefault: true,
                toggleBTitle: "Solari Wave Cascade / 波浪式机械翻牌动效",
                toggleBKey: "waveFlip",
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

    private func pad(_ str: String, width: Int) -> [Character] {
        let chars = Array(str.uppercased())
        if chars.count >= width {
            return Array(chars.prefix(width))
        }
        return chars + Array(repeating: Character(" "), count: width - chars.count)
    }

    private func drawFlapCell(
        in ctx: CGContext,
        rect: CGRect,
        char: Character,
        theme: FlapTheme,
        isAccent: Bool,
        flipProgress: CGFloat
    ) {
        let bgTop = isAccent ? theme.accentTile : theme.tileTop
        let bgBot = isAccent ? theme.accentTile.blended(withFraction: 0.14, of: .black) ?? theme.accentTile : theme.tileBot
        let fg = isAccent ? theme.accentText : theme.text

        let r = max(2.5, rect.width * 0.11)
        let halfH = rect.height * 0.5

        // Top half
        let topRect = CGRect(x: rect.minX, y: rect.midY, width: rect.width, height: halfH)
        AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: r, color: bgBot)
        ctx.saveGState()
        ctx.clip(to: topRect)
        AtelierDraw.fillRoundedRect(in: ctx, rect: rect, radius: r, color: bgTop)
        ctx.restoreGState()

        // Letter glyph clipped to tile
        let font = NSFont.monospacedSystemFont(ofSize: rect.height * 0.62, weight: .bold)
        if char != " " {
            AtelierDraw.drawCenteredString(String(char), in: rect.offsetBy(dx: 0, dy: -rect.height * 0.02), font: font, color: fg)
        }

        // Mechanical flip shadow overlay during active rotation
        if flipProgress > 0.01 && flipProgress < 0.99 {
            let flapH = halfH * abs(cos(flipProgress * .pi))
            let flapRect = flipProgress < 0.5
                ? CGRect(x: rect.minX, y: rect.midY, width: rect.width, height: flapH)
                : CGRect(x: rect.minX, y: rect.midY - flapH, width: rect.width, height: flapH)
            ctx.setFillColor(bgTop.withAlphaComponent(0.72).cgColor)
            ctx.fill(flapRect)
        }

        // Center horizontal split hinge gap
        let gapH = max(1.2, rect.height * 0.042)
        ctx.setFillColor(theme.hinge.cgColor)
        ctx.fill(CGRect(x: rect.minX, y: rect.midY - gapH / 2.0, width: rect.width, height: gapH))

        // Side hinge notches
        let pinW = max(1.5, rect.width * 0.07)
        let pinH = max(3.0, rect.height * 0.11)
        ctx.setFillColor(theme.hinge.cgColor)
        ctx.fill(CGRect(x: rect.minX, y: rect.midY - pinH / 2, width: pinW, height: pinH))
        ctx.fill(CGRect(x: rect.maxX - pinW, y: rect.midY - pinH / 2, width: pinW, height: pinH))
    }

    public override func draw(_ rect: NSRect) {
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let theme = FlapTheme.resolve(themeID)
        ctx.setFillColor(theme.boardBg.cgColor)
        ctx.fill(bounds)

        let now = Date()
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second], from: now)
        let elapsed = CACurrentMediaTime() - startTime

        let dateStr = Self.dateFormatter.string(from: now).uppercased()

        let timeStr = showSeconds
            ? String(format: "%02d:%02d:%02d", comps.hour ?? 0, comps.minute ?? 0, comps.second ?? 0)
            : String(format: "%02d:%02d", comps.hour ?? 0, comps.minute ?? 0)

        let cols = 22
        let cycle = 16.0
        let phaseTime = elapsed.truncatingRemainder(dividingBy: cycle)
        let boardIdx = Int(elapsed / cycle) % boards.count
        let prevIdx = (boardIdx + boards.count - 1) % boards.count

        let headerLine = showSeconds ? "\(dateStr)    \(timeStr)" : "\(dateStr)       \(timeStr)"
        var rowsData: [[Character]] = [
            pad(headerLine, width: cols),
            pad("DEPARTURES / SCHEDULE ", width: cols)
        ]
        for line in boards[boardIdx] {
            rowsData.append(pad(line, width: cols))
        }

        let prevRows: [[Character]] = [pad(headerLine, width: cols), pad("DEPARTURES / SCHEDULE ", width: cols)] + boards[prevIdx].map { pad($0, width: cols) }

        let rowCount = rowsData.count
        let availW = bounds.width * 0.86
        let availH = bounds.height * 0.78
        let gapX = max(3.0, availW * 0.006)
        let gapY = max(6.0, availH * 0.024)
        let cellW = min((availW - gapX * CGFloat(cols - 1)) / CGFloat(cols), (availH - gapY * CGFloat(rowCount - 1)) / (CGFloat(rowCount) * 1.48))
        let cellH = cellW * 1.46

        let gridW = CGFloat(cols) * cellW + CGFloat(cols - 1) * gapX
        let gridH = CGFloat(rowCount) * cellH + CGFloat(rowCount - 1) * gapY

        let boardPadX = cellW * 0.65
        let boardPadY = cellW * 0.55
        let frameRect = CGRect(
            x: bounds.midX - gridW / 2 - boardPadX,
            y: bounds.midY - gridH / 2 - boardPadY,
            width: gridW + boardPadX * 2,
            height: gridH + boardPadY * 2
        )
        AtelierDraw.fillRoundedRect(in: ctx, rect: frameRect, radius: 14, color: theme.frameBg)
        AtelierDraw.strokeRoundedRect(in: ctx, rect: frameRect, radius: 14, color: NSColor.white.withAlphaComponent(0.08), lineWidth: 1.5)

        let startX = bounds.midX - gridW / 2
        let topY = bounds.midY + gridH / 2 - cellH

        for r in 0..<rowCount {
            let y = topY - CGFloat(r) * (cellH + gapY)
            for c in 0..<cols {
                let x = startX + CGFloat(c) * (cellW + gapX)
                let cellRect = CGRect(x: x, y: y, width: cellW, height: cellH)
                let targetChar = rowsData[r][c]
                var displayChar = targetChar
                var flipProg: CGFloat = 0

                if waveFlip && r >= 2 && phaseTime < 2.2 {
                    let delay = Double(r - 2) * 0.14 + Double(c) * 0.032
                    let localT = phaseTime - delay
                    if localT < 0 {
                        displayChar = prevRows[r][c]
                    } else if localT < 0.48 {
                        let step = Int(localT / 0.09)
                        let idx = (alphabet.firstIndex(of: targetChar) ?? 0) + step + 1
                        displayChar = alphabet[idx % alphabet.count]
                        flipProg = CGFloat((localT.truncatingRemainder(dividingBy: 0.12)) / 0.12)
                    }
                }

                let isTimeHighlight = (r == 0 && c >= cols - timeStr.count)
                let isGateHighlight = (r >= 2 && r <= 5 && c >= 15 && targetChar != " ")
                drawFlapCell(
                    in: ctx,
                    rect: cellRect,
                    char: displayChar,
                    theme: theme,
                    isAccent: isTimeHighlight || isGateHighlight,
                    flipProgress: flipProg
                )
            }
        }
    }
}
