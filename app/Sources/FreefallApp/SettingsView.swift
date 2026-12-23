import FreefallClient
import FreefallCore
import SwiftUI

/// Settings: 700 x 520, sidebar + grouped forms.
struct SettingsView: View {
    enum Pane: String, CaseIterable, Identifiable {
        case general = "General", voice = "Voice", models = "Models", safety = "Safety", shortcuts = "Shortcuts", privacy = "Privacy", about = "About"
        var id: String { rawValue }
        var icon: (String, Color) {
            switch self {
            case .general: return ("gearshape.fill", .gray)
            case .voice: return ("mic.fill", P.canopy)
            case .models: return ("cpu", P.sky)
            case .safety: return ("shield.fill", P.hold)
            case .shortcuts: return ("command", .gray)
            case .privacy: return ("lock.fill", P.landed)
            case .about: return ("info", .gray)
            }
        }
    }

    @ObservedObject var state: AppState
    @ViewState var pane: Pane? = .general
    @StateObject var mic = MicrophonePermission()
    @StateObject var appNotes = AppNotesModel()
    @ViewState var reportNote: String?
    @ViewState var noteApp = ""
    @ViewState var noteText = ""
    /// The app whose notes Remove is about to delete (asks first).
    @ViewState var removeNotesApp: String?

    var body: some View {
        NavigationSplitView {
            List(Pane.allCases, selection: $pane) { p in
                Label {
                    Text(zh(p.rawValue)).font(T.body)
                } icon: {
                    Image(systemName: p.icon.0).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(RoundedRectangle(cornerRadius: 5).fill(p.icon.1.opacity(0.85)))
                }
                .tag(p)
            }
            .navigationSplitViewColumnWidth(170)
        } detail: {
            Group {
                switch pane ?? .general {
                case .general: general
                case .models: models
                case .safety: safety
                case .privacy: privacy
                case .shortcuts: shortcuts
                case .voice: voice
                case .about: about
                }
            }
            .formStyle(.grouped)
            .toggleStyle(CanopySwitch())
            .safeAreaInset(edge: .top, spacing: 0) {
                Text(zh((pane ?? .general).rawValue)).font(T.title).foregroundStyle(P.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.top, 14)
            }
        }
        .tint(P.canopy)
        .frame(width: 720, height: 540)
    }

    var general: some View {
        Form {
            Section(header: FormHeader(zh("Behaviour"))) {
                LabeledContent(zh("Input mode")) {
                    ModeSegments(mode: $state.mode, driveAllowed: state.driveConsent).frame(width: 320)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(zh("Speed")).accessibilityHidden(true)
                        Spacer()
                        Text(zh("Careful")).font(T.caption).foregroundStyle(P.ink3)
                        Slider(value: $state.speed, in: 0...1, step: 0.5).frame(width: 150)
                            .accessibilityLabel(zh("Speed"))
                        Text(zh("Fast")).font(T.caption).foregroundStyle(P.ink3)
                    }
                    Text(zh("Careful waits for the screen to settle after every step.")).font(T.callout).foregroundStyle(P.ink2)
                }
                Toggle(zh("Show the buddy"), isOn: $state.showBuddy)
                Toggle(zh("Follow my cursor when idle"), isOn: $state.followCursor)
            }
            Section(header: FormHeader(zh("Drawing on screen"))) {
                Toggle(isOn: $state.drawingOn) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(zh("Let Freefall draw on my screen"))
                        Text(zh("Boxes, arrows, numbered steps, notes and written answers. Esc clears them; click one to dismiss it."))
                            .font(T.callout).foregroundStyle(P.ink2)
                    }
                }
                Toggle(isOn: $state.drawingsVisible) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(zh("Let the model see its drawings"))
                        Text(zh("On: the drawings are in the screenshots, so the model can check where it drew. Private mode never includes them."))
                            .font(T.callout).foregroundStyle(P.ink2)
                    }
                }
                Picker(zh("Pointer speed"), selection: $state.cursorSpeed) {
                    Text(zh("Slow")).tag(Theme.Buddy.Speed.slow)
                    Text(zh("Normal")).tag(Theme.Buddy.Speed.normal)
                    Text(zh("Fast")).tag(Theme.Buddy.Speed.fast)
                }
                .pickerStyle(.segmented)
            }
            startupSection
            safetySection
            brainSection
            Section(header: FormHeader(zh("Setup"))) {
                LabeledContent(zh("Onboarding")) {
                    Button(zh("Run onboarding again")) { state.runOnboarding() }
                        .accessibilityHint("Opens the first-run setup from the start. Your settings and consent stay.")
                }
            }
        }
    }

    var safetySection: some View {
        Section(header: FormHeader(zh("Safety"))) {
            Toggle(isOn: $state.confirmRisky) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(zh("Ask before sending, deleting, paying or entering a password"))
                    Text("关闭后，仅在退出应用或关闭窗口/标签页前询问确认。").font(T.callout).foregroundStyle(P.ink2)
                }
            }
            Stepper(value: $state.countdown, in: 1...10) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack { Text(zh("Countdown")); Spacer(); Text("\(state.countdown) 秒").font(T.mono.monospacedDigit()).foregroundStyle(P.ink2) }
                    Text(zh("How long a confirmation waits. If you don't choose Now, Freefall does not do it.")).font(T.callout).foregroundStyle(P.ink2)
                }
            }
            Toggle(isOn: $state.driveConsent) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(zh("Allow Drive mode"))
                    Text(zh("Drive uses your real mouse and keyboard. Press Esc twice to stop.")).font(T.callout).foregroundStyle(P.ink2)
                }
            }
            LabeledContent(zh("Stop")) { Text(zh("Esc twice, always on")).foregroundStyle(P.ink2) }
            VStack(alignment: .leading, spacing: 4) {
                Picker(zh("Pointer tolerance"), selection: $state.pointerTolerance) {
                    ForEach(PointerTolerance.allCases, id: \.self) { Text(L10n.pointerToleranceTitle($0)).tag($0) }
                }
                .pickerStyle(.segmented)
                Text(L10n.pointerToleranceNote(state.pointerTolerance)).font(T.callout).foregroundStyle(P.ink2)
            }
        }
    }

    var brainSection: some View {
        Section(header: FormHeader(zh("Brain"))) {
            LabeledContent("本地大脑地址") {
                HStack(spacing: 8) {
                    statusDot
                    TextField("", text: $state.brainURL).font(T.mono).textFieldStyle(.roundedBorder).frame(width: 230)
                    if case .unreachable = state.status { Button(zh("Retry")) { state.connect() } }
                }
            }
            if let note = state.brainNote {
                Text(L10n.localizeNotice(note)).font(T.callout).foregroundStyle(P.ink2).textSelection(.enabled)
            }
            Toggle(isOn: $state.autoStartBrain) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(zh("Start the brain automatically"))
                    Text(zh("When nothing answers at a local brain URL, Freefall starts one with your model and keys."))
                        .font(T.callout).foregroundStyle(P.ink2)
                }
            }
            LabeledContent(zh("Provider and model")) {
                HStack(spacing: 6) {
                    Picker("", selection: Binding(get: { state.provider }, set: { name in
                        state.provider = name
                        state.model = ModelChoice.preselectedModel(provider: name)
                        if let acct = BrainLaunch.provider(named: name).keyAccount {
                            keyAccount = acct
                        }
                        inlineKeyDraft = KeychainDraft()
                        state.brainSettingsChanged()
                    })) {
                        ForEach(BrainLaunch.providers, id: \.name) { Text(L10n.providerName($0.name)).tag($0.name) }
                    }.labelsHidden().frame(width: 155)
                    TextField("", text: $state.model, prompt: Text("输入模型 ID"))
                        .labelsHidden().font(T.mono).textFieldStyle(.roundedBorder).frame(minWidth: 160, maxWidth: 220)
                        .onSubmit { state.brainSettingsChanged() }
                }
            }
            if !BrainLaunch.provider(named: state.provider).scripted && state.currentVendor != "chatgpt" {
                LabeledContent("自定义 Base URL") {
                    HStack(spacing: 6) {
                        TextField("", text: $state.currentBaseURL,
                                  prompt: Text(L10n.defaultBaseURLPlaceholder(for: state.currentVendor)))
                            .labelsHidden().font(T.mono).textFieldStyle(.roundedBorder).frame(minWidth: 230, maxWidth: 320)
                            .onSubmit { state.brainSettingsChanged() }
                        Button("应用") { state.brainSettingsChanged() }
                    }
                }
                if state.currentBaseURLNeedsCleartext || state.allowCleartextBaseURL {
                    Toggle(isOn: Binding(get: { state.allowCleartextBaseURL }, set: { on in
                        state.allowCleartextBaseURL = on
                        state.brainSettingsChanged()
                    })) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("允许非本机明文 HTTP 地址")
                            Text("仅在连接局域网/内网无 HTTPS 的自建网关时开启。")
                                .font(T.callout).foregroundStyle(P.ink2)
                        }
                    }
                }
            }
            if let acct = BrainLaunch.provider(named: state.provider).keyAccount {
                LabeledContent("API 密钥") {
                    if KeychainStore.has(account: acct) && !inlineKeyDraft.replacing {
                        HStack(spacing: 8) {
                            Text("已保存 (\(acct))").font(T.caption).foregroundStyle(P.landed)
                            Button(zh("Replace")) { inlineKeyDraft.beginReplacement() }
                        }
                    } else {
                        HStack(spacing: 6) {
                            SecureField("", text: $inlineKeyDraft.value, prompt: Text("粘贴 \(acct)"))
                                .labelsHidden().font(T.mono).textFieldStyle(.roundedBorder).frame(minWidth: 210, maxWidth: 280)
                            Button(zh("Save")) {
                                if inlineKeyDraft.save(using: { KeychainStore.save($0, account: acct) }) {
                                    state.keySaved(account: acct)
                                }
                            }.disabled(!inlineKeyDraft.canSave)
                        }
                    }
                }
                if inlineKeyDraft.saveFailed {
                    Text(zh("Could not save to Keychain. Try again.")).font(T.callout).foregroundStyle(.red)
                }
            }
            ModelPicksNote(provider: state.provider, model: state.model)
            ChatGPTPlanRow(state: state)
        }
    }

    var statusDot: some View {
        let (text, color): (String, Color) = {
            switch state.status {
            case .connected: return (zh("Connected"), P.landed)
            case .connecting: return (zh("Connecting"), P.hold)
            case .unreachable: return (zh("Not reachable"), P.cutaway)
            case .off: return (zh("Not connected"), P.ink3)
            }
        }()
        return HStack(spacing: 5) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(text).font(T.caption).foregroundStyle(P.ink2)
        }
    }

    @ViewState var inlineKeyDraft = KeychainDraft()
    @ViewState var keyDraft = KeychainDraft()
    @ViewState var keyAccount = "OPENAI_API_KEY"

    var models: some View {
        Form {
            brainSection
            Section(header: FormHeader(zh("API keys"))) {
                Picker(zh("Key"), selection: $keyAccount) {
                    ForEach(BrainLaunch.keyAccounts, id: \.self) { Text($0).font(T.mono) }
                }
                .onChange(of: keyAccount) { _, _ in
                    keyDraft = KeychainDraft()
                }
                if KeychainStore.has(account: keyAccount) && !keyDraft.replacing {
                    LabeledContent(zh("Saved in Keychain")) {
                        Button(zh("Replace")) { keyDraft.beginReplacement() }
                    }
                } else {
                    HStack {
                        SecureField("", text: $keyDraft.value, prompt: Text(zh("Paste the key")))
                            .labelsHidden().font(T.mono).textFieldStyle(.roundedBorder)
                        Button(zh("Save")) {
                            if keyDraft.save(using: { KeychainStore.save($0, account: keyAccount) }) {
                                state.keySaved(account: keyAccount)
                            }
                        }.disabled(!keyDraft.canSave)
                    }
                }
                if keyDraft.saveFailed { Text(zh("Could not save to Keychain. Try again.")).foregroundStyle(.red) }
                Text(zh("Keys stay in your login Keychain. Freefall hands the selected model's key (and the OpenAI key, for voice) only to the brain it starts on this Mac, as that process's environment: never over the network, never to files or logs. Saving a key or changing the model restarts that brain. A brain you start yourself, or a remote one, uses its own environment."))
                    .font(T.callout).foregroundStyle(P.ink2)
            }
        }
        .onAppear {
            if let acct = BrainLaunch.provider(named: state.provider).keyAccount {
                keyAccount = acct
            }
        }
    }

    var safety: some View { Form { safetySection } }

    var privacy: some View {
        Form {
            Section(header: FormHeader(zh("What leaves your Mac"))) {
                Picker(zh("Share"), selection: $state.captureMode) {
                    Text(zh("Whole screen")).tag(CaptureMode.screen)
                    Text(zh("Private mode: one app")).tag(CaptureMode.app)
                }
                if state.captureMode == .app {
                    Picker(zh("App to share"), selection: $state.privateApp) {
                        Text(zh("Pick an app")).tag("")
                        ForEach(Self.appChoices(state.privateApp), id: \.self) { Text($0).tag($0) }
                    }
                }
                Text(L10n.sendingText(capture: state.captureMode, targetApp: state.privateApp,
                                      recipients: state.shownRecipients, active: false,
                                      voiceLocal: state.voiceLocal) + "。")
                    .font(T.callout).foregroundStyle(P.ink2)
                Text(state.captureMode == .screen
                     ? zh("Every window on the display you are using streams to the model while Freefall runs, plus your voice and the text of the app you are using.")
                     : zh("Only that app's windows are sent; everything else is blacked out, and Freefall reads and acts in that app only."))
                    .font(T.callout).foregroundStyle(P.ink2)
                if state.companion.memoryEnabled {
                    Text(state.shownRecipients.isEmpty
                         ? "任务记忆仅保存在本机 ~/.freefall，不会上传。"
                         : "任务记忆已开启：每次请求会附带简短摘要（原始记录仅存于本机 ~/.freefall）。")
                        .font(T.callout).foregroundStyle(P.ink2)
                }
                if appNotes.answer.enabled, !appNotes.answer.apps.isEmpty {
                    Text(state.notesRecipient.map { "单应用规则仅在操作该应用时随请求发送给 \($0 == "Custom API" ? "自定义接口" : $0)。" }
                         ?? "单应用规则仅保存在本机。")
                        .font(T.callout).foregroundStyle(P.ink2)
                }
            }
            Section(header: FormHeader(zh("What the model sees"))) {
                Toggle(zh("Let the model see Freefall"), isOn: $state.letModelSeeFreefall)
                Text(zh("Off: the buddy, pills and popover are hidden from screen capture.")).font(T.callout).foregroundStyle(P.ink2)
                Toggle("隐藏密码管理器窗口", isOn: $state.hidePasswordManagers)
                Text("开启后，1Password、Bitwarden、KeePassXC、钥匙串访问、系统「密码」及密码输入弹窗在每一帧截屏中都会自动涂黑（浏览器扩展弹窗暂不覆盖）。")
                    .font(T.callout).foregroundStyle(P.ink2)
            }
            memorySection
            appNotesSection
            Section(header: FormHeader(zh("Permissions"))) {
                let granted = state.currentPermissions()
                permissionRow(zh("Screen Recording"), granted.screenRecordingWorks) {
                    PermissionsModel.open("Privacy_ScreenCapture")
                }
                permissionRow(zh("Accessibility"), granted.accessibility) {
                    PermissionsModel.open("Privacy_Accessibility")
                }
                if let note = ControlPermission.note() {
                    Text(L10n.localizeNotice(note)).font(T.callout).foregroundStyle(P.ink2)
                }
                if let stale = InputReadiness.staleGrantNote(granted) {
                    Text(L10n.localizeNotice(stale)).font(T.callout).foregroundStyle(P.ink2)
                }
                permissionRow(zh("Microphone"), mic.status == .authorized,
                              button: mic.status == .notDetermined ? zh("Allow") : zh("Open")) {
                    Task { await mic.resolve { PermissionsModel.open("Privacy_Microphone") } }
                }
                .disabled(mic.requesting)
                .onAppear { mic.refresh() }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                    mic.refresh()
                }
            }
        }
    }

    /// Running apps for the Private mode picker, keeping the saved one listed.
    static func appChoices(_ saved: String) -> [String] {
        var apps = AppState.shareableApps()
        if !saved.isEmpty, !apps.contains(saved) { apps.insert(saved, at: 0) }
        return apps
    }

    func permissionRow(_ name: String, _ ok: Bool, button: String = zh("Open"), action: @escaping () -> Void) -> some View {
        LabeledContent(name) {
            HStack {
                Image(systemName: ok ? "checkmark.circle.fill" : "circle").foregroundStyle(ok ? P.landed : P.ink3)
                Button(button, action: action)
            }
        }
    }

    var shortcuts: some View {
        Form {
            Section(header: FormHeader(zh("Keys"))) {
                LabeledContent(zh("Push to talk (hold)")) {
                    ShortcutRecorder(current: state.companion.talk, others: [state.companion.stop, state.companion.open],
                                     clearable: false) { s in
                        if let s { state.companion.talk = s }
                    }
                }
                LabeledContent(zh("Open the command box")) {
                    ShortcutRecorder(current: state.companion.open, others: [state.companion.talk, state.companion.stop],
                                     clearable: true) { s in
                        state.companion.open = s
                    }
                }
                if let note = state.openShortcutNote { Text(L10n.localizeNotice(note)).font(T.callout).foregroundStyle(P.cutaway) }
                LabeledContent(zh("Stop everything")) { Keycap(text: "Esc Esc") }
                LabeledContent(zh("Also stop with")) {
                    ShortcutRecorder(current: state.companion.stop, others: [state.companion.talk, state.companion.open],
                                     clearable: true) { s in
                        state.companion.stop = s
                    }
                }
                LabeledContent(zh("Confirm / cancel")) { HStack { Keycap(text: "Return"); Keycap(text: "Esc") } }
                if let note = state.shortcutNote { Text(L10n.localizeNotice(note)).font(T.callout).foregroundStyle(P.cutaway) }
                Text(zh("Esc twice always stops everything and cannot be changed. Shortcuts macOS already uses (Spotlight, screenshots, app switching and others) are refused."))
                    .font(T.callout).foregroundStyle(P.ink2)
                if state.companion.talk != .defaultTalk {
                    Button(zh("Restore ⌃Space")) { state.companion.talk = .defaultTalk }.buttonStyle(LinkButton())
                }
            }
        }
    }

    @ViewState var microphoneList: [AudioInputDevice] = []

    var voice: some View {
        Form {
            Section(header: FormHeader(zh("Voice"))) {
                Picker(zh("Microphone"), selection: Binding(get: { state.companion.microphoneUID ?? "" },
                                                        set: { state.companion.microphoneUID = $0.isEmpty ? nil : $0 })) {
                    Text(zh("System default")).tag("")
                    ForEach(microphoneList) { Text($0.name).tag($0.uid) }
                    if let uid = state.companion.microphoneUID, MicrophoneChoice.resolve(uid: uid, in: microphoneList) == nil {
                        Text(zh("Not connected (system default)")).tag(uid)
                    }
                }
                LabeledContent(zh("Format")) { Text(zh("24 kHz mono, 40 ms chunks")).font(T.mono).foregroundStyle(P.ink2) }
                Text(zh("The microphone opens while you hold the talk keys, and stays open while Live is on. A chosen microphone that is unplugged falls back to the system default."))
                    .font(T.callout).foregroundStyle(P.ink2)
            }
            Section(header: FormHeader(zh("Speech to text"))) {
                Toggle(isOn: Binding(get: { state.voiceLocal }, set: { on in state.setVoiceLocal(on) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(zh("Voice stays on this Mac"))
                        Text("使用本机 Whisper 服务（\(BrainLaunch.Voice.localURL)）进行语音转文字，不发送到云端。文字指令仍会发给你选择的模型；开启时 Live 模式自动关闭。")
                            .font(T.callout).foregroundStyle(P.ink2)
                        if let m = LocalSpeechModel.named(state.speechModel) {
                            // The model wins over this switch, so off here does not mean Live can start.
                            Text("\(m.name) is picked below, in Speech recognition. Live mode stays off while it is, even with this switch off.")
                                .font(T.callout).foregroundStyle(P.ink2)
                        }
                    }
                }
                Picker(zh("Language"), selection: Binding(get: { state.voiceLanguage }, set: { code in
                    state.voiceLanguage = code
                    state.brainSettingsChanged()
                })) {
                    ForEach(BrainLaunch.Voice.languages, id: \.code) { Text(zh($0.name)).tag($0.code) }
                }
                Text(zh("The language you speak. It goes to speech to text and tells the model how to read your request. Applies to the brain Freefall starts."))
                    .font(T.callout).foregroundStyle(P.ink2)
            }
            SpeechRecognitionSection(state: state)
            Section(header: FormHeader(zh("Spoken replies"))) {
                Toggle(isOn: $state.voiceOn) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(zh("Speak replies"))
                        Text(zh("Off by default. Answers are always written on screen; this reads them out loud too."))
                            .font(T.callout).foregroundStyle(P.ink2)
                    }
                }
                Picker(zh("Voice engine"), selection: $state.voiceEngine) {
                    Text(zh("On this Mac")).tag(SpeechSettings.Engine.system)
                    Text(zh("OpenAI (cloud)")).tag(SpeechSettings.Engine.openai)
                }
                .disabled(!state.voiceOn)
                .onChange(of: state.voiceEngine) { _, _ in state.voiceName = "" }
                Picker(zh("Voice"), selection: $state.voiceName) {
                    Text(zh("Default")).tag("")
                    if state.voiceEngine == .system {
                        ForEach(SystemSpeech.voices, id: \.id) { v in Text(v.name).tag(v.id) }
                    } else {
                        ForEach(SpeechSettings.cloudVoices, id: \.self) { Text($0.capitalized).tag($0) }
                    }
                }
                .disabled(!state.voiceOn)
                HStack {
                    Text(zh("Rate")).accessibilityHidden(true)
                    Spacer()
                    Text(zh("Slow")).font(T.caption).foregroundStyle(P.ink3)
                    Slider(value: $state.voiceRate, in: 0...1).frame(width: 150)
                        .accessibilityLabel(zh("Rate"))
                    Text(zh("Fast")).font(T.caption).foregroundStyle(P.ink3)
                }
                .disabled(!state.voiceOn)
                LabeledContent(zh("Test")) {
                    Button(zh("Play a test reply")) { state.playTestReply() }
                        .accessibilityHint("Speaks one sample line in the chosen voice. No microphone needed.")
                }
                .disabled(!state.voiceOn)
                Text(state.voiceEngine == .system
                     ? "使用本机系统语音播报，无需 API Key，不发送数据。按说话快捷键或 Esc 可立即打断。"
                     : (KeychainStore.has(account: "OPENAI_API_KEY")
                        ? "使用你的 OpenAI 密钥流式朗读回复。按说话快捷键或 Esc 可立即打断。"
                        : "需要先在“设置 > 模型”中配置 OPENAI_API_KEY，否则将回退到本机系统语音。"))
                    .font(T.callout).foregroundStyle(P.ink2)
            }
        }
        .onAppear { microphoneList = state.microphones.inputDevices() }
    }

    @ViewState var launchAtLogin = false
    @ViewState var launchNote: String?

    var startupSection: some View {
        Section(header: FormHeader(zh("Startup"))) {
            Toggle(zh("Open Freefall at login"), isOn: Binding(get: { launchAtLogin }, set: { on in
                state.loginItem.set(on)
                launchAtLogin = state.loginItem.isOn
                launchNote = state.loginItem.note
            }))
            if let launchNote { Text(launchNote).font(T.callout).foregroundStyle(P.ink2) }
            Toggle(isOn: $state.updateDaily) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(zh("Check for updates once a day"))
                    Text(zh("Asks GitHub for a newer signed release and only tells you; nothing downloads without your OK. Off: Freefall checks only when you pick Check for Updates in the menu-bar icon's right-click menu."))
                        .font(T.callout).foregroundStyle(P.ink2)
                }
            }
        }
        .onAppear {
            launchAtLogin = state.loginItem.isOn
            launchNote = state.loginItem.note
        }
    }

    @ViewState var memoryContents = MemoryStore.Contents()

    var memorySection: some View {
        Section(header: FormHeader(zh("Memory"))) {
            Toggle(isOn: $state.companion.memoryEnabled) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(zh("Remember my recent tasks and preferences"))
                    Text(zh("Kept only on this Mac in ~/.freefall/memory.json (readable by you alone). A short summary goes to the model you picked with each request, so it plans with your context. Nothing else leaves the Mac."))
                        .font(T.callout).foregroundStyle(P.ink2)
                }
            }
            if memoryContents.isEmpty {
                Text(zh("Nothing remembered yet.")).font(T.callout).foregroundStyle(P.ink3)
            } else {
                ForEach(memoryContents.preferences) { e in
                    LabeledContent(zh("Preference")) { Text(e.text).font(T.callout).lineLimit(2).textSelection(.enabled) }
                }
                ForEach(memoryContents.tasks) { e in
                    LabeledContent(zh("Task")) { Text(e.text).font(T.callout).lineLimit(1).truncationMode(.middle).textSelection(.enabled) }
                }
            }
            Button(zh("Clear memory")) {
                state.clearMemory()
                memoryContents = state.memory.load()
            }
            .disabled(memoryContents.isEmpty)
        }
        .onAppear { memoryContents = state.memory.load() }
    }

    /// Per-app notes (#143): the brain keeps them and sends an app's notes
    /// only while that app is the one Freefall works in or the one in front.
    var appNotesSection: some View {
        Section(header: FormHeader(zh("Notes for one app"))) {
            Text(zh("Instructions the model follows in one app only, such as how to sign emails in your mail app. An app's notes are sent only with requests while that app is the one Freefall works in or the one in front, never for other apps. They never turn confirmations off."))
                .font(T.callout).foregroundStyle(P.ink2)
            Text(state.notesRecipient.map { "单应用规则仅在操作该应用时随请求发送给 \($0 == "Custom API" ? "自定义接口" : $0)。" }
                 ?? "单应用规则仅保存在本机。").font(T.callout).foregroundStyle(P.ink2)
            if !appNotes.answer.enabled {
                Text(zh("Notes are off in the brain's config (app_notes = false), so none are sent."))
                    .font(T.callout).foregroundStyle(P.ink3)
            }
            ForEach(appNotes.answer.appNames, id: \.self) { app in
                LabeledContent(app) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            // Keyed by position, never by the text: two equal notes
                            // would make SwiftUI log a fault that quotes them.
                            ForEach(Array((appNotes.answer.apps[app] ?? []).enumerated()), id: \.offset) { _, line in
                                Text(line).font(T.callout).lineLimit(2).textSelection(.enabled)
                            }
                        }
                        Button(zh("Remove")) { removeNotesApp = app }
                            .disabled(appNotes.working)
                    }
                }
            }
            Picker(zh("App"), selection: $noteApp) {
                Text(zh("Choose a running app")).tag("")
                ForEach(appNotes.choices, id: \.self) { Text($0).tag($0) }
            }
            TextField(zh("Note"), text: $noteText, prompt: Text(zh("One line, up to 200 characters")))
            Button(zh("Add note")) {
                appNotes.add(app: noteApp, note: noteText) { ok in if ok { noteText = "" } }
            }
            .disabled(appNotes.working || noteApp.isEmpty || noteText.trimmingCharacters(in: .whitespaces).isEmpty)
            if let why = appNotes.error { Text(why).font(T.callout).foregroundStyle(.red) }
        }
        .confirmationDialog(
            "删除 \(removeNotesApp ?? "该应用") 的全部规则？",
            isPresented: Binding(get: { removeNotesApp != nil }, set: { if !$0 { removeNotesApp = nil } }),
            titleVisibility: .visible
        ) {
            Button(zh("Remove all notes"), role: .destructive) {
                if let app = removeNotesApp { appNotes.remove(app: app) }
                removeNotesApp = nil
            }
            Button(zh("Cancel"), role: .cancel) { removeNotesApp = nil }
        } message: {
            Text(zh("Every note for this app is deleted. This cannot be undone."))
        }
        .onAppear {
            appNotes.refreshChoices()
            appNotes.refresh()
        }
    }

    var about: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    DropMark(size: 36)
                    VStack(alignment: .leading) {
                        Text("Freefall 中文定制版").font(T.title)
                        Text("版本 \(Freefall.version) · 支持自定义 Base URL 与任意 OpenAI 兼容模型").font(T.callout).foregroundStyle(P.ink2)
                    }
                }
            }
            Section(header: FormHeader("Something not working?")) {
                HStack {
                    Button("Copy a report") { reportNote = state.pasteboard.write(state.diagnosticReport()) ? "Copied" : "Could not copy" }
                    if let reportNote { Text(reportNote).font(T.caption).foregroundStyle(P.ink2) }
                }
                Text(DiagnosticReport.contents).font(T.callout).foregroundStyle(P.ink2)
            }
        }
    }
}
