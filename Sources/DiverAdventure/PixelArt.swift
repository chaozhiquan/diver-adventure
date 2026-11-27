import UIKit

/// Code-drawn pixel art (Dave-style chunky sprites), rendered to textures.
enum PixelArt {
    static func image(map: [String], palette: [Character: UIColor], scale: Int = 4) -> UIImage {
        let h = map.count
        let w = map.map { $0.count }.max() ?? 0
        let size = CGSize(width: w * scale, height: h * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            for (y, row) in map.enumerated() {
                for (x, ch) in row.enumerated() {
                    guard let color = palette[ch] else { continue }
                    color.setFill()
                    UIRectFill(CGRect(x: x * scale, y: y * scale, width: scale, height: scale))
                }
            }
        }
    }

    private static func c(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    // MARK: Diver (side view, head right, horizontal swim pose)
    static func diver() -> UIImage {
        let map = [
            "........................",
            ".................HHHH...",
            "................HSSSSMM..",
            ".........UUUUUSSSSSSMMW..",
            "...TTTTTUUUUUUUUUUUU.....",
            "..TTTTTTT................",
            "...TTTTTUUUUUUUU.........",
            ".........UUUU..FFF.......",
            "........UU......FFFF.....",
            "........................",
        ]
        return image(map: map, palette: [
            "H": c(0x333333), "S": c(0xF2C29B), "M": c(0xBFF3FF), "W": c(0xFFFFFF),
            "U": c(0x1466C3), "T": c(0xFFC93C), "F": c(0xFF8A3C),
        ], scale: 5)
    }

    // MARK: Fish (head left, tail right; flip xScale to face right)
    private static let fishMap = [
        "......XX......",
        "....XXXXXX..T.",
        "..XXXXXXXXXXT.",
        ".EXXXXXXXXXXT.",
        "..XXXXXXXXXXT.",
        "....XXXXXX..T.",
        "......XX......",
    ]
    private static let clownMap = [
        "......XX......",
        "....XXWWXX..T.",
        "..XXXXWWXXXXT.",
        ".EXXXXWWXXXXT.",
        "..XXXXWWXXXXT.",
        "....XXWWXX..T.",
        "......XX......",
    ]

    static func fish(body: UInt32, fin: UInt32, clown: Bool = false, glow: Bool = false) -> UIImage {
        var palette: [Character: UIColor] = ["X": c(body), "T": c(fin), "E": c(0x10222E), "W": c(0xFFFFFF)]
        if glow { palette["X"] = c(body) }
        return image(map: clown ? clownMap : fishMap, palette: palette, scale: 5)
    }

    static func shark() -> UIImage {
        let map = [
            "..............DD..............",
            ".............DDDD.............",
            "....XXXXXXXXXXXXXXXX..........",
            "..XXXXXXXXXXXXXXXXXXXXXX...T..",
            ".EXXXXXXXXXXXXXXXXXXXXXXXXXTT.",
            "..BBBBBBBBBBBBBBBBBBBBBB...T..",
            "....XXXXXX....XXXXXX..........",
            ".......XX......XX.............",
        ]
        return image(map: map, palette: [
            "X": c(0x7E97A8), "D": c(0x5F7A8C), "B": c(0xD9E6EE), "T": c(0x5F7A8C), "E": c(0x0B1B26),
        ], scale: 5)
    }

    static func turtle() -> UIImage {
        let map = [
            ".....SSSS..........",
            "...SSSSSSSS...HH...",
            "..SSWWSSSSSSHHE....",
            "..SSSSSSSS...HH....",
            "....F.....F........",
        ]
        return image(map: map, palette: [
            "S": c(0x5E9C4F), "W": c(0x8FC47E), "H": c(0x7FBF6E), "E": c(0x10222E), "F": c(0x4E8A42),
        ], scale: 5)
    }

    // MARK: Boat (menu + in-game surface)
    static func boat() -> UIImage {
        let map = [
            "....................F...............",
            "...................FFF..............",
            "....................F...............",
            "....................F....SS.........",
            "....................F...SSSS........",
            "..........CCCC......F...............",
            ".........CWWCCC.....F...............",
            "........CCCCCCCC....................",
            "..HHHHHHHHHHHHHHHHHHHHHHHHHHHHHH....",
            ".HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH....",
            "..HHHHHHHHHHHHHHHHHHHHHHHHHHHH......",
            "....hhhhhhhhhhhhhhhhhhhhhhhh........",
        ]
        return image(map: map, palette: [
            "F": c(0x6B4A2B), "S": c(0xFFFFFF), "C": c(0xF4F8FF), "W": c(0x7FD4FF),
            "H": c(0xC9503C), "h": c(0x8F3125),
        ], scale: 5)
    }

    static func coral(pink: Bool) -> UIImage {
        let map = [
            ".X....X....X.",
            ".XX...X...XX.",
            "..XX..X..XX..",
            "...XXXXXXX...",
            "....XXXXX....",
            ".....XXX.....",
            ".....XXX.....",
            "....XXXXX....",
        ]
        return image(map: map, palette: ["X": pink ? c(0xFF7BAC) : c(0xB78CFF)], scale: 5)
    }

    static func seaweed() -> UIImage {
        let map = [
            ".X..X...X.",
            ".X..X...X.",
            "..X..X..X.",
            "..X..X..X.",
            ".X...X..X.",
            ".X...XX.X.",
            ".X....XX..",
            "..X.......",
        ]
        return image(map: map, palette: ["X": c(0x2FA36B)], scale: 5)
    }

    static func rock() -> UIImage {
        let map = [
            "....XXXX....",
            "..XXXXXXXX..",
            ".XXXXXXXXXX.",
            "XXXXXXXXXXXX",
        ]
        return image(map: map, palette: ["X": c(0x5A6B7A)], scale: 5)
    }
}
