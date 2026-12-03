import Cocoa
import ScreenSaver

// MARK: - Retro Macintosh Color Palettes

public struct RetroPalette {
    public let id: String
    public let name: String
    public let background: NSColor
    public let foreground: NSColor
    public let accent: NSColor
    public let muted: NSColor
    public let isCRT: Bool

    public static let all: [RetroPalette] = [
        RetroPalette(
            id: "platinum",
            name: "Classic Platinum (1984)",
            background: NSColor(srgbRed: 0.91, green: 0.91, blue: 0.89, alpha: 1.0),
            foreground: NSColor(srgbRed: 0.08, green: 0.08, blue: 0.09, alpha: 1.0),
            accent: NSColor(srgbRed: 0.22, green: 0.45, blue: 0.86, alpha: 1.0),
            muted: NSColor(srgbRed: 0.62, green: 0.62, blue: 0.60, alpha: 1.0),
            isCRT: false
        ),
        RetroPalette(
            id: "cobalt",
            name: "Sequoia Cobalt",
            background: NSColor(srgbRed: 0.09, green: 0.30, blue: 0.82, alpha: 1.0),
            foreground: NSColor(srgbRed: 0.96, green: 0.97, blue: 1.00, alpha: 1.0),
            accent: NSColor(srgbRed: 0.56, green: 0.78, blue: 1.00, alpha: 1.0),
            muted: NSColor(srgbRed: 0.18, green: 0.42, blue: 0.92, alpha: 1.0),
            isCRT: false
        ),
        RetroPalette(
            id: "tangerine",
            name: "Bondi Tangerine",
            background: NSColor(srgbRed: 0.93, green: 0.36, blue: 0.14, alpha: 1.0),
            foreground: NSColor(srgbRed: 1.00, green: 0.96, blue: 0.90, alpha: 1.0),
            accent: NSColor(srgbRed: 1.00, green: 0.78, blue: 0.35, alpha: 1.0),
            muted: NSColor(srgbRed: 0.78, green: 0.25, blue: 0.08, alpha: 1.0),
            isCRT: false
        ),
        RetroPalette(
            id: "mint",
            name: "Macintosh Mint",
            background: NSColor(srgbRed: 0.09, green: 0.56, blue: 0.42, alpha: 1.0),
            foreground: NSColor(srgbRed: 0.93, green: 0.99, blue: 0.96, alpha: 1.0),
            accent: NSColor(srgbRed: 0.55, green: 0.95, blue: 0.78, alpha: 1.0),
            muted: NSColor(srgbRed: 0.05, green: 0.42, blue: 0.31, alpha: 1.0),
            isCRT: false
        ),
        RetroPalette(
            id: "phosphor_green",
            name: "Phosphor Green CRT",
            background: NSColor(srgbRed: 0.03, green: 0.08, blue: 0.04, alpha: 1.0),
            foreground: NSColor(srgbRed: 0.28, green: 0.96, blue: 0.44, alpha: 1.0),
            accent: NSColor(srgbRed: 0.65, green: 1.00, blue: 0.72, alpha: 1.0),
            muted: NSColor(srgbRed: 0.11, green: 0.36, blue: 0.16, alpha: 1.0),
            isCRT: true
        ),
        RetroPalette(
            id: "amber_crt",
            name: "Amber Terminal CRT",
            background: NSColor(srgbRed: 0.08, green: 0.05, blue: 0.02, alpha: 1.0),
            foreground: NSColor(srgbRed: 1.00, green: 0.70, blue: 0.18, alpha: 1.0),
            accent: NSColor(srgbRed: 1.00, green: 0.86, blue: 0.52, alpha: 1.0),
            muted: NSColor(srgbRed: 0.42, green: 0.26, blue: 0.06, alpha: 1.0),
            isCRT: true
        ),
        RetroPalette(
            id: "midnight",
            name: "Midnight Dark",
            background: NSColor(srgbRed: 0.07, green: 0.08, blue: 0.11, alpha: 1.0),
            foreground: NSColor(srgbRed: 0.93, green: 0.94, blue: 0.97, alpha: 1.0),
            accent: NSColor(srgbRed: 0.42, green: 0.68, blue: 1.00, alpha: 1.0),
            muted: NSColor(srgbRed: 0.24, green: 0.26, blue: 0.32, alpha: 1.0),
            isCRT: false
        )
    ]

    public static let spectrumOrder: [RetroPalette] = [
        all[1], // Cobalt
        all[2], // Tangerine
        all[3], // Mint
        all[0], // Platinum
        all[6], // Midnight
        all[4], // Phosphor Green
        all[5]  // Amber CRT
    ]

    public static func byID(_ id: String) -> RetroPalette {
        return all.first(where: { $0.id == id }) ?? all[1]
    }
}

// MARK: - 1-Bit Pixel Sprite Library (Original Tributes to 1984 Mac Aesthetics)

public struct PixelSprite {
    public let name: String
    public let rows: [String]

    public var width: Int { rows.first?.count ?? 0 }
    public var height: Int { rows.count }
}

public enum RetroSprites {
    // 16x16 Classic Smiling Computer ("Happy Mac" tribute)
    public static let happyMac = PixelSprite(name: "Happy Mac", rows: [
        "..############..",
        ".#............#.",
        ".#.##########.#.",
        ".#.#........#.#.",
        ".#.#..#..#..#.#.",
        ".#.#........#.#.",
        ".#.#..#..#..#.#.",
        ".#.#...##...#.#.",
        ".#.#........#.#.",
        ".#.##########.#.",
        ".#............#.",
        ".#..###...##..#.",
        ".#............#.",
        "..############..",
        "...#........#...",
        "..############.."
    ])

    // 16x16 Floppy Disk
    public static let floppyDisk = PixelSprite(name: "Floppy Disk", rows: [
        ".#############..",
        ".#..#######..##.",
        ".#..#....##...#.",
        ".#..#....##...#.",
        ".#..#....##...#.",
        ".#..#######...#.",
        ".#............#.",
        ".#.##########.#.",
        ".#.#........#.#.",
        ".#.#.######.#.#.",
        ".#.#........#.#.",
        ".#.#.######.#.#.",
        ".#.#........#.#.",
        ".#.#........#.#.",
        ".#.##########.#.",
        ".##############."
    ])

    // 16x16 Question Disk
    public static let questionDisk = PixelSprite(name: "Missing Disk", rows: [
        ".#############..",
        ".#..#######..##.",
        ".#..#....##...#.",
        ".#..#######...#.",
        ".#............#.",
        ".#....####....#.",
        ".#...##..##...#.",
        ".#.......##...#.",
        ".#......##....#.",
        ".#.....##.....#.",
        ".#.....##.....#.",
        ".#............#.",
        ".#.....##.....#.",
        ".#.....##.....#.",
        ".#............#.",
        ".##############."
    ])

    // 16x16 System Bomb
    public static let systemBomb = PixelSprite(name: "System Error", rows: [
        "...........#.#..",
        "..........#.#...",
        ".........#...#..",
        "........##......",
        ".......####.....",
        "......######....",
        "....##########..",
        "...############.",
        "..#####..######.",
        "..####....#####.",
        "..####....#####.",
        "..#####..######.",
        "...############.",
        "....##########..",
        ".....########...",
        "......######...."
    ])

    // 16x16 Command Symbol (⌘)
    public static let commandKey = PixelSprite(name: "Command", rows: [
        "..####....####..",
        ".#....#..#....#.",
        ".#....#..#....#.",
        ".#....#..#....#.",
        "..#####..#####..",
        "......#..#......",
        "......#..#......",
        "......#..#......",
        "......#..#......",
        "......#..#......",
        "......#..#......",
        "..#####..#####..",
        ".#....#..#....#.",
        ".#....#..#....#.",
        ".#....#..#....#.",
        "..####....####.."
    ])

    // 16x16 Classic Folder
    public static let folder = PixelSprite(name: "Folder", rows: [
        "................",
        "..#####.........",
        ".#.....#........",
        ".##############.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".#............#.",
        ".##############.",
        "................",
        "................"
    ])

    // 16x16 Trash Can
    public static let trashCan = PixelSprite(name: "Trash", rows: [
        ".....######.....",
        ".....#....#.....",
        "..############..",
        "..############..",
        "...#........#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#.#.##.#.#...",
        "...#........#...",
        "...##########...",
        "................"
    ])

    // 16x16 Wristwatch (Wait Cursor)
    public static let watch = PixelSprite(name: "Wait Watch", rows: [
        ".....######.....",
        ".....######.....",
        "....########....",
        "...#........#...",
        "..#....##....#..",
        "..#....##....##.",
        "..#....##....##.",
        "..#....####..#..",
        "..#..........#..",
        "..#..........#..",
        "...#........#...",
        "....########....",
        ".....######.....",
        ".....######.....",
        ".....######.....",
        "................"
    ])

    // 16x16 Pixel Pup (Moof tribute)
    public static let pixelPup = PixelSprite(name: "Pixel Pup", rows: [
        "................",
        "....###.........",
        "...#####........",
        "..##.#.###......",
        "..########......",
        "...#######..##..",
        "....##########..",
        "....####..####..",
        "....##..#.####..",
        "....##########..",
        "....##......##..",
        "....##......##..",
        "...###.....###..",
        "................",
        "................",
        "................"
    ])

    // 16x16 Paint Brush
    public static let paintBrush = PixelSprite(name: "MacPaint", rows: [
        "............###.",
        "...........####.",
        "..........####..",
        ".........####...",
        "........####....",
        ".......####.....",
        "......####......",
        ".....####.......",
        "....#####.......",
        "...######.......",
        "..#####.........",
        "..####..........",
        ".####...........",
        ".###............",
        "##..............",
        "................"
    ])

    // 12x16 Classic Arrow Cursor ('#' = black border, 'o' = white fill)
    public static let arrowCursor = PixelSprite(name: "Cursor", rows: [
        "#...........",
        "##..........",
        "#o#.........",
        "#oo#........",
        "#ooo#.......",
        "#oooo#......",
        "#ooooo#.....",
        "#oooooo#....",
        "#ooooooo#...",
        "#oooooooo#..",
        "#ooooo#####.",
        "#oo#oo#.....",
        "#o#.#oo#....",
        "##..#oo#....",
        ".....#oo#...",
        "......##...."
    ])

    public static let gallery: [PixelSprite] = [
        happyMac, floppyDisk, commandKey, questionDisk,
        systemBomb, folder, trashCan, watch, pixelPup, paintBrush
    ]
}

// MARK: - Crisp 5x7 Pixel Bitmap Font (ASCII uppercase/lowercase/digits/punctuation)

public enum RetroPixelFont {
    private static let glyphs: [Character: [String]] = [
        "0": [" ### ", "#  ##", "# # #", "##  #", "#   #", "#   #", " ### "],
        "1": ["  #  ", " ##  ", "  #  ", "  #  ", "  #  ", "  #  ", " ### "],
        "2": [" ### ", "#   #", "    #", "  ## ", " #   ", "#    ", "#####"],
        "3": [" ### ", "#   #", "    #", "  ## ", "    #", "#   #", " ### "],
        "4": ["   # ", "  ## ", " # # ", "#  # ", "#####", "   # ", "   # "],
        "5": ["#####", "#    ", "#### ", "    #", "    #", "#   #", " ### "],
        "6": [" ### ", "#    ", "#### ", "#   #", "#   #", "#   #", " ### "],
        "7": ["#####", "    #", "   # ", "  #  ", " #   ", " #   ", " #   "],
        "8": [" ### ", "#   #", "#   #", " ### ", "#   #", "#   #", " ### "],
        "9": [" ### ", "#   #", "#   #", " ####", "    #", "   # ", " ##  "],
        ":": ["     ", "  #  ", "  #  ", "     ", "  #  ", "  #  ", "     "],
        ".": ["     ", "     ", "     ", "     ", "     ", "  #  ", "  #  "],
        ",": ["     ", "     ", "     ", "     ", "  #  ", "  #  ", " #   "],
        "-": ["     ", "     ", "     ", "#####", "     ", "     ", "     "],
        "/": ["    #", "   # ", "   # ", "  #  ", " #   ", " #   ", "#    "],
        "!": ["  #  ", "  #  ", "  #  ", "  #  ", "  #  ", "     ", "  #  "],
        "?": [" ### ", "#   #", "    #", "  ## ", "  #  ", "     ", "  #  "],
        "'": ["  #  ", "  #  ", " #   ", "     ", "     ", "     ", "     "],
        " ": ["     ", "     ", "     ", "     ", "     ", "     ", "     "],
        "A": [" ### ", "#   #", "#   #", "#####", "#   #", "#   #", "#   #"],
        "B": ["#### ", "#   #", "#   #", "#### ", "#   #", "#   #", "#### "],
        "C": [" ### ", "#   #", "#    ", "#    ", "#    ", "#   #", " ### "],
        "D": ["#### ", "#   #", "#   #", "#   #", "#   #", "#   #", "#### "],
        "E": ["#####", "#    ", "#    ", "#### ", "#    ", "#    ", "#####"],
        "F": ["#####", "#    ", "#    ", "#### ", "#    ", "#    ", "#    "],
        "G": [" ### ", "#   #", "#    ", "# ###", "#   #", "#   #", " ### "],
        "H": ["#   #", "#   #", "#   #", "#####", "#   #", "#   #", "#   #"],
        "I": [" ### ", "  #  ", "  #  ", "  #  ", "  #  ", "  #  ", " ### "],
        "J": ["  ###", "   # ", "   # ", "   # ", "#  # ", "#  # ", " ##  "],
        "K": ["#   #", "#  # ", "# #  ", "##   ", "# #  ", "#  # ", "#   #"],
        "L": ["#    ", "#    ", "#    ", "#    ", "#    ", "#    ", "#####"],
        "M": ["#   #", "## ##", "# # #", "#   #", "#   #", "#   #", "#   #"],
        "N": ["#   #", "##  #", "# # #", "#  ##", "#   #", "#   #", "#   #"],
        "O": [" ### ", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
        "P": ["#### ", "#   #", "#   #", "#### ", "#    ", "#    ", "#    "],
        "Q": [" ### ", "#   #", "#   #", "#   #", "# # #", "#  # ", " ## #"],
        "R": ["#### ", "#   #", "#   #", "#### ", "# #  ", "#  # ", "#   #"],
        "S": [" ### ", "#   #", "#    ", " ### ", "    #", "#   #", " ### "],
        "T": ["#####", "  #  ", "  #  ", "  #  ", "  #  ", "  #  ", "  #  "],
        "U": ["#   #", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "],
        "V": ["#   #", "#   #", "#   #", "#   #", "#   #", " # # ", "  #  "],
        "W": ["#   #", "#   #", "#   #", "#   #", "# # #", "## ##", "#   #"],
        "X": ["#   #", "#   #", " # # ", "  #  ", " # # ", "#   #", "#   #"],
        "Y": ["#   #", "#   #", " # # ", "  #  ", "  #  ", "  #  ", "  #  "],
        "Z": ["#####", "    #", "   # ", "  #  ", " #   ", "#    ", "#####"]
    ]

    public static func measure(text: String, pixelSize: CGFloat, spacing: CGFloat = 1) -> CGSize {
        let count = max(1, text.count)
        let w = CGFloat(count) * (5.0 + spacing) * pixelSize - spacing * pixelSize
        let h = 7.0 * pixelSize
        return CGSize(width: w, height: h)
    }

    public static func draw(
        _ text: String,
        in ctx: CGContext,
        origin: CGPoint,
        pixelSize: CGFloat,
        color: NSColor,
        spacing: CGFloat = 1
    ) {
        ctx.setFillColor(color.cgColor)
        var cursorX = origin.x
        for ch in text.uppercased() {
            let pattern = glyphs[ch] ?? glyphs[" "]!
            for (r, row) in pattern.enumerated() {
                for (c, bit) in row.enumerated() where bit == "#" {
                    let px = cursorX + CGFloat(c) * pixelSize
                    let py = origin.y + CGFloat(6 - r) * pixelSize
                    ctx.fill(CGRect(x: floor(px), y: floor(py), width: ceil(pixelSize), height: ceil(pixelSize)))
                }
            }
            cursorX += (5.0 + spacing) * pixelSize
        }
    }
}

// MARK: - CoreGraphics Pixel Drawing Helpers

public enum RetroDrawing {
    public static func drawSprite(
        _ sprite: PixelSprite,
        in ctx: CGContext,
        origin: CGPoint,
        pixelSize: CGFloat,
        primary: NSColor,
        secondary: NSColor? = nil
    ) {
        let rows = sprite.height
        for (r, row) in sprite.rows.enumerated() {
            for (c, ch) in row.enumerated() {
                if ch == "#" {
                    ctx.setFillColor(primary.cgColor)
                } else if ch == "o", let sec = secondary {
                    ctx.setFillColor(sec.cgColor)
                } else {
                    continue
                }
                let x = origin.x + CGFloat(c) * pixelSize
                let y = origin.y + CGFloat(rows - 1 - r) * pixelSize
                ctx.fill(CGRect(x: floor(x), y: floor(y), width: ceil(pixelSize), height: ceil(pixelSize)))
            }
        }
    }

    public static func drawStippleBackground(
        in ctx: CGContext,
        rect: CGRect,
        colorA: NSColor,
        colorB: NSColor,
        cellSize: CGFloat
    ) {
        ctx.setFillColor(colorA.cgColor)
        ctx.fill(rect)
        ctx.setFillColor(colorB.cgColor)
        let step = max(2, floor(cellSize))
        var y = rect.minY
        var rowIdx = 0
        while y < rect.maxY {
            var x = rect.minX + (rowIdx % 2 == 0 ? 0 : step)
            while x < rect.maxX {
                ctx.fill(CGRect(x: x, y: y, width: step, height: step))
                x += step * 2
            }
            y += step
            rowIdx += 1
        }
    }

    public static func drawCRTScanlines(in ctx: CGContext, rect: CGRect, alpha: CGFloat = 0.22) {
        ctx.setFillColor(NSColor(srgbRed: 0, green: 0, blue: 0, alpha: alpha).cgColor)
        var y = rect.minY
        while y < rect.maxY {
            ctx.fill(CGRect(x: rect.minX, y: y, width: rect.width, height: 2))
            y += 4
        }
    }

    public static func drawClassicWindowFrame(
        in ctx: CGContext,
        rect: CGRect,
        title: String,
        palette: RetroPalette,
        borderWidth: CGFloat = 2,
        pixelSize: CGFloat = 2
    ) {
        let titleBarH = max(22, pixelSize * 12)
        // Drop shadow
        ctx.setFillColor(palette.foreground.withAlphaComponent(0.35).cgColor)
        ctx.fill(rect.offsetBy(dx: borderWidth * 2, dy: -borderWidth * 2))

        // Window body
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(rect)

        // Outer border
        ctx.setStrokeColor(palette.foreground.cgColor)
        ctx.setLineWidth(borderWidth)
        ctx.stroke(rect.insetBy(dx: borderWidth / 2, dy: borderWidth / 2))

        // Title bar separator
        let titleY = rect.maxY - titleBarH
        ctx.setFillColor(palette.foreground.cgColor)
        ctx.fill(CGRect(x: rect.minX, y: titleY, width: rect.width, height: borderWidth))

        // Horizontal pinstripes in title bar
        let stripeInset = borderWidth * 3
        let stripeStart = titleY + borderWidth * 2.5
        let stripeEnd = rect.maxY - borderWidth * 2.5
        var sy = stripeStart
        while sy < stripeEnd {
            ctx.fill(CGRect(x: rect.minX + stripeInset, y: sy, width: rect.width - stripeInset * 2, height: max(1, borderWidth * 0.7)))
            sy += max(3, borderWidth * 2)
        }

        // Close box on left
        let boxSize = titleBarH * 0.56
        let boxRect = CGRect(
            x: rect.minX + borderWidth * 4,
            y: titleY + (titleBarH - boxSize) / 2,
            width: boxSize,
            height: boxSize
        )
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(boxRect.insetBy(dx: -borderWidth, dy: -borderWidth))
        ctx.setStrokeColor(palette.foreground.cgColor)
        ctx.setLineWidth(borderWidth)
        ctx.stroke(boxRect)

        // Centered title label cutout
        let titlePx = max(1.5, pixelSize * 0.85)
        let titleSize = RetroPixelFont.measure(text: title, pixelSize: titlePx)
        let padX = titlePx * 3
        let titleBg = CGRect(
            x: rect.midX - titleSize.width / 2 - padX,
            y: titleY + (titleBarH - titleSize.height) / 2 - titlePx,
            width: titleSize.width + padX * 2,
            height: titleSize.height + titlePx * 2
        )
        ctx.setFillColor(palette.background.cgColor)
        ctx.fill(titleBg)
        RetroPixelFont.draw(
            title,
            in: ctx,
            origin: CGPoint(x: rect.midX - titleSize.width / 2, y: titleY + (titleBarH - titleSize.height) / 2),
            pixelSize: titlePx,
            color: palette.foreground
        )
    }
}

// MARK: - Shared Options Sheet Controller

public final class RetroOptionsSheetController: NSObject {
    public let window: NSWindow
    private let defaults: ScreenSaverDefaults?
    private let themePopup: NSPopUpButton
    private let extraCheckbox: NSButton?
    private let extraKey: String?
    private let onApply: () -> Void

    public init(
        title: String,
        bundleID: String,
        includeSpectrum: Bool = true,
        extraOptionTitle: String? = nil,
        extraOptionKey: String? = nil,
        extraDefault: Bool = true,
        onApply: @escaping () -> Void
    ) {
        self.defaults = ScreenSaverDefaults(forModuleWithName: bundleID)
        self.extraKey = extraOptionKey
        self.onApply = onApply

        let height: CGFloat = extraOptionTitle != nil ? 170 : 138
        self.window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: height),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        self.window.title = title

        let content = NSView(frame: NSRect(x: 0, y: 0, width: 360, height: height))
        self.window.contentView = content

        let label = NSTextField(labelWithString: "Color Theme / 配色主题:")
        label.frame = NSRect(x: 20, y: height - 46, width: 320, height: 20)
        content.addSubview(label)

        let popup = NSPopUpButton(frame: NSRect(x: 20, y: height - 78, width: 320, height: 26), pullsDown: false)
        if includeSpectrum {
            popup.addItem(withTitle: "Spectrum (Auto Cycle)")
            popup.lastItem?.representedObject = "spectrum"
        }
        for p in RetroPalette.all {
            popup.addItem(withTitle: p.name)
            popup.lastItem?.representedObject = p.id
        }
        let savedTheme = defaults?.string(forKey: "theme") ?? (includeSpectrum ? "spectrum" : "platinum")
        for idx in 0..<popup.numberOfItems {
            if let rep = popup.item(at: idx)?.representedObject as? String, rep == savedTheme {
                popup.selectItem(at: idx)
                break
            }
        }
        content.addSubview(popup)
        self.themePopup = popup

        if let optTitle = extraOptionTitle, let optKey = extraOptionKey {
            let cb = NSButton(checkboxWithTitle: optTitle, target: nil, action: nil)
            cb.frame = NSRect(x: 20, y: height - 112, width: 320, height: 22)
            let hasVal = defaults?.object(forKey: optKey) != nil
            let enabled = hasVal ? (defaults?.bool(forKey: optKey) ?? extraDefault) : extraDefault
            cb.state = enabled ? .on : .off
            content.addSubview(cb)
            self.extraCheckbox = cb
        } else {
            self.extraCheckbox = nil
        }

        super.init()

        let okBtn = NSButton(title: "OK", target: self, action: #selector(confirmSheet))
        okBtn.bezelStyle = .rounded
        okBtn.keyEquivalent = "\r"
        okBtn.frame = NSRect(x: 256, y: 16, width: 84, height: 30)
        content.addSubview(okBtn)
    }

    @objc private func confirmSheet() {
        if let selected = themePopup.selectedItem?.representedObject as? String {
            defaults?.set(selected, forKey: "theme")
        }
        if let key = extraKey, let cb = extraCheckbox {
            defaults?.set(cb.state == .on, forKey: key)
        }
        defaults?.synchronize()
        onApply()
        if let parent = window.sheetParent {
            parent.endSheet(window)
        } else {
            NSApp.endSheet(window)
            window.orderOut(nil)
        }
    }
}
