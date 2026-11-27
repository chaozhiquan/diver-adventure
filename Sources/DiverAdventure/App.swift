import SwiftUI
import AVFoundation

// MARK: - Settings
final class SettingsStore: ObservableObject {
    @Published var music: Bool { didSet { UserDefaults.standard.set(music, forKey: "set_music") } }
    @Published var sfx: Bool { didSet { UserDefaults.standard.set(sfx, forKey: "set_sfx") } }
    @Published var haptics: Bool { didSet { UserDefaults.standard.set(haptics, forKey: "set_haptics") } }
    @Published var particles: Bool { didSet { UserDefaults.standard.set(particles, forKey: "set_particles") } }
    init() {
        let d = UserDefaults.standard
        music = d.object(forKey: "set_music") as? Bool ?? true
        sfx = d.object(forKey: "set_sfx") as? Bool ?? true
        haptics = d.object(forKey: "set_haptics") as? Bool ?? true
        particles = d.object(forKey: "set_particles") as? Bool ?? true
    }
    func reset() { music = true; sfx = true; haptics = true; particles = true }
}

// MARK: - Player profile: coins, upgrades, records (persisted)
final class ProfileStore: ObservableObject {
    @Published var coins: Int { didSet { UserDefaults.standard.set(coins, forKey: "p_coins") } }
    @Published var oxygenLv: Int { didSet { UserDefaults.standard.set(oxygenLv, forKey: "p_o2") } }
    @Published var harpoonLv: Int { didSet { UserDefaults.standard.set(harpoonLv, forKey: "p_harp") } }
    @Published var bagLv: Int { didSet { UserDefaults.standard.set(bagLv, forKey: "p_bag") } }
    @Published var finsLv: Int { didSet { UserDefaults.standard.set(finsLv, forKey: "p_fins") } }
    @Published var bestDepth: Double { didSet { UserDefaults.standard.set(bestDepth, forKey: "p_depth") } }
    @Published var totalEarned: Int { didSet { UserDefaults.standard.set(totalEarned, forKey: "p_earned") } }
    @Published var dives: Int { didSet { UserDefaults.standard.set(dives, forKey: "p_dives") } }

    static let oxygenCaps: [Double] = [100, 140, 190, 250]
    static let oxygenPrices: [Int] = [0, 150, 350, 700]
    static let harpoonDmg: [Int] = [1, 2, 3]
    static let harpoonPrices: [Int] = [0, 200, 500]
    static let bagCaps: [Int] = [6, 9, 13, 18]
    static let bagPrices: [Int] = [0, 120, 300, 600]
    static let finsMult: [Double] = [1.0, 1.18, 1.38]
    static let finsPrices: [Int] = [0, 150, 400]

    init() {
        let d = UserDefaults.standard
        coins = d.integer(forKey: "p_coins")
        oxygenLv = d.integer(forKey: "p_o2")
        harpoonLv = d.integer(forKey: "p_harp")
        bagLv = d.integer(forKey: "p_bag")
        finsLv = d.integer(forKey: "p_fins")
        bestDepth = d.double(forKey: "p_depth")
        totalEarned = d.integer(forKey: "p_earned")
        dives = d.integer(forKey: "p_dives")
    }
    var maxO2: Double { Self.oxygenCaps[oxygenLv] }
    var harpoonPower: Int { Self.harpoonDmg[harpoonLv] }
    var bagCap: Int { Self.bagCaps[bagLv] }
    var speedMult: Double { Self.finsMult[finsLv] }
}

// MARK: - Audio
final class AudioManager {
    static let shared = AudioManager()
    var settings: SettingsStore?
    private var bgmPlayer: AVAudioPlayer?
    private var sfxPlayers: [AVAudioPlayer] = []

    func startBGM() {
        guard settings?.music ?? true, bgmPlayer == nil else { return }
        guard let url = Bundle.module.url(forResource: "bgm", withExtension: "wav") else { return }
        bgmPlayer = try? AVAudioPlayer(contentsOf: url)
        bgmPlayer?.numberOfLoops = -1
        bgmPlayer?.volume = 0.5
        bgmPlayer?.play()
    }
    func stopBGM() { bgmPlayer?.stop(); bgmPlayer = nil }
    func refreshBGM() { if settings?.music == true { startBGM() } else { stopBGM() } }
    func sfx(_ name: String, volume: Float = 0.9) {
        guard settings?.sfx ?? true else { return }
        guard let url = Bundle.module.url(forResource: name, withExtension: "wav") else { return }
        guard let p = try? AVAudioPlayer(contentsOf: url) else { return }
        p.volume = volume
        p.play()
        sfxPlayers.append(p)
        if sfxPlayers.count > 8 { sfxPlayers.removeFirst() }
    }
    func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard settings?.haptics ?? true else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

// MARK: - Game session (owns bridge + scene so restart rebuilds both)
final class GameSession: ObservableObject {
    @Published var bridge: DiveBridge
    let scene: DiveScene
    init(profile: ProfileStore) {
        let b = DiveBridge()
        b.maxO2 = profile.maxO2
        b.o2 = profile.maxO2
        b.bagCap = profile.bagCap
        bridge = b
        scene = DiveScene(bridge: b, maxO2: profile.maxO2, harpoonPower: profile.harpoonPower, bagCap: profile.bagCap, speedMult: profile.speedMult)
        scene.scaleMode = .resizeFill
    }
}

enum AppScreen { case splash, menu, game }

@main
struct DiverApp: App {
    @StateObject private var settings = SettingsStore()
    @StateObject private var profile = ProfileStore()
    @State private var screen: AppScreen = .splash

    var body: some Scene {
        WindowGroup {
            ZStack {
                switch screen {
                case .splash:
                    SplashView { screen = .menu }
                case .menu:
                    MenuView { screen = .game }
                case .game:
                    GamePlayView(profile: profile) { screen = .menu }
                }
            }
            .environmentObject(settings)
            .environmentObject(profile)
            .onAppear {
                AudioManager.shared.settings = settings
                AudioManager.shared.startBGM()
            }
        }
    }
}
