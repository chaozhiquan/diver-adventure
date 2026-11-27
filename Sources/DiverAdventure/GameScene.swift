import SpriteKit
import SwiftUI

enum DiveEnd { case settled, fainted }

final class DiveBridge: ObservableObject {
    @Published var o2: Double = 100
    @Published var maxO2: Double = 100
    @Published var hp: Double = 100
    @Published var depthM: Double = 0
    @Published var bagCount: Int = 0
    @Published var bagCap: Int = 6
    @Published var bagValue: Int = 0
    @Published var message: String = ""
    @Published var lowO2: Bool = false
    @Published var ended: DiveEnd? = nil
    var catchNames: [String] = []
    var maxDepthThisDive: Double = 0
    var joy = CGVector(dx: 0, dy: 0)
    var attackQueued = false
    var particles = true
    @Published var paused = false
}

// MARK: - Species
struct Species {
    let name: String
    let body: UInt32
    let fin: UInt32
    var clown = false
    var glow = false
    let minD: Double, maxD: Double   // meters
    let value: Int
    let hp: Int
    let speed: Double
    let width: CGFloat
    let count: Int
    var hostile = false
    var protected = false
}

let SPECIES: [Species] = [
    Species(name: "小丑鱼", body: 0xFF8A3C, fin: 0xFF6A1F, clown: true, minD: 2, maxD: 14, value: 8, hp: 1, speed: 42, width: 52, count: 5),
    Species(name: "银梭鱼", body: 0xC9D8E2, fin: 0x9FB6C6, minD: 3, maxD: 18, value: 6, hp: 1, speed: 56, width: 50, count: 5),
    Species(name: "海鲈鱼", body: 0x7FA8C9, fin: 0x5B87AC, minD: 10, maxD: 32, value: 18, hp: 2, speed: 48, width: 64, count: 4),
    Species(name: "石斑鱼", body: 0xB08968, fin: 0x8A6A4E, minD: 22, maxD: 52, value: 35, hp: 3, speed: 30, width: 72, count: 3),
    Species(name: "海龟", body: 0x5E9C4F, fin: 0x4E8A42, minD: 8, maxD: 38, value: 0, hp: 99, speed: 26, width: 66, count: 2, protected: true),
    Species(name: "金枪鱼", body: 0x3E6FB0, fin: 0x2C5282, minD: 36, maxD: 72, value: 60, hp: 4, speed: 78, width: 84, count: 3),
    Species(name: "灯笼鱼", body: 0x2B4C8C, fin: 0x1D3565, glow: true, minD: 62, maxD: 104, value: 85, hp: 3, speed: 44, width: 58, count: 4),
    Species(name: "鲨鱼", body: 0x7E97A8, fin: 0x5F7A8C, minD: 30, maxD: 95, value: 160, hp: 9, speed: 88, width: 150, count: 2, hostile: true),
]

// MARK: - Scene
final class DiveScene: SKScene {
    static let worldW: CGFloat = 3600
    static let floorY: CGFloat = -1900
    static let depthScale: Double = 18   // points per meter

    let bridge: DiveBridge
    private let maxO2: Double
    private let harpoonPower: Int
    private let bagCap: Int
    private let speedMult: Double

    private let cam = SKCameraNode()
    private var tint: SKSpriteNode!
    private var diver: SKSpriteNode!
    private var diverVel = CGPoint.zero
    private var facing: CGFloat = 1
    private var fishes: [Fishy] = []
    private var harpoons: [(node: SKSpriteNode, vel: CGPoint, left: CGFloat)] = []
    private var lastTime: TimeInterval = 0
    private var harpoonCooldown: TimeInterval = 0
    private var invulnUntil: TimeInterval = 0
    private var alarmAt: TimeInterval = 0
    private var bubbleAt: TimeInterval = 0
    private var settleCheckAt: TimeInterval = 0
    private var hudAt: TimeInterval = 0
    private var started = false

    init(bridge: DiveBridge, maxO2: Double, harpoonPower: Int, bagCap: Int, speedMult: Double) {
        self.bridge = bridge
        self.maxO2 = maxO2
        self.harpoonPower = harpoonPower
        self.bagCap = bagCap
        self.speedMult = speedMult
        super.init(size: CGSize(width: 852, height: 393))
    }
    required init?(coder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.1, green: 0.45, blue: 0.75, alpha: 1)
        camera = cam
        addChild(cam)
        tint = SKSpriteNode(color: .black, size: size)
        tint.alpha = 0
        tint.zPosition = 50
        cam.addChild(tint)
        buildWorld()
        started = true
    }

    override func didChangeSize(_ oldSize: CGSize) {
        if tint != nil {
            tint.size = CGSize(width: size.width * 1.3, height: size.height * 1.3)
        }
    }

    private func buildWorld() {
        // Background: one painted texture (sky, islands, water gradient, sand)
        let bg = SKSpriteNode(texture: SKTexture(image: Self.makeBackground()))
        bg.size = CGSize(width: Self.worldW, height: 2400)
        bg.position = CGPoint(x: Self.worldW / 2, y: -700)
        bg.zPosition = -100
        addChild(bg)

        // Light rays in the shallows
        for i in 0..<6 {
            let ray = SKSpriteNode(color: .white, size: CGSize(width: 46, height: 760))
            ray.position = CGPoint(x: 300 + CGFloat(i) * 560, y: -360)
            ray.alpha = 0.055
            ray.zRotation = 0.28
            ray.zPosition = -90
            ray.run(.repeatForever(.sequence([.fadeAlpha(to: 0.1, duration: 2.6), .fadeAlpha(to: 0.04, duration: 2.6)])))
            addChild(ray)
        }
        // Seabed decor
        var rng = LCG(seed: 20261128)
        for _ in 0..<16 {
            let node = SKSpriteNode(texture: SKTexture(image: PixelArt.coral(pink: rng.next() > 0.5)))
            node.size = CGSize(width: 54, height: 44)
            node.position = CGPoint(x: 80 + CGFloat(rng.next()) * (Self.worldW - 160), y: Self.floorY + 22)
            node.zPosition = -50
            addChild(node)
        }
        for _ in 0..<18 {
            let node = SKSpriteNode(texture: SKTexture(image: PixelArt.seaweed()))
            node.size = CGSize(width: 40, height: 62)
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.position = CGPoint(x: 60 + CGFloat(rng.next()) * (Self.worldW - 120), y: Self.floorY)
            node.zPosition = -49
            node.run(.repeatForever(.sequence([.rotate(toAngle: 0.14, duration: 1.6), .rotate(toAngle: -0.14, duration: 1.6)])))
            addChild(node)
        }
        for _ in 0..<10 {
            let node = SKSpriteNode(texture: SKTexture(image: PixelArt.rock()))
            node.size = CGSize(width: 66, height: 24)
            node.position = CGPoint(x: 80 + CGFloat(rng.next()) * (Self.worldW - 160), y: Self.floorY + 10)
            node.zPosition = -48
            addChild(node)
        }
        // Boat at the surface
        let boatTex = SKTexture(image: PixelArt.boat())
        boatTex.filteringMode = .nearest
        let boat = SKSpriteNode(texture: boatTex)
        boat.size = CGSize(width: 250, height: 84)
        boat.position = CGPoint(x: 410, y: 26)
        boat.zPosition = 5
        boat.run(.repeatForever(.sequence([.moveBy(x: 0, y: 5, duration: 1.8), .moveBy(x: 0, y: -5, duration: 1.8)])))
        addChild(boat)
        let hint = SKLabelNode(fontNamed: "PingFangSC-Semibold")
        hint.text = "回到船边自动结算"
        hint.fontSize = 15
        hint.fontColor = .white
        hint.position = CGPoint(x: 410, y: 92)
        hint.zPosition = 6
        addChild(hint)

        // Diver
        let diverTex = SKTexture(image: PixelArt.diver())
        diverTex.filteringMode = .nearest
        diver = SKSpriteNode(texture: diverTex)
        diver.size = CGSize(width: 78, height: 33)
        diver.position = CGPoint(x: 470, y: -34)
        diver.zPosition = 10
        addChild(diver)

        // Fish
        var frng = LCG(seed: 777)
        for sp in SPECIES {
            for _ in 0..<sp.count {
                let node = makeFishNode(sp)
                let depthM = sp.minD + Double(frng.next()) * (sp.maxD - sp.minD)
                var x = 200 + CGFloat(frng.next()) * (Self.worldW - 400)
                if abs(x - 470) < 220 { x += 320 }
                node.position = CGPoint(x: x, y: CGFloat(-depthM * Self.depthScale))
                node.zPosition = 8
                addChild(node)
                fishes.append(Fishy(node: node, sp: sp, hp: sp.hp, bandMin: CGFloat(-sp.maxD * Self.depthScale), bandMax: CGFloat(-sp.minD * Self.depthScale), dir: frng.next() > 0.5 ? 1 : -1, dirT: Double(frng.next()) * 3))
                if sp.glow {
                    let glow = SKSpriteNode(color: UIColor(red: 1, green: 0.9, blue: 0.4, alpha: 0.35), size: CGSize(width: 60, height: 60))
                    glow.blendMode = .add
                    glow.zPosition = -1
                    node.addChild(glow)
                }
            }
        }
        AudioManager.shared.sfx("splash")
    }

    private func makeFishNode(_ sp: Species) -> SKSpriteNode {
        let img: UIImage
        if sp.name == "鲨鱼" { img = PixelArt.shark() }
        else if sp.protected { img = PixelArt.turtle() }
        else { img = PixelArt.fish(body: sp.body, fin: sp.fin, clown: sp.clown, glow: sp.glow) }
        let tex = SKTexture(image: img)
        tex.filteringMode = .nearest
        let node = SKSpriteNode(texture: tex)
        let aspect = img.size.height / max(img.size.width, 1)
        node.size = CGSize(width: sp.width, height: sp.width * aspect)
        return node
    }

    // MARK: - Update
    override func update(_ currentTime: TimeInterval) {
        guard started, bridge.ended == nil, !bridge.paused else { lastTime = currentTime; return }
        let dt = lastTime == 0 ? 0.016 : min(currentTime - lastTime, 0.05)
        lastTime = currentTime
        harpoonCooldown -= dt

        updateDiver(dt: dt, now: currentTime)
        updateFish(dt: dt, now: currentTime)
        updateHarpoons(dt: dt)
        updateOxygen(dt: dt, now: currentTime)
        updateCameraAndHUD(now: currentTime)

        if currentTime > settleCheckAt {
            settleCheckAt = currentTime + 0.25
            let p = diver.position
            if p.x > 220 && p.x < 620 && p.y > -64 {
                bridge.ended = .settled
                AudioManager.shared.sfx("coin")
            }
        }
    }

    private func updateDiver(dt: Double, now: TimeInterval) {
        let joy = bridge.joy
        if abs(joy.dx) > 0.12 { facing = joy.dx > 0 ? 1 : -1 }
        let maxSpeed = 218 * speedMult
        var vx = Double(joy.dx) * maxSpeed
        var vy = Double(joy.dy) * maxSpeed
        if abs(joy.dx) < 0.08 && abs(joy.dy) < 0.08 { vy = -15 }  // gentle sink
        diverVel.x += (CGFloat(vx) - diverVel.x) * min(1, dt * 7)
        diverVel.y += (CGFloat(vy) - diverVel.y) * min(1, dt * 7)
        var p = diver.position
        p.x += diverVel.x * CGFloat(dt)
        p.y += diverVel.y * CGFloat(dt)
        p.x = max(36, min(Self.worldW - 36, p.x))
        p.y = max(Self.floorY + 26, min(4, p.y))
        diver.position = p
        diver.xScale = facing
        diver.zRotation = max(-0.3, min(0.3, -diverVel.y / 900)) * facing

        if bridge.attackQueued {
            bridge.attackQueued = false
            fireHarpoon()
        }
        // Bubbles
        if bridge.particles && now > bubbleAt {
            bubbleAt = now + 0.35
            let b = SKSpriteNode(color: UIColor(white: 1, alpha: 0.5), size: CGSize(width: 6, height: 6))
            b.position = CGPoint(x: p.x + facing * 30, y: p.y + 8)
            b.zPosition = 9
            addChild(b)
            b.run(.sequence([.moveBy(x: CGFloat.random(in: -8...8), y: 130, duration: 1.1), .fadeOut(withDuration: 0.2), .removeFromParent()]))
        }
    }

    private func fireHarpoon() {
        guard harpoonCooldown <= 0 else { return }
        harpoonCooldown = 0.5
        let aim = Double(bridge.joy.dy)
        var vel = CGPoint(x: facing * 720, y: CGFloat(aim) * 320)
        let len = max(1, hypot(vel.x, vel.y))
        vel = CGPoint(x: vel.x / len * 720, y: vel.y / len * 720)
        let node = SKSpriteNode(color: UIColor(red: 0.9, green: 0.95, blue: 1, alpha: 1), size: CGSize(width: 30, height: 4))
        node.position = CGPoint(x: diver.position.x + facing * 34, y: diver.position.y + 2)
        node.zRotation = atan2(vel.y, vel.x)
        node.zPosition = 9
        addChild(node)
        harpoons.append((node, vel, 460))
        AudioManager.shared.sfx("shoot", volume: 0.6)
    }

    private func updateHarpoons(dt: Double) {
        for i in harpoons.indices.reversed() {
            var h = harpoons[i]
            h.node.position.x += h.vel.x * CGFloat(dt)
            h.node.position.y += h.vel.y * CGFloat(dt)
            h.left -= abs(h.vel.x) * CGFloat(dt)
            var consumed = h.left <= 0
            if !consumed {
                for f in fishes where !f.dead {
                    let dx = f.node.position.x - h.node.position.x
                    let dy = f.node.position.y - h.node.position.y
                    let tol: CGFloat = f.sp.name == "鲨鱼" ? 52 : 30
                    if dx * dx + dy * dy < tol * tol {
                        hitFish(f)
                        consumed = true
                        break
                    }
                }
            }
            if consumed {
                h.node.removeFromParent()
                harpoons.remove(at: i)
            } else {
                harpoons[i] = h
            }
        }
    }

    private func hitFish(_ f: Fishy) {
        if f.sp.protected {
            floatText("海龟是保护动物", at: f.node.position, color: .systemYellow)
            AudioManager.shared.sfx("hit", volume: 0.5)
            return
        }
        if bridge.bagCount >= bagCap {
            floatText("背包满了！回船卖掉再下潜", at: diver.position, color: .systemOrange)
            bridge.message = "背包满了，回船边结算"
            return
        }
        f.hp -= harpoonPower
        f.aggro = true
        flash(f.node)
        AudioManager.shared.sfx("hit")
        if f.hp <= 0 {
            f.dead = true
            bridge.bagCount += 1
            bridge.bagValue += f.sp.value
            bridge.catchNames.append(f.sp.name)
            floatText("\(f.sp.name) +\(f.sp.value)币", at: f.node.position, color: .systemGreen)
            AudioManager.shared.sfx("caught")
            AudioManager.shared.haptic(.light)
            let node = f.node
            node.run(.sequence([.move(to: diver.position, duration: 0.22), .fadeOut(withDuration: 0.08), .removeFromParent()]))
        }
    }

    private func updateFish(dt: Double, now: TimeInterval) {
        let dp = diver.position
        for f in fishes where !f.dead {
            f.dirT -= dt
            let toDiver = hypot(dp.x - f.node.position.x, dp.y - f.node.position.y)
            var desired = CGPoint(x: f.dir * CGFloat(f.sp.speed), y: 0)
            if f.sp.hostile && (f.aggro || toDiver < 330) {
                let dx = dp.x - f.node.position.x, dy = dp.y - f.node.position.y
                let l = max(1, hypot(dx, dy))
                desired = CGPoint(x: dx / l * CGFloat(f.sp.speed), y: dy / l * CGFloat(f.sp.speed))
                if toDiver < 46 && now > invulnUntil {
                    hurtDiver(16, from: f.node.position, now: now)
                }
            } else if f.aggro {
                // flee from diver
                let dx = f.node.position.x - dp.x, dy = f.node.position.y - dp.y
                let l = max(1, hypot(dx, dy))
                desired = CGPoint(x: dx / l * CGFloat(f.sp.speed) * 2.1, y: dy / l * CGFloat(f.sp.speed) * 2.1)
                if toDiver > 300 { f.aggro = false }
            } else if f.dirT <= 0 {
                f.dirT = Double.random(in: 1.5...4)
                f.dir = Double.random(in: 0...1) > 0.4 ? f.dir : -f.dir
                f.wanderY = CGFloat.random(in: -22...22)
            }
            f.vel.x += (desired.x - f.vel.x) * min(1, dt * 2.5)
            let targetY = desired.y + (f.sp.hostile && (f.aggro || toDiver < 330) ? 0 : f.wanderY)
            f.vel.y += (targetY - f.vel.y) * min(1, dt * 2.5)
            var p = f.node.position
            p.x += f.vel.x * CGFloat(dt)
            p.y += f.vel.y * CGFloat(dt)
            if p.x < 50 { p.x = 50; f.dir = 1 }
            if p.x > Self.worldW - 50 { p.x = Self.worldW - 50; f.dir = -1 }
            p.y = max(f.bandMin + 14, min(f.bandMax - 6, p.y))
            f.node.position = p
            if abs(f.vel.x) > 4 { f.node.xScale = f.vel.x > 0 ? -1 : 1 }  // art faces left
        }
        fishes.removeAll { $0.dead && $0.node.parent == nil }
    }

    private func hurtDiver(_ amount: Double, from pos: CGPoint, now: TimeInterval) {
        invulnUntil = now + 1.1
        bridge.hp = max(0, bridge.hp - amount)
        let dx = diver.position.x - pos.x, dy = diver.position.y - pos.y
        let l = max(1, hypot(dx, dy))
        diverVel = CGPoint(x: dx / l * 320, y: dy / l * 320)
        diver.run(.sequence([.colorize(with: .red, colorBlendFactor: 0.7, duration: 0.08), .colorize(withColorBlendFactor: 0, duration: 0.2)]))
        AudioManager.shared.sfx("hurt")
        AudioManager.shared.haptic(.heavy)
        if bridge.hp <= 0 {
            bridge.ended = .fainted
        }
    }

    private func updateOxygen(dt: Double, now: TimeInterval) {
        let depth = max(0, -Double(diver.position.y) / Self.depthScale)
        bridge.maxDepthThisDive = max(bridge.maxDepthThisDive, depth)
        if diver.position.y > -30 {
            bridge.o2 = min(maxO2, bridge.o2 + 16 * dt)
            if bridge.o2 > maxO2 * 0.55 && bridge.hp < 100 {
                bridge.hp = min(100, bridge.hp + 4 * dt)
            }
        } else {
            bridge.o2 = max(0, bridge.o2 - 1.5 * (1 + depth / 110) * dt)
        }
        let wasLow = bridge.lowO2
        bridge.lowO2 = bridge.o2 <= maxO2 * 0.25
        if bridge.lowO2 && now > alarmAt {
            alarmAt = now + 2.2
            AudioManager.shared.sfx("alarm", volume: 0.5)
            if !wasLow { bridge.message = "氧气不足！快回到水面" }
        }
        if bridge.o2 <= 0 {
            bridge.hp = max(0, bridge.hp - 9 * dt)
            if bridge.hp <= 0 { bridge.ended = .fainted }
        }
    }

    private func updateCameraAndHUD(now: TimeInterval) {
        let p = diver.position
        var cx = p.x
        var cy = p.y
        if size.width < Self.worldW { cx = max(size.width / 2, min(Self.worldW - size.width / 2, cx)) } else { cx = Self.worldW / 2 }
        cy = max(Self.floorY - 40 + size.height / 2, min(430 - size.height / 2, cy))
        cam.position = CGPoint(x: cx, y: cy)
        let depth = max(0, -Double(p.y) / Self.depthScale)
        tint.alpha = CGFloat(min(0.5, max(0, (depth - 28) / 150)))
        if now > hudAt {
            hudAt = now + 0.1
            bridge.depthM = depth
        }
    }

    private func flash(_ node: SKSpriteNode) {
        node.run(.sequence([.colorize(with: .white, colorBlendFactor: 0.85, duration: 0.05), .colorize(withColorBlendFactor: 0, duration: 0.15)]))
    }

    private func floatText(_ text: String, at pos: CGPoint, color: UIColor) {
        let label = SKLabelNode(fontNamed: "PingFangSC-Semibold")
        label.text = text
        label.fontSize = 17
        label.fontColor = color
        label.position = CGPoint(x: pos.x, y: pos.y + 30)
        label.zPosition = 30
        addChild(label)
        label.run(.sequence([.group([.moveBy(x: 0, y: 44, duration: 0.9), .fadeOut(withDuration: 0.9)]), .removeFromParent()]))
    }

    static func makeBackground() -> UIImage {
        let size = CGSize(width: 1024, height: 720)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            // sky (top 30%)
            let sky = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [UIColor(red: 0.62, green: 0.9, blue: 1, alpha: 1).cgColor, UIColor(red: 0.85, green: 0.98, blue: 1, alpha: 1).cgColor] as CFArray, locations: [0, 1])!
            cg.drawLinearGradient(sky, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: size.height * 0.3), options: [])
            // sun glow
            cg.setFillColor(UIColor(red: 1, green: 0.95, blue: 0.7, alpha: 0.8).cgColor)
            cg.fillEllipse(in: CGRect(x: 90, y: 26, width: 90, height: 90))
            // islands silhouettes at waterline (~y 205)
            cg.setFillColor(UIColor(red: 0.16, green: 0.45, blue: 0.42, alpha: 1).cgColor)
            cg.fillEllipse(in: CGRect(x: -120, y: 168, width: 420, height: 90))
            cg.fillEllipse(in: CGRect(x: 700, y: 158, width: 460, height: 100))
            cg.setFillColor(UIColor(red: 0.22, green: 0.58, blue: 0.5, alpha: 1).cgColor)
            cg.fillEllipse(in: CGRect(x: -60, y: 182, width: 300, height: 70))
            cg.fillEllipse(in: CGRect(x: 780, y: 176, width: 320, height: 76))
            // water gradient
            let water = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
                UIColor(red: 0.25, green: 0.78, blue: 0.93, alpha: 1).cgColor,
                UIColor(red: 0.08, green: 0.5, blue: 0.85, alpha: 1).cgColor,
                UIColor(red: 0.03, green: 0.28, blue: 0.62, alpha: 1).cgColor,
                UIColor(red: 0.01, green: 0.12, blue: 0.36, alpha: 1).cgColor,
            ] as CFArray, locations: [0, 0.35, 0.7, 1])!
            cg.saveGState()
            cg.beginPath()
            cg.move(to: CGPoint(x: 0, y: size.height * 0.3))
            cg.addLine(to: CGPoint(x: size.width, y: size.height * 0.3))
            cg.addLine(to: CGPoint(x: size.width, y: size.height))
            cg.addLine(to: CGPoint(x: 0, y: size.height))
            cg.closePath()
            cg.clip()
            cg.drawLinearGradient(water, start: CGPoint(x: 0, y: size.height * 0.3), end: CGPoint(x: 0, y: size.height), options: [])
            cg.restoreGState()
            // sand floor
            cg.setFillColor(UIColor(red: 0.93, green: 0.86, blue: 0.64, alpha: 1).cgColor)
            cg.fill(CGRect(x: 0, y: size.height - 16, width: size.width, height: 16))
        }
    }
}

final class Fishy {
    let node: SKSpriteNode
    let sp: Species
    var hp: Int
    var vel = CGPoint.zero
    var dir: Double
    var dirT: Double
    var aggro = false
    var dead = false
    var wanderY: CGFloat = 0
    let bandMin: CGFloat
    let bandMax: CGFloat
    init(node: SKSpriteNode, sp: Species, hp: Int, bandMin: CGFloat, bandMax: CGFloat, dir: Double, dirT: Double) {
        self.node = node; self.sp = sp; self.hp = hp; self.bandMin = bandMin; self.bandMax = bandMax; self.dir = dir; self.dirT = dirT
    }
}

struct LCG {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double((state >> 33) & 0xFFFFFF) / Double(0x1000000)
    }
}
