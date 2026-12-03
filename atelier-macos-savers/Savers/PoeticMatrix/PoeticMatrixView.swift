import Cocoa
import ScreenSaver

@objc(PoeticMatrixView)
public final class PoeticMatrixView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.poeticmatrix"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "zh_ink"
    private var showMinuteDots: Bool = true
    private var elapsed: Double = 0

    // 8x10 Chinese Poetic Time Matrix
    private let zhGrid: [[String]] = [
        ["现","在","时","刻","清","晨","上","午","中","午"],
        ["下","午","傍","晚","深","夜","凌","晨","正","好"],
        ["十","一","二","三","四","五","六","七","八","九"],
        ["十","二","点","整","过","差","一","刻","半","分"],
        ["零","五","十","二","十","三","十","四","十","五"],
        ["十","五","分","钟","光","阴","如","水","静","候"],
        ["岁","月","流","转","此","刻","当","下","星","辰"],
        ["春","风","秋","月","山","河","远","阔","安","然"]
    ]

    // 10x11 Classic English Word Clock Matrix
    private let enGrid: [[String]] = [
        ["I","T","L","I","S","A","S","T","I","M","E"],
        ["A","C","Q","U","A","R","T","E","R","D","C"],
        ["T","W","E","N","T","Y","F","I","V","E","X"],
        ["H","A","L","F","B","T","E","N","F","T","O"],
        ["P","A","S","T","E","R","U","N","I","N","E"],
        ["O","N","E","S","I","X","T","H","R","E","E"],
        ["F","O","U","R","F","I","V","E","T","W","O"],
        ["E","I","G","H","T","E","L","E","V","E","N"],
        ["S","E","V","E","N","T","W","E","L","V","E"],
        ["T","E","N","S","E","O","C","L","O","C","K"]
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
        themeID = d?.string(forKey: "theme") ?? "zh_ink"
        showMinuteDots = d?.object(forKey: "showMinuteDots") != nil ? (d?.bool(forKey: "showMinuteDots") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "PoeticMatrix Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("zh_ink", "中文雅致 · 墨玉暖金 (Chinese Ink & Gold)"),
                    AtelierOptionItem("zh_porcelain", "中文雅致 · 宣纸青黛 (Chinese Porcelain)"),
                    AtelierOptionItem("en_obsidian", "English Matrix · Obsidian Glow"),
                    AtelierOptionItem("en_emerald", "English Matrix · Emerald Glass")
                ],
                defaultTheme: "zh_ink",
                toggleATitle: "Show Corner Exact-Minute Dots / 显示四角精确分钟微光点",
                toggleAKey: "showMinuteDots",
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

    private func activeChineseCells(hour: Int, minute: Int) -> Set<String> {
        var set = Set<String>()
        func add(_ r: Int, _ cols: [Int]) {
            for c in cols { set.insert("\(r),\(c)") }
        }
        // "现在时刻"
        add(0, [0, 1, 2, 3])
        // Period of day
        if hour < 5 { add(1, [6, 7]) }           // 凌晨
        else if hour < 8 { add(0, [4, 5]) }      // 清晨
        else if hour < 11 { add(0, [6, 7]) }     // 上午
        else if hour < 13 { add(0, [8, 9]) }     // 中午
        else if hour < 17 { add(1, [0, 1]) }     // 下午
        else if hour < 20 { add(1, [2, 3]) }     // 傍晚
        else { add(1, [4, 5]) }                  // 深夜

        // Hour 1..12
        let h12 = (hour % 12 == 0) ? 12 : (hour % 12)
        switch h12 {
        case 1: add(2, [1])
        case 2: add(2, [2])
        case 3: add(2, [3])
        case 4: add(2, [4])
        case 5: add(2, [5])
        case 6: add(2, [6])
        case 7: add(2, [7])
        case 8: add(2, [8])
        case 9: add(2, [9])
        case 10: add(2, [0])
        case 11: add(2, [0, 1])
        case 12: add(3, [0, 1])
        default: break
        }
        // "点"
        add(3, [2])

        let bucket = (minute / 5) * 5
        switch bucket {
        case 0: add(3, [3])                        // 整
        case 5: add(4, [0, 1]); add(5, [2])        // 零五分
        case 10: add(4, [2]); add(5, [2])          // 十分
        case 15: add(3, [6, 7])                    // 一刻
        case 20: add(4, [3, 4]); add(5, [2])       // 二十分
        case 25: add(4, [3, 4]); add(5, [1, 2])    // 二十五分
        case 30: add(3, [8])                       // 半
        case 35: add(4, [5, 6]); add(5, [1, 2])    // 三十五分
        case 40: add(4, [7, 8]); add(5, [2])       // 四十分
        case 45: add(4, [7, 8, 9]); add(5, [2])    // 四十五分
        case 50: add(4, [9]); add(5, [0, 2])       // 五十分
        case 55: add(4, [9]); add(5, [0, 1, 2])    // 五十五分
        default: break
        }
        return set
    }

    private func activeEnglishCells(hour: Int, minute: Int) -> Set<String> {
        var set = Set<String>()
        func add(_ r: Int, _ range: ClosedRange<Int>) {
            for c in range { set.insert("\(r),\(c)") }
        }
        add(0, 0...1) // IT
        add(0, 3...4) // IS

        let bucket = (minute / 5) * 5
        var dispHour = hour % 12
        if bucket >= 35 { dispHour = (dispHour + 1) % 12 }
        if dispHour == 0 { dispHour = 12 }

        switch bucket {
        case 0: add(9, 5...10) // OCLOCK
        case 5: add(2, 6...9); add(4, 0...3) // FIVE PAST
        case 10: add(3, 5...7); add(4, 0...3) // TEN PAST
        case 15: add(1, 0...0); add(1, 2...8); add(4, 0...3) // A QUARTER PAST
        case 20: add(2, 0...5); add(4, 0...3) // TWENTY PAST
        case 25: add(2, 0...9); add(4, 0...3) // TWENTYFIVE PAST
        case 30: add(3, 0...3); add(4, 0...3) // HALF PAST
        case 35: add(2, 0...9); add(3, 9...10) // TWENTYFIVE TO
        case 40: add(2, 0...5); add(3, 9...10) // TWENTY TO
        case 45: add(1, 0...0); add(1, 2...8); add(3, 9...10) // A QUARTER TO
        case 50: add(3, 5...7); add(3, 9...10) // TEN TO
        case 55: add(2, 6...9); add(3, 9...10) // FIVE TO
        default: break
        }

        switch dispHour {
        case 1: add(5, 0...2)
        case 2: add(6, 8...10)
        case 3: add(5, 6...10)
        case 4: add(6, 0...3)
        case 5: add(6, 4...7)
        case 6: add(5, 3...5)
        case 7: add(8, 0...4)
        case 8: add(7, 0...4)
        case 9: add(4, 7...10)
        case 10: add(9, 0...2)
        case 11: add(7, 5...10)
        case 12: add(8, 5...10)
        default: break
        }
        return set
    }

    public override func draw(_ rect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let isZH = themeID.hasPrefix("zh_")

        let (bg, dim, lit, glow): (NSColor, NSColor, NSColor, NSColor)
        switch themeID {
        case "zh_porcelain":
            (bg, dim, lit, glow) = (.hex(0xF3EFE7), .hex(0xCFC9BD), .hex(0x1D3557), .hex(0x457B9D))
        case "en_emerald":
            (bg, dim, lit, glow) = (.hex(0x06120E), .hex(0x1D382E), .hex(0xA7F3D0), .hex(0x34D399))
        case "en_obsidian":
            (bg, dim, lit, glow) = (.hex(0x0A0B0E), .hex(0x282C36), .hex(0xF8FAFC), .hex(0x94A3B8))
        default: // zh_ink
            (bg, dim, lit, glow) = (.hex(0x0B0C10), .hex(0x262933), .hex(0xF6D38B), .hex(0xD9A441))
        }

        ctx.setFillColor(bg.cgColor)
        ctx.fill(bounds)

        let now = Date()
        let cal = Calendar.current
        let hour = cal.component(.hour, from: now)
        let minute = cal.component(.minute, from: now)

        let grid = isZH ? zhGrid : enGrid
        let active = isZH ? activeChineseCells(hour: hour, minute: minute) : activeEnglishCells(hour: hour, minute: minute)

        let rows = grid.count
        let cols = grid[0].count
        let boardSide = min(bounds.width * 0.78, bounds.height * 0.78)
        let cellW = boardSide / CGFloat(cols)
        let cellH = boardSide / CGFloat(rows)
        let startX = (bounds.width - cellW * CGFloat(cols)) / 2.0
        let startY = (bounds.height - cellH * CGFloat(rows)) / 2.0

        let fontSize = min(cellW, cellH) * (isZH ? 0.56 : 0.54)
        let dimFont = NSFont.systemFont(ofSize: fontSize, weight: .light)
        let litFont = NSFont.systemFont(ofSize: fontSize, weight: .semibold)

        for r in 0..<rows {
            for c in 0..<cols {
                let key = "\(r),\(c)"
                let isLit = active.contains(key)
                let cellRect = CGRect(
                    x: startX + CGFloat(c) * cellW,
                    y: startY + CGFloat(rows - 1 - r) * cellH,
                    width: cellW,
                    height: cellH
                )
                if isLit {
                    AtelierDraw.drawRadialGlow(
                        in: ctx,
                        center: CGPoint(x: cellRect.midX, y: cellRect.midY),
                        radius: max(cellW, cellH) * 0.75,
                        innerColor: glow.withAlphaComponent(0.24),
                        outerColor: glow.withAlphaComponent(0.0)
                    )
                }
                AtelierDraw.drawCenteredString(
                    grid[r][c],
                    in: cellRect,
                    font: isLit ? litFont : dimFont,
                    color: isLit ? lit : dim
                )
            }
        }

        // Exact minute remainder dots (1..4) in corners
        if showMinuteDots {
            let rem = minute % 5
            let dotR = max(3.5, boardSide * 0.008)
            let pad = boardSide * 0.07
            let corners = [
                CGPoint(x: startX - pad, y: startY + boardSide + pad * 0.4),
                CGPoint(x: startX + boardSide + pad, y: startY + boardSide + pad * 0.4),
                CGPoint(x: startX + boardSide + pad, y: startY - pad * 0.4),
                CGPoint(x: startX - pad, y: startY - pad * 0.4)
            ]
            for (idx, pt) in corners.enumerated() {
                let on = idx < rem
                ctx.setFillColor((on ? lit : dim.withAlphaComponent(0.35)).cgColor)
                ctx.fillEllipse(in: CGRect(x: pt.x - dotR, y: pt.y - dotR, width: dotR * 2, height: dotR * 2))
            }
        }
    }
}
