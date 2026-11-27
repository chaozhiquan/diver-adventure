import SwiftUI
import SpriteKit

private let brand = Color(red: 0.14, green: 0.42, blue: 0.99)
private let ink = Color(red: 0.09, green: 0.14, blue: 0.24)
private let gold = Color(red: 1.0, green: 0.72, blue: 0.1)

// MARK: - Splash
struct SplashView: View {
    let onDone: () -> Void
    @State private var shown = false
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.8, blue: 0.95), Color(red: 0.02, green: 0.25, blue: 0.6)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 14) {
                Image(uiImage: PixelArt.diver())
                    .resizable().scaledToFit().frame(width: 190)
                    .offset(y: shown ? -6 : 8)
                Text("深海渔夫")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1, green: 0.8, blue: 0.15))
                    .shadow(color: .black.opacity(0.35), radius: 4, y: 3)
                Text("潮之圈工作室出品")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
            }
            .opacity(shown ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { shown = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) { onDone() }
        }
        .onTapGesture { onDone() }
    }
}

// MARK: - Menu (sea surface, Dave-style)
struct MenuView: View {
    let onStart: () -> Void
    @EnvironmentObject var profile: ProfileStore
    @State private var showShop = false
    @State private var showSettings = false
    @State private var showHow = false
    @State private var bob = false

    var body: some View {
        ZStack {
            // sky + sea
            VStack(spacing: 0) {
                LinearGradient(colors: [Color(red: 0.55, green: 0.87, blue: 1), Color(red: 0.85, green: 0.98, blue: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 150)
                LinearGradient(colors: [Color(red: 0.2, green: 0.72, blue: 0.9), Color(red: 0.03, green: 0.35, blue: 0.75)], startPoint: .top, endPoint: .bottom)
            }
            .ignoresSafeArea()
            // islands
            HStack {
                Ellipse().fill(Color(red: 0.18, green: 0.5, blue: 0.45)).frame(width: 300, height: 84).offset(x: -70, y: -118)
                Spacer()
                Ellipse().fill(Color(red: 0.2, green: 0.55, blue: 0.48)).frame(width: 340, height: 96).offset(x: 80, y: -122)
            }
            // boat
            Image(uiImage: PixelArt.boat())
                .resizable().scaledToFit().frame(width: 300)
                .offset(x: -170, y: bob ? -34 : -26)
            // title
            VStack(spacing: 2) {
                Text("潜 水 员")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.05, green: 0.4, blue: 0.35))
                    .tracking(6)
                Text("深海渔夫")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundColor(gold)
                    .shadow(color: Color(red: 0.6, green: 0.35, blue: 0), radius: 0, x: 3, y: 3)
                    .shadow(color: .black.opacity(0.25), radius: 6, y: 4)
                Text("潜得越深，鱼越值钱")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.4), radius: 3, y: 1)
            }
            .offset(y: -88)
            // stats
            VStack(alignment: .leading, spacing: 4) {
                Label("金币 \(profile.coins)", systemImage: "dollarsign.circle.fill")
                Label("最深下潜 \(Int(profile.bestDepth)) 米", systemImage: "arrow.down.circle.fill")
                Label("累计收入 \(profile.totalEarned) 币 · 共 \(profile.dives) 次下潜", systemImage: "chart.line.uptrend.xyaxis")
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white)
            .padding(10)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 12))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(14)
            // buttons
            VStack(spacing: 10) {
                Button(action: onStart) {
                    Text("开始潜水")
                        .font(.system(size: 21, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(width: 230, height: 52)
                        .background(brand, in: RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                }
                HStack(spacing: 10) {
                    menuSmallButton("装备商店", icon: "wrench.and.screwdriver.fill") { showShop = true }
                    menuSmallButton("玩法说明", icon: "questionmark.circle.fill") { showHow = true }
                    menuSmallButton("设置", icon: "gearshape.fill") { showSettings = true }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 26)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { bob = true }
            AudioManager.shared.refreshBGM()
        }
        .sheet(isPresented: $showShop) { ShopView().environmentObject(profile) }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showHow) { HowToView() }
    }

    private func menuSmallButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(ink)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

// MARK: - Shop
struct ShopView: View {
    @EnvironmentObject var profile: ProfileStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section {
                    row(title: "氧气瓶", desc: "氧气上限 \(Int(ProfileStore.oxygenCaps[profile.oxygenLv]))", level: profile.oxygenLv, max: 3, price: nextPrice(ProfileStore.oxygenPrices, profile.oxygenLv)) {
                        if buy(ProfileStore.oxygenPrices, profile.oxygenLv) { profile.oxygenLv += 1 }
                    }
                    row(title: "鱼叉", desc: "威力 \(ProfileStore.harpoonDmg[profile.harpoonLv])（大鱼要多扎几下）", level: profile.harpoonLv, max: 2, price: nextPrice(ProfileStore.harpoonPrices, profile.harpoonLv)) {
                        if buy(ProfileStore.harpoonPrices, profile.harpoonLv) { profile.harpoonLv += 1 }
                    }
                    row(title: "渔获背包", desc: "能装 \(ProfileStore.bagCaps[profile.bagLv]) 条鱼", level: profile.bagLv, max: 3, price: nextPrice(ProfileStore.bagPrices, profile.bagLv)) {
                        if buy(ProfileStore.bagPrices, profile.bagLv) { profile.bagLv += 1 }
                    }
                    row(title: "脚蹼", desc: "游泳速度 +\(Int((ProfileStore.finsMult[profile.finsLv] - 1) * 100))%", level: profile.finsLv, max: 2, price: nextPrice(ProfileStore.finsPrices, profile.finsLv)) {
                        if buy(ProfileStore.finsPrices, profile.finsLv) { profile.finsLv += 1 }
                    }
                } header: {
                    Text("金币：\(profile.coins)")
                } footer: {
                    Text("潜水抓鱼回船边自动卖掉换金币，金币用来升级装备，潜得更深。")
                }
            }
            .navigationTitle("装备商店")
            .toolbar { Button("完成") { dismiss() } }
        }
    }
    private func nextPrice(_ prices: [Int], _ lv: Int) -> Int? { lv + 1 < prices.count ? prices[lv + 1] : nil }
    private func buy(_ prices: [Int], _ lv: Int) -> Bool {
        guard let p = nextPrice(prices, lv), profile.coins >= p else { return false }
        profile.coins -= p
        AudioManager.shared.sfx("coin")
        return true
    }
    private func row(title: String, desc: String, level: Int, max: Int, price: Int?, action: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(ink)
                Text(desc).font(.system(size: 13)).foregroundColor(.secondary)
                HStack(spacing: 4) {
                    ForEach(0...max, id: \.self) { i in
                        Circle().fill(i <= level ? gold : Color.gray.opacity(0.3)).frame(width: 8, height: 8)
                    }
                }
            }
            Spacer()
            if let price {
                Button("\(price) 币升级") { action() }
                    .font(.system(size: 14, weight: .bold))
                    .buttonStyle(.borderedProminent)
                    .disabled(profile.coins < price)
            } else {
                Text("已满级").font(.system(size: 13, weight: .bold)).foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Settings
struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section("声音与反馈") {
                    Toggle("背景音乐", isOn: $settings.music)
                    Toggle("音效", isOn: $settings.sfx)
                    Toggle("震动反馈", isOn: $settings.haptics)
                }
                Section("画面") {
                    Toggle("粒子特效（气泡）", isOn: $settings.particles)
                }
                Section {
                    Button("恢复默认设置", role: .destructive) { settings.reset() }
                }
            }
            .navigationTitle("设置")
            .toolbar { Button("完成") { dismiss() } }
            .onChange(of: settings.music) { _ in AudioManager.shared.refreshBGM() }
        }
    }
}

// MARK: - How to play
struct HowToView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    how("1 · 下潜", "从船边入水，左手摇杆游泳，越往下鱼越值钱，但氧气消耗也越快。")
                    how("2 · 抓鱼", "点右下鱼叉按钮射鱼。小鱼一叉搞定，大鱼和金枪鱼要多扎几下；鲨鱼会咬人，惹它之前想清楚。")
                    how("3 · 氧气", "氧气不够会有警报，赶紧回到水面补充。氧气耗尽会掉血，血空了会被救上船，但要损失一半渔获。")
                    how("4 · 卖鱼", "游回船边就自动结算卖鱼。金币去装备商店升级氧气瓶、鱼叉、背包和脚蹼。")
                    how("5 · 小提示", "海龟是保护动物，扎不动的。深海的灯笼鱼很值钱，但要先把氧气瓶升上去。")
                }
                .padding(18)
            }
            .navigationTitle("玩法说明")
            .toolbar { Button("完成") { dismiss() } }
        }
    }
    private func how(_ t: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(t).font(.system(size: 16, weight: .bold)).foregroundColor(ink)
            Text(b).font(.system(size: 14)).foregroundColor(.secondary)
        }
    }
}

// MARK: - Gameplay
struct GamePlayView: View {
    let profile: ProfileStore
    let onExit: () -> Void
    @EnvironmentObject var settings: SettingsStore
    @State private var session: GameSession
    @State private var sessionID = UUID()
    @State private var showSettings = false

    init(profile: ProfileStore, onExit: @escaping () -> Void) {
        self.profile = profile
        self.onExit = onExit
        _session = State(initialValue: GameSession(profile: profile))
    }

    private var bridge: DiveBridge { session.bridge }

    var body: some View {
        ZStack {
            SpriteView(scene: session.scene)
                .id(sessionID)
                .ignoresSafeArea()
            HUDView(bridge: bridge, onPause: { bridge.paused = true })
            // joystick + harpoon
            VStack {
                Spacer()
                HStack {
                    JoystickView(bridge: bridge)
                    Spacer()
                    Button {
                        bridge.attackQueued = true
                    } label: {
                        VStack(spacing: 1) {
                            Image(systemName: "scope").font(.system(size: 24, weight: .bold))
                            Text("鱼叉").font(.system(size: 12, weight: .heavy))
                        }
                        .foregroundColor(.white)
                        .frame(width: 78, height: 78)
                        .background(Color(red: 0.95, green: 0.45, blue: 0.1).opacity(0.92), in: Circle())
                        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 18)
            }
            if bridge.lowO2 && bridge.ended == nil {
                RoundedRectangle(cornerRadius: 0)
                    .stroke(Color.red.opacity(0.65), lineWidth: 6)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
            if bridge.paused && bridge.ended == nil {
                pauseOverlay
            }
            if let end = bridge.ended {
                SettlementView(end: end, bridge: bridge, onAgain: restart, onMenu: onExit)
            }
        }
        .onAppear { bridge.particles = settings.particles }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private func restart() {
        session = GameSession(profile: profile)
        session.bridge.particles = settings.particles
        sessionID = UUID()
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 12) {
                Text("暂停").font(.system(size: 24, weight: .heavy)).foregroundColor(.white)
                pauseButton("继续潜水") { bridge.paused = false }
                pauseButton("设置") { showSettings = true }
                pauseButton("回主界面") { onExit() }
            }
        }
    }
    private func pauseButton(_ t: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(t).font(.system(size: 16, weight: .bold)).foregroundColor(ink)
                .frame(width: 190, height: 46)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 13))
        }
    }
}

// MARK: - HUD
struct HUDView: View {
    @ObservedObject var bridge: DiveBridge
    let onPause: () -> Void
    var body: some View {
        VStack {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    bar(label: "氧气", value: bridge.o2 / max(bridge.maxO2, 1), color: bridge.lowO2 ? .red : Color(red: 0.3, green: 0.8, blue: 1))
                    bar(label: "体力", value: bridge.hp / 100, color: Color(red: 0.35, green: 0.85, blue: 0.45))
                }
                .frame(width: 168)
                Spacer()
                if !bridge.message.isEmpty {
                    Text(bridge.message)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Color.black.opacity(0.55), in: Capsule())
                }
                Spacer()
                HStack(spacing: 8) {
                    Text("渔获 \(bridge.bagCount)/\(bridge.bagCap) · \(bridge.bagValue)币")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(Color.black.opacity(0.45), in: Capsule())
                    Button(action: onPause) {
                        Image(systemName: "pause.fill")
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(Color.black.opacity(0.45), in: Circle())
                    }
                }
            }
            Spacer()
            // depth meter (right side)
            HStack {
                Spacer()
                VStack(spacing: 3) {
                    Text("\(Int(bridge.depthM))m")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(.white)
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.25)).frame(width: 6, height: 110)
                        Circle().fill(gold).frame(width: 12, height: 12)
                            .offset(y: CGFloat(min(bridge.depthM, 105)) / 105 * 104)
                    }
                    Text("105m").font(.system(size: 9)).foregroundColor(.white.opacity(0.8))
                }
                .padding(8)
                .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 10))
            }
            Spacer().frame(height: 96)
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
    }
    private func bar(label: String, value: Double, color: Color) -> some View {
        HStack(spacing: 6) {
            Text(label).font(.system(size: 11, weight: .bold)).foregroundColor(.white).frame(width: 28, alignment: .leading)
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(Color.black.opacity(0.4)).frame(height: 10)
                RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 128 * CGFloat(max(0, min(1, value))), height: 10)
            }
        }
    }
}

// MARK: - Settlement
struct SettlementView: View {
    let end: DiveEnd
    @ObservedObject var bridge: DiveBridge
    let onAgain: () -> Void
    let onMenu: () -> Void
    @EnvironmentObject var profile: ProfileStore
    @State private var gained = 0
    @State private var applied = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 12) {
                Text(end == .settled ? "满载而归！" : "被救上船了")
                    .font(.system(size: 26, weight: .heavy)).foregroundColor(ink)
                if end == .fainted {
                    Text("氧气耗尽，渔获损失了一半").font(.system(size: 13)).foregroundColor(.secondary)
                }
                Text("最深下潜 \(Int(bridge.maxDepthThisDive)) 米")
                    .font(.system(size: 14, weight: .semibold)).foregroundColor(.secondary)
                if bridge.catchNames.isEmpty {
                    Text("这次没抓到鱼，再接再厉").font(.system(size: 14)).foregroundColor(.secondary)
                } else {
                    let counts = Dictionary(grouping: bridge.catchNames, by: { $0 }).mapValues { $0.count }
                    VStack(spacing: 3) {
                        ForEach(counts.sorted(by: { $0.key < $1.key }), id: \.key) { name, n in
                            Text("\(name) × \(n)").font(.system(size: 14, weight: .medium)).foregroundColor(ink)
                        }
                    }
                }
                Text("卖得 \(gained) 金币")
                    .font(.system(size: 20, weight: .heavy)).foregroundColor(Color(red: 0.85, green: 0.55, blue: 0))
                HStack(spacing: 10) {
                    Button(action: onMenu) {
                        Text("回主界面").font(.system(size: 15, weight: .bold)).foregroundColor(ink)
                            .frame(width: 120, height: 46)
                            .background(Color.gray.opacity(0.15), in: RoundedRectangle(cornerRadius: 13))
                    }
                    Button(action: onAgain) {
                        Text("再潜一次").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                            .frame(width: 120, height: 46)
                            .background(brand, in: RoundedRectangle(cornerRadius: 13))
                    }
                }
            }
            .padding(24)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 22))
            .shadow(radius: 16)
            .padding(.horizontal, 90)
        }
        .onAppear {
            guard !applied else { return }
            applied = true
            let g = end == .settled ? bridge.bagValue : bridge.bagValue / 2
            gained = g
            profile.coins += g
            profile.totalEarned += g
            profile.dives += 1
            profile.bestDepth = max(profile.bestDepth, bridge.maxDepthThisDive)
        }
    }
}

// MARK: - Joystick
struct JoystickView: View {
    let bridge: DiveBridge
    @State private var knob = CGSize.zero
    var body: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.14)).frame(width: 116, height: 116)
            Circle().stroke(Color.white.opacity(0.35), lineWidth: 2).frame(width: 116, height: 116)
            Circle().fill(Color.white.opacity(0.45)).frame(width: 52, height: 52)
                .offset(knob)
        }
        .gesture(
            DragGesture()
                .onChanged { v in
                    let dx = max(-45, min(45, v.translation.width))
                    let dy = max(-45, min(45, v.translation.height))
                    knob = CGSize(width: dx, height: dy)
                    bridge.joy = CGVector(dx: dx / 45, dy: -dy / 45)
                }
                .onEnded { _ in
                    knob = .zero
                    bridge.joy = CGVector(dx: 0, dy: 0)
                }
        )
    }
}
