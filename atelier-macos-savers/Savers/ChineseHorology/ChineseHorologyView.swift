import Cocoa
import ScreenSaver

private struct HorologyTheme {
    let bg: NSColor
    let ring: NSColor
    let textDim: NSColor
    let textLit: NSColor
    let accent: NSColor
    let moonLit: NSColor
    let moonDark: NSColor

    static func resolve(_ id: String) -> HorologyTheme {
        switch id {
        case "xuanzhi":
            return HorologyTheme(
                bg: .hex(0xF2EDE2), ring: .hex(0xC9BFAD),
                textDim: .hex(0x9A9080), textLit: .hex(0x1E293B),
                accent: .hex(0xB83B2A), moonLit: .hex(0x1E293B), moonDark: .hex(0xDED7C8)
            )
        case "tianqing":
            return HorologyTheme(
                bg: .hex(0x132226), ring: .hex(0x2D4B52),
                textDim: .hex(0x5E7E85), textLit: .hex(0xD8ECEB),
                accent: .hex(0xE8B86D), moonLit: .hex(0xD8ECEB), moonDark: .hex(0x1C3238)
            )
        case "zhusha":
            return HorologyTheme(
                bg: .hex(0x240D0C), ring: .hex(0x572622),
                textDim: .hex(0x8C524A), textLit: .hex(0xF7E8D0),
                accent: .hex(0xF2C063), moonLit: .hex(0xF7E8D0), moonDark: .hex(0x3B1816)
            )
        default: // xuanmo
            return HorologyTheme(
                bg: .hex(0x0B0C10), ring: .hex(0x262933),
                textDim: .hex(0x525766), textLit: .hex(0xF5D593),
                accent: .hex(0xD94E3B), moonLit: .hex(0xF2E6C9), moonDark: .hex(0x181A22)
            )
        }
    }
}

@objc(ChineseHorologyView)
public final class ChineseHorologyView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.chinesehorology"
    private var optionsController: AtelierOptionsController?

    private static let gregorianCalendar = Calendar(identifier: .gregorian)
    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "HH:mm:ss  ·  yyyy.MM.dd"
        return df
    }()

    private var themeID: String = "xuanmo"
    private var showSolarTerms: Bool = true
    private var showDigitalTime: Bool = true

    private let branches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    private let solarTerms = [
        "冬至", "小寒", "大寒", "立春", "雨水", "惊蛰",
        "春分", "清明", "谷雨", "立夏", "小满", "芒种",
        "夏至", "小暑", "大暑", "立秋", "处暑", "白露",
        "秋分", "寒露", "霜降", "立冬", "小雪", "大雪"
    ]
    private let keNames = ["初刻", "二刻", "三刻", "四刻", "五刻", "六刻", "七刻", "八刻"]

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
        themeID = d?.string(forKey: "theme") ?? "xuanmo"
        showSolarTerms = d?.object(forKey: "showSolarTerms") != nil ? (d?.bool(forKey: "showSolarTerms") ?? true) : true
        showDigitalTime = d?.object(forKey: "showDigitalTime") != nil ? (d?.bool(forKey: "showDigitalTime") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "ChineseHorology Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("xuanmo", "玄墨暖金 (Xuanmo Gold)"),
                    AtelierOptionItem("xuanzhi", "宣纸青黛 (Xuanzhi Ink)"),
                    AtelierOptionItem("tianqing", "汝窑天青 (Ru Porcelain Celadon)"),
                    AtelierOptionItem("zhusha", "宫墙朱砂 (Vermilion Gold)")
                ],
                defaultTheme: "xuanmo",
                toggleATitle: "Show 24 Solar Terms Ring / 显示二十四节气外环",
                toggleAKey: "showSolarTerms",
                toggleADefault: true,
                toggleBTitle: "Show Gregorian Digital Time / 显示公历数字时间",
                toggleBKey: "showDigitalTime",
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

    private func currentSolarTermIndex(for date: Date) -> Int {
        // Compute 15-degree solar longitude steps in Gregorian calendar starting around Dec 21 (冬至)
        let cal = Self.gregorianCalendar
        let dayOfYear = cal.ordinality(of: .day, in: .year, for: date) ?? 1
        let daysInYear = cal.range(of: .day, in: .year, for: date)?.count ?? 365
        let shifted = (dayOfYear + 10) % daysInYear
        return min(23, max(0, Int(Double(shifted) / Double(daysInYear) * 24.0)))
    }

    private func lunarPhaseFraction(for date: Date) -> Double {
        // Synodic month reference: Jan 6, 2000 18:14 UTC (~new moon)
        let ref = Date(timeIntervalSince1970: 947182440.0)
        let synodic = 29.53058867 * 86400.0
        let diff = date.timeIntervalSince(ref).truncatingRemainder(dividingBy: synodic)
        let norm = diff < 0 ? diff + synodic : diff
        return norm / synodic
    }

    private func serifFont(size: CGFloat, weight: NSFont.Weight) -> NSFont {
        return NSFont(name: "Songti SC", size: size)
            ?? NSFont(name: "STSong", size: size)
            ?? NSFont.systemFont(ofSize: size, weight: weight)
    }

    public override func draw(_ rect: NSRect) {
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let theme = HorologyTheme.resolve(themeID)
        ctx.setFillColor(theme.bg.cgColor)
        ctx.fill(bounds)

        let center = CGPoint(x: bounds.midX, y: bounds.midY + bounds.height * 0.03)
        let radius = min(bounds.width, bounds.height) * 0.37

        // Concentric astrolabe rings
        let rings: [CGFloat] = showSolarTerms ? [1.04, 0.84, 0.62, 0.36] : [0.88, 0.62, 0.36]
        for (idx, factor) in rings.enumerated() {
            let r = radius * factor
            ctx.setStrokeColor(theme.ring.withAlphaComponent(idx == 0 ? 0.85 : 0.55).cgColor)
            ctx.setLineWidth(idx == 0 ? 1.5 : 1.0)
            ctx.strokeEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        }

        let now = Date()
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second, .nanosecond], from: now)
        let hour = comps.hour ?? 0
        let minute = comps.minute ?? 0
        let second = Double(comps.second ?? 0) + Double(comps.nanosecond ?? 0) / 1_000_000_000.0

        // Current Shichen (each 2 hours; 子时 starts at 23:00)
        let shiftedMinutes = ((hour * 60 + minute) + 60) % (24 * 60)
        let branchIndex = (shiftedMinutes / 120) % 12
        let keIndex = min(7, (shiftedMinutes % 120) / 15)
        let activeSolarIndex = currentSolarTermIndex(for: now)

        // Outer 24 Solar Terms ring
        if showSolarTerms {
            let termFont = serifFont(size: max(4.5, radius * 0.056), weight: .regular)
            let termR = radius * 0.94
            for (i, term) in solarTerms.enumerated() {
                let ang = CGFloat.pi / 2.0 - CGFloat(i) * (CGFloat.pi * 2.0 / 24.0)
                let pt = CGPoint(x: center.x + cos(ang) * termR, y: center.y + sin(ang) * termR)
                let isActive = (i == activeSolarIndex)
                AtelierDraw.drawCenteredString(
                    term,
                    in: CGRect(x: pt.x - 28, y: pt.y - 14, width: 56, height: 28),
                    font: termFont,
                    color: isActive ? theme.accent : theme.textDim
                )

                // Subtle tick between terms
                let tickAng = ang + (CGFloat.pi / 24.0)
                ctx.setStrokeColor(theme.ring.withAlphaComponent(0.6).cgColor)
                ctx.setLineWidth(1.0)
                ctx.move(to: CGPoint(x: center.x + cos(tickAng) * radius * 0.84, y: center.y + sin(tickAng) * radius * 0.84))
                ctx.addLine(to: CGPoint(x: center.x + cos(tickAng) * radius * 0.87, y: center.y + sin(tickAng) * radius * 0.87))
                ctx.strokePath()
            }
        }

        // Inner 12 Earthly Branches (十二时辰)
        let branchFont = serifFont(size: max(6.5, radius * 0.115), weight: .semibold)
        let branchR = radius * 0.73
        for (i, ch) in branches.enumerated() {
            let ang = CGFloat.pi / 2.0 - CGFloat(i) * (CGFloat.pi * 2.0 / 12.0)
            let pt = CGPoint(x: center.x + cos(ang) * branchR, y: center.y + sin(ang) * branchR)
            let isActive = (i == branchIndex)
            if isActive {
                AtelierDraw.drawRadialGlow(
                    in: ctx,
                    center: pt,
                    radius: radius * 0.16,
                    innerColor: theme.accent.withAlphaComponent(0.28),
                    outerColor: theme.accent.withAlphaComponent(0.0)
                )
            }
            AtelierDraw.drawCenteredString(
                ch,
                in: CGRect(x: pt.x - 30, y: pt.y - 24, width: 60, height: 48),
                font: branchFont,
                color: isActive ? theme.textLit : theme.textDim
            )
        }

        // 96 precision ticks (8 Ke per Shichen)
        for k in 0..<96 {
            let ang = CGFloat.pi / 2.0 - CGFloat(k) * (CGFloat.pi * 2.0 / 96.0)
            let isMajor = (k % 8 == 0)
            let rOut = radius * 0.62
            let rIn = radius * (isMajor ? 0.56 : 0.59)
            ctx.setStrokeColor((isMajor ? theme.textLit.withAlphaComponent(0.65) : theme.ring).cgColor)
            ctx.setLineWidth(isMajor ? 1.5 : 0.8)
            ctx.move(to: CGPoint(x: center.x + cos(ang) * rIn, y: center.y + sin(ang) * rIn))
            ctx.addLine(to: CGPoint(x: center.x + cos(ang) * rOut, y: center.y + sin(ang) * rOut))
            ctx.strokePath()
        }

        // Center live lunar phase disc (exact waxing/waning geometry: 0=new, 0.25=first quarter, 0.5=full, 0.75=last quarter)
        let moonR = radius * 0.16
        let phase = lunarPhaseFraction(for: now)
        let moonRect = CGRect(x: center.x - moonR, y: center.y - moonR, width: moonR * 2, height: moonR * 2)
        ctx.setFillColor(theme.moonDark.cgColor)
        ctx.fillEllipse(in: moonRect)

        ctx.saveGState()
        ctx.addEllipse(in: moonRect)
        ctx.clip()
        let cosPhase = cos(phase * Double.pi * 2.0)
        let litHalfRect = phase < 0.5
            ? CGRect(x: center.x, y: center.y - moonR, width: moonR, height: moonR * 2)
            : CGRect(x: center.x - moonR, y: center.y - moonR, width: moonR, height: moonR * 2)
        ctx.setFillColor(theme.moonLit.withAlphaComponent(0.92).cgColor)
        ctx.fill(litHalfRect)

        let terminatorHalfW = CGFloat(abs(cosPhase)) * moonR
        if terminatorHalfW > 0.25 {
            let termRect = CGRect(x: center.x - terminatorHalfW, y: center.y - moonR, width: terminatorHalfW * 2, height: moonR * 2)
            let fillTermWithLit = cosPhase < 0
            ctx.setFillColor((fillTermWithLit ? theme.moonLit.withAlphaComponent(0.92) : theme.moonDark).cgColor)
            ctx.fillEllipse(in: termRect)
        }
        ctx.restoreGState()

        // 24-hour Shichen hand
        let dayFrac = (Double(shiftedMinutes) + second / 60.0) / (24.0 * 60.0)
        let handAng = CGFloat.pi / 2.0 - CGFloat(dayFrac) * CGFloat.pi * 2.0
        ctx.setStrokeColor(theme.accent.cgColor)
        ctx.setLineWidth(max(2.0, radius * 0.015))
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: center.x + cos(handAng) * radius * 0.22, y: center.y + sin(handAng) * radius * 0.22))
        ctx.addLine(to: CGPoint(x: center.x + cos(handAng) * radius * 0.56, y: center.y + sin(handAng) * radius * 0.56))
        ctx.strokePath()

        // Sweep second dot along inner circle
        let secAng = CGFloat.pi / 2.0 - CGFloat(second / 60.0) * CGFloat.pi * 2.0
        let secPt = CGPoint(x: center.x + cos(secAng) * radius * 0.36, y: center.y + sin(secAng) * radius * 0.36)
        ctx.setFillColor(theme.accent.cgColor)
        ctx.fillEllipse(in: CGRect(x: secPt.x - 3.5, y: secPt.y - 3.5, width: 7, height: 7))

        // Bottom poetic caption + seal (adaptive for compact preview panes)
        let shichenLabel = "\(branches[branchIndex])时 · \(keNames[keIndex]) · \(solarTerms[activeSolarIndex])"
        let mainFontSize = max(7.0, radius * 0.095)
        let subFontSize = max(5.5, radius * 0.055)
        let capY = max(bounds.minY + (showDigitalTime ? mainFontSize * 1.6 : 4.0), center.y - radius * (showSolarTerms ? 1.24 : 1.08))
        AtelierDraw.drawCenteredString(
            shichenLabel,
            in: CGRect(x: bounds.midX - 240, y: capY, width: 480, height: max(14, mainFontSize * 1.4)),
            font: serifFont(size: mainFontSize, weight: .medium),
            color: theme.textLit,
            kern: min(3.0, radius * 0.015)
        )

        if showDigitalTime {
            AtelierDraw.drawCenteredString(
                Self.dateFormatter.string(from: now),
                in: CGRect(x: bounds.midX - 200, y: max(bounds.minY + 2.0, capY - max(12, mainFontSize * 1.15)), width: 400, height: max(10, subFontSize * 1.4)),
                font: NSFont.monospacedDigitSystemFont(ofSize: subFontSize, weight: .regular),
                color: theme.textDim,
                kern: min(2.0, radius * 0.01)
            )
        }
    }
}
