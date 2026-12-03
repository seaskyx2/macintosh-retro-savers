import Cocoa
import ScreenSaver

private struct VoxelBiome {
    let skyDayTop: NSColor
    let skyDayBot: NSColor
    let skySunsetTop: NSColor
    let skySunsetBot: NSColor
    let skyNightTop: NSColor
    let skyNightBot: NSColor
    let grassTop: NSColor
    let grassSide: NSColor
    let dirtMain: NSColor
    let dirtDark: NSColor
    let trunk: NSColor
    let trunkLight: NSColor
    let leavesA: NSColor
    let leavesB: NSColor
    let cabinWall: NSColor
    let cabinRoof: NSColor
    let cloud: NSColor
    let isNether: Bool

    static func resolve(_ id: String) -> VoxelBiome {
        switch id {
        case "cherry":
            return VoxelBiome(
                skyDayTop: .hex(0x4E8DF5), skyDayBot: .hex(0xB8DCFF),
                skySunsetTop: .hex(0x573E78), skySunsetBot: .hex(0xFF9888),
                skyNightTop: .hex(0x0D1126), skyNightBot: .hex(0x1E2647),
                grassTop: .hex(0x6BBF59), grassSide: .hex(0x529A44),
                dirtMain: .hex(0x7B5438), dirtDark: .hex(0x5F3F28),
                trunk: .hex(0x4D3236), trunkLight: .hex(0x6B464C),
                leavesA: .hex(0xF9A8D4), leavesB: .hex(0xF472B6),
                cabinWall: .hex(0xD8B498), cabinRoof: .hex(0x6E3B46),
                cloud: .hex(0xFFF5FA), isNether: false
            )
        case "snow":
            return VoxelBiome(
                skyDayTop: .hex(0x5B86B8), skyDayBot: .hex(0xCFE2F5),
                skySunsetTop: .hex(0x2B3A67), skySunsetBot: .hex(0xD9828D),
                skyNightTop: .hex(0x060C1A), skyNightBot: .hex(0x132642),
                grassTop: .hex(0xF2F7FB), grassSide: .hex(0xD6E4F0),
                dirtMain: .hex(0x6B5A4E), dirtDark: .hex(0x52443A),
                trunk: .hex(0x4E3829), trunkLight: .hex(0x634836),
                leavesA: .hex(0x2F5E4E), leavesB: .hex(0xDDECF7),
                cabinWall: .hex(0x9C7A54), cabinRoof: .hex(0xE8F1F8),
                cloud: .hex(0xF0F6FC), isNether: false
            )
        case "nether":
            return VoxelBiome(
                skyDayTop: .hex(0x240909), skyDayBot: .hex(0x5E1914),
                skySunsetTop: .hex(0x2A0A0A), skySunsetBot: .hex(0x6B1C14),
                skyNightTop: .hex(0x1D0606), skyNightBot: .hex(0x4F1410),
                grassTop: .hex(0x8C2323), grassSide: .hex(0x691A1A),
                dirtMain: .hex(0x451717), dirtDark: .hex(0x2F0E0E),
                trunk: .hex(0x3D1E32), trunkLight: .hex(0x592D4A),
                leavesA: .hex(0xA62B2B), leavesB: .hex(0xD96B27),
                cabinWall: .hex(0x36323B), cabinRoof: .hex(0x242028),
                cloud: .hex(0x70261F), isNether: true
            )
        default: // overworld
            return VoxelBiome(
                skyDayTop: .hex(0x3B82F6), skyDayBot: .hex(0x93D5FF),
                skySunsetTop: .hex(0x3A2D6E), skySunsetBot: .hex(0xFF7B54),
                skyNightTop: .hex(0x070B19), skyNightBot: .hex(0x162244),
                grassTop: .hex(0x5BB344), grassSide: .hex(0x478F35),
                dirtMain: .hex(0x82593B), dirtDark: .hex(0x634129),
                trunk: .hex(0x69452C), trunkLight: .hex(0x855A3C),
                leavesA: .hex(0x3E8E36), leavesB: .hex(0x55AD49),
                cabinWall: .hex(0xBA8E5C), cabinRoof: .hex(0x75452B),
                cloud: .hex(0xFFFFFF), isNether: false
            )
        }
    }
}

@objc(VoxelDaylightView)
public final class VoxelDaylightView: ScreenSaverView {
    private let bundleID = "com.atelier.screensaver.voxeldaylight"
    private var optionsController: AtelierOptionsController?

    private var themeID: String = "overworld"
    private var showRedstoneClock: Bool = true
    private var liveDaylight: Bool = true
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    private static let pixelDigits: [Character: [String]] = [
        "0": ["###", "#.#", "#.#", "#.#", "###"],
        "1": ["##.", ".#.", ".#.", ".#.", "###"],
        "2": ["###", "..#", "###", "#..", "###"],
        "3": ["###", "..#", "###", "..#", "###"],
        "4": ["#.#", "#.#", "###", "..#", "..#"],
        "5": ["###", "#..", "###", "..#", "###"],
        "6": ["###", "#..", "###", "#.#", "###"],
        "7": ["###", "..#", "..#", "..#", "..#"],
        "8": ["###", "#.#", "###", "#.#", "###"],
        "9": ["###", "#.#", "###", "..#", "###"],
        ":": ["...", ".#.", "...", ".#.", "..."]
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
        themeID = d?.string(forKey: "theme") ?? "overworld"
        showRedstoneClock = d?.object(forKey: "showRedstoneClock") != nil ? (d?.bool(forKey: "showRedstoneClock") ?? true) : true
        liveDaylight = d?.object(forKey: "liveDaylight") != nil ? (d?.bool(forKey: "liveDaylight") ?? true) : true
    }

    public override var hasConfigureSheet: Bool { true }

    public override var configureSheet: NSWindow? {
        if optionsController == nil {
            optionsController = AtelierOptionsController(
                title: "VoxelDaylight Options",
                bundleID: bundleID,
                themes: [
                    AtelierOptionItem("overworld", "Overworld Plains (主世界草原)"),
                    AtelierOptionItem("cherry", "Cherry Blossom Grove (樱花林)"),
                    AtelierOptionItem("snow", "Snowy Taiga (雪原极夜)"),
                    AtelierOptionItem("nether", "Nether Basalt (下界熔岩)")
                ],
                defaultTheme: "overworld",
                toggleATitle: "Show Redstone Pixel Clock / 显示红石像素时钟",
                toggleAKey: "showRedstoneClock",
                toggleADefault: true,
                toggleBTitle: "Sync Real-Time Sun & Moon / 实时昼夜日光轨迹",
                toggleBKey: "liveDaylight",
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

    private func blend(_ a: NSColor, _ b: NSColor, t: CGFloat) -> NSColor {
        let k = AtelierMath.clamp(t, 0, 1)
        let ca = a.usingColorSpace(.sRGB) ?? a
        let cb = b.usingColorSpace(.sRGB) ?? b
        return NSColor(
            srgbRed: ca.redComponent + (cb.redComponent - ca.redComponent) * k,
            green: ca.greenComponent + (cb.greenComponent - ca.greenComponent) * k,
            blue: ca.blueComponent + (cb.blueComponent - ca.blueComponent) * k,
            alpha: 1.0
        )
    }

    private func drawBlock(in ctx: CGContext, gx: Int, gy: Int, unit: CGFloat, color: NSColor) {
        ctx.setFillColor(color.cgColor)
        ctx.fill(CGRect(x: CGFloat(gx) * unit, y: CGFloat(gy) * unit, width: unit + 0.4, height: unit + 0.4))
    }

    public override func draw(_ rect: NSRect) {
        guard bounds.width > 0, bounds.height > 0,
              let ctx = NSGraphicsContext.current?.cgContext else { return }

        let biome = VoxelBiome.resolve(themeID)
        let now = Date()
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute, .second], from: now)
        let elapsed = CACurrentMediaTime() - startTime

        let hourFloat: CGFloat
        if liveDaylight {
            let secs = Double((comps.hour ?? 12) * 3600 + (comps.minute ?? 0) * 60 + (comps.second ?? 0))
            hourFloat = CGFloat(secs / 3600.0)
        } else {
            hourFloat = CGFloat((elapsed * 0.45).truncatingRemainder(dividingBy: 24.0))
        }

        // Day factor: 1.0 = noon, 0.0 = midnight
        let sunAngle = ((hourFloat - 6.0) / 24.0) * CGFloat.pi * 2.0
        let sunElevation = sin(sunAngle) // -1..1
        let dayFactor = AtelierMath.clamp((sunElevation + 0.25) / 0.7, 0, 1)
        let duskFactor = AtelierMath.clamp(1.0 - abs(sunElevation) * 3.5, 0, 1)
        let nightFactor = 1.0 - dayFactor

        let topBase = blend(biome.skyNightTop, biome.skyDayTop, t: dayFactor)
        let botBase = blend(biome.skyNightBot, biome.skyDayBot, t: dayFactor)
        let skyTop = blend(topBase, biome.skySunsetTop, t: duskFactor * 0.85)
        let skyBot = blend(botBase, biome.skySunsetBot, t: duskFactor * 0.90)

        AtelierDraw.drawLinearGradient(in: ctx, rect: bounds, topColor: skyTop, bottomColor: skyBot)

        let unit = min(bounds.width / 48.0, bounds.height / 24.0)
        let cols = max(48, Int(ceil(bounds.width / max(1.0, unit))))
        let rows = Int(ceil(bounds.height / max(1.0, unit)))

        // Stars at dusk/night (or embers in Nether)
        if biome.isNether || nightFactor > 0.12 {
            let starAlpha = biome.isNether ? 0.65 : nightFactor * 0.85
            for i in 0..<42 {
                let sx = ((i * 73 + 19) % 97)
                let sy = ((i * 41 + 11) % 58) + 38
                let twinkle = 0.55 + 0.45 * sin(CGFloat(elapsed) * 2.2 + CGFloat(i))
                let px = CGFloat(sx) / 100.0 * bounds.width
                let py = CGFloat(sy) / 100.0 * bounds.height
                let sColor = biome.isNether ? NSColor.hex(0xFF7A2F) : NSColor.hex(0xFFFBE6)
                ctx.setFillColor(sColor.withAlphaComponent(starAlpha * twinkle).cgColor)
                let size = unit * (i % 5 == 0 ? 0.45 : 0.28)
                ctx.fill(CGRect(x: px, y: py, width: size, height: size))
            }
        }

        // Square Sun & Moon along sky arc (skip sun in Nether, keep eerie glow)
        if !biome.isNether {
            let orbitRX = bounds.width * 0.38
            let orbitRY = bounds.height * 0.48
            let origin = CGPoint(x: bounds.midX, y: bounds.height * 0.26)

            if sunElevation > -0.25 {
                let sx = origin.x - cos(sunAngle) * orbitRX
                let sy = origin.y + sin(sunAngle) * orbitRY
                let sunSize = unit * 3.2
                AtelierDraw.drawRadialGlow(
                    in: ctx,
                    center: CGPoint(x: sx, y: sy),
                    radius: sunSize * 2.2,
                    innerColor: NSColor.hex(0xFFF3B0, alpha: 0.45 * dayFactor),
                    outerColor: NSColor.hex(0xFFF3B0, alpha: 0.0)
                )
                ctx.setFillColor(NSColor.hex(0xFFE066).cgColor)
                ctx.fill(CGRect(x: sx - sunSize / 2, y: sy - sunSize / 2, width: sunSize, height: sunSize))
                ctx.setFillColor(NSColor.hex(0xFFF6C4).cgColor)
                ctx.fill(CGRect(x: sx - sunSize * 0.3, y: sy - sunSize * 0.3, width: sunSize * 0.6, height: sunSize * 0.6))
            }

            let moonAngle = sunAngle + CGFloat.pi
            if sin(moonAngle) > -0.25 {
                let mx = origin.x - cos(moonAngle) * orbitRX
                let my = origin.y + sin(moonAngle) * orbitRY
                let moonSize = unit * 2.6
                ctx.setFillColor(NSColor.hex(0xE2ECFF).cgColor)
                ctx.fill(CGRect(x: mx - moonSize / 2, y: my - moonSize / 2, width: moonSize, height: moonSize))
                ctx.setFillColor(NSColor.hex(0xBACCE8).cgColor)
                ctx.fill(CGRect(x: mx - moonSize * 0.25, y: my, width: moonSize * 0.32, height: moonSize * 0.32))
            }
        }

        // Drifting blocky clouds (safely above terrain & cabin even on ultrawide displays)
        let cloudY = max(CGFloat(rows - 7) * unit, 16.0 * unit)
        for c in 0..<4 {
            let speed = unit * (0.28 + CGFloat(c % 2) * 0.14)
            let span = bounds.width + unit * 16
            let rawX = CGFloat(c) * (bounds.width / 4.0) + CGFloat(elapsed) * speed
            let cx = rawX.truncatingRemainder(dividingBy: span) - unit * 8
            let cy = cloudY - CGFloat((c % 2) * 2) * unit
            let cloudColor = biome.cloud.withAlphaComponent(biome.isNether ? 0.35 : 0.78)
            ctx.setFillColor(cloudColor.cgColor)
            ctx.fill(CGRect(x: cx, y: cy, width: unit * 7, height: unit * 1.4))
            ctx.fill(CGRect(x: cx + unit * 1.5, y: cy + unit * 1.2, width: unit * 4, height: unit * 1.1))
        }

        // Terrain heightmap (rolling voxel hills)
        let heights: [Int] = (0..<cols).map { x in
            let wave = Int(round(sin(Double(x) * 0.22) * 1.6 + cos(Double(x) * 0.11) * 1.2))
            return max(4, 7 + wave)
        }

        for x in 0..<cols {
            let topY = heights[x]
            for y in 0..<topY {
                if y == topY - 1 {
                    drawBlock(in: ctx, gx: x, gy: y, unit: unit, color: biome.grassTop)
                    ctx.setFillColor(biome.grassSide.cgColor)
                    ctx.fill(CGRect(x: CGFloat(x) * unit, y: CGFloat(y) * unit, width: unit + 0.4, height: unit * 0.35))
                } else {
                    let checker = (x + y) % 3 == 0
                    drawBlock(in: ctx, gx: x, gy: y, unit: unit, color: checker ? biome.dirtDark : biome.dirtMain)
                }
            }
        }

        // Voxel Trees (distributed proportionally across any aspect ratio)
        let treePositions = [0.125, 0.31, 0.79, 0.90].map { max(2, min(cols - 3, Int(Double(cols) * $0))) }
        for (idx, tx) in treePositions.enumerated() {
            let base = heights[tx]
            let trunkH = idx % 2 == 0 ? 4 : 3
            for ty in base..<(base + trunkH) {
                drawBlock(in: ctx, gx: tx, gy: ty, unit: unit, color: ty % 2 == 0 ? biome.trunk : biome.trunkLight)
            }
            let crownBase = base + trunkH - 1
            for dy in 0..<3 {
                let rad = dy == 2 ? 1 : 2
                for dx in -rad...rad {
                    let gx = tx + dx
                    if gx >= 0 && gx < cols {
                        let c = (dx + dy) % 2 == 0 ? biome.leavesA : biome.leavesB
                        drawBlock(in: ctx, gx: gx, gy: crownBase + dy, unit: unit, color: c)
                    }
                }
            }
        }

        // Cozy Voxel Cabin (centered-right across any aspect ratio)
        let cabinX = max(4, min(cols - 8, Int(Double(cols) * 0.52)))
        let cabinBase = heights[cabinX + 2]
        for gx in cabinX...(cabinX + 5) {
            for gy in cabinBase..<(cabinBase + 3) {
                drawBlock(in: ctx, gx: gx, gy: gy, unit: unit, color: biome.cabinWall)
            }
        }
        // Pitched voxel roof
        for gx in (cabinX - 1)...(cabinX + 6) {
            drawBlock(in: ctx, gx: gx, gy: cabinBase + 3, unit: unit, color: biome.cabinRoof)
        }
        for gx in cabinX...(cabinX + 5) {
            drawBlock(in: ctx, gx: gx, gy: cabinBase + 4, unit: unit, color: biome.cabinRoof)
        }
        // Wooden door + glowing warm window / torch at dusk & night
        drawBlock(in: ctx, gx: cabinX + 1, gy: cabinBase, unit: unit, color: biome.trunk)
        drawBlock(in: ctx, gx: cabinX + 1, gy: cabinBase + 1, unit: unit, color: biome.trunk)

        let lampGlow = biome.isNether ? 1.0 : max(nightFactor, duskFactor * 0.7)
        let winColor = blend(NSColor.hex(0x3D4C59), NSColor.hex(0xFFC857), t: lampGlow)
        drawBlock(in: ctx, gx: cabinX + 3, gy: cabinBase + 1, unit: unit, color: winColor)
        drawBlock(in: ctx, gx: cabinX + 4, gy: cabinBase + 1, unit: unit, color: winColor)
        if lampGlow > 0.2 {
            let winCenter = CGPoint(x: (CGFloat(cabinX) + 4.0) * unit, y: (CGFloat(cabinBase) + 1.5) * unit)
            AtelierDraw.drawRadialGlow(
                in: ctx,
                center: winCenter,
                radius: unit * 4.5,
                innerColor: NSColor.hex(0xFFB732, alpha: 0.42 * lampGlow),
                outerColor: NSColor.hex(0xFFB732, alpha: 0.0)
            )
        }

        // Walking Pixel Sheep on the left meadow
        let sheepCenter = Double(cols) * 0.23
        let sheepFloatX = sheepCenter + sin(elapsed * 0.35) * 4.0
        let sheepGridX = max(2, min(cols - 4, Int(round(sheepFloatX))))
        let sheepBaseY = CGFloat(heights[sheepGridX]) * unit
        let sx = CGFloat(sheepFloatX) * unit
        let sheepColor = biome.isNether ? NSColor.hex(0xD9D0C7) : NSColor.hex(0xFAFAFA)
        ctx.setFillColor(NSColor.hex(0x2D2A26).cgColor)
        ctx.fill(CGRect(x: sx + unit * 0.2, y: sheepBaseY, width: unit * 0.35, height: unit * 0.45))
        ctx.fill(CGRect(x: sx + unit * 1.15, y: sheepBaseY, width: unit * 0.35, height: unit * 0.45))
        ctx.setFillColor(sheepColor.cgColor)
        ctx.fill(CGRect(x: sx, y: sheepBaseY + unit * 0.4, width: unit * 1.7, height: unit * 1.0))
        ctx.setFillColor(NSColor.hex(0xF0D2B8).cgColor)
        ctx.fill(CGRect(x: sx + unit * 1.35, y: sheepBaseY + unit * 0.75, width: unit * 0.65, height: unit * 0.65))

        // Subtle Night Shading Vignette
        if nightFactor > 0.1 && !biome.isNether {
            ctx.setFillColor(NSColor.hex(0x05091A, alpha: nightFactor * 0.22).cgColor)
            ctx.fill(bounds)
        }

        // Redstone Pixel Clock in upper-right corner
        if showRedstoneClock {
            let timeStr = String(format: "%02d:%02d", comps.hour ?? 0, comps.minute ?? 0)
            let pSize = max(3.0, unit * 0.24)
            let charW = pSize * 4.0
            let totalW = CGFloat(timeStr.count) * charW - pSize
            let boxPadX = pSize * 2.5
            let boxPadY = pSize * 1.8
            let boxW = totalW + boxPadX * 2
            let boxH = pSize * 5.0 + boxPadY * 2
            let boxRect = CGRect(
                x: bounds.maxX - boxW - unit * 1.6,
                y: bounds.maxY - boxH - unit * 1.4,
                width: boxW,
                height: boxH
            )
            AtelierDraw.fillRoundedRect(in: ctx, rect: boxRect, radius: pSize * 1.2, color: NSColor.hex(0x161214, alpha: 0.72))
            AtelierDraw.strokeRoundedRect(in: ctx, rect: boxRect, radius: pSize * 1.2, color: NSColor.hex(0x8C2323, alpha: 0.75), lineWidth: 1.5)

            var cursorX = boxRect.minX + boxPadX
            let baseY = boxRect.minY + boxPadY
            let redLit = NSColor.hex(0xFF3B30)
            let redGlow = NSColor.hex(0xFF6961)
            for ch in timeStr {
                if let rows = Self.pixelDigits[ch] {
                    for (rIdx, row) in rows.enumerated() {
                        for (cIdx, pix) in row.enumerated() where pix == "#" {
                            let py = baseY + CGFloat(4 - rIdx) * pSize
                            let px = cursorX + CGFloat(cIdx) * pSize
                            ctx.setFillColor(redLit.cgColor)
                            ctx.fill(CGRect(x: px, y: py, width: pSize * 0.9, height: pSize * 0.9))
                            ctx.setFillColor(redGlow.withAlphaComponent(0.55).cgColor)
                            ctx.fill(CGRect(x: px + pSize * 0.2, y: py + pSize * 0.2, width: pSize * 0.45, height: pSize * 0.45))
                        }
                    }
                }
                cursorX += charW
            }
        }
    }
}
