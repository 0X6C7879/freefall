import Foundation
import FreefallCore

/// Centralized Chinese localization table for the macOS app.
/// Keeping translations in one dedicated file minimizes merge conflicts when syncing upstream.
enum L10n {
    static let table: [String: String] = [
        // Settings navigation & titles
        "General": "通用",
        "Voice": "语音",
        "Models": "模型",
        "Safety": "安全",
        "Shortcuts": "快捷键",
        "Privacy": "隐私",
        "About": "关于",
        "Settings": "设置",
        "Settings…": "设置…",
        "History": "历史记录",
        "Quit": "退出",
        "Quit Freefall": "退出 Freefall",
        "Check for Updates…": "检查更新…",
        "What Freefall sends": "Freefall 会发送哪些数据",
        "Before Freefall starts": "启动 Freefall 之前",

        // Providers
        "Custom": "自定义 (OpenAI 兼容)",
        "Local": "本地 (Ollama)",
        "ChatGPT plan": "ChatGPT 订阅",
        "Demo": "演示模式 (Demo)",

        // Modes
        "Dry-run": "仅预演",
        "Background": "后台操作",
        "Drive": "接管键鼠",
        "Guide": "仅指引",
        "Shows what it would do. Nothing is clicked.": "仅展示计划步骤，不会真的点击或输入。",
        "Acts in your apps while you keep working. Your pointer stays put.": "在目标应用后台操作，不抢占你的鼠标指针。",
        "Uses your real mouse and keyboard. Move to take over.": "接管你的真实鼠标和键盘，随时移动鼠标即可接管。",
        "Explains, points and draws. You do the clicking; it never acts.": "只负责讲解、指向和画标注，由你自己点击，绝不自动操作。",
        "Turn on Allow Drive mode in Settings first": "请先在“设置 > 安全”中开启“允许接管键鼠模式”",

        // Connection status
        "Connected": "已连接",
        "Connecting": "连接中",
        "Not reachable": "无法连接",
        "Not connected": "未连接",
        "Ready": "就绪",
        "Retry": "重试",

        // General settings
        "Behaviour": "行为",
        "Input mode": "输入模式",
        "Speed": "速度",
        "Careful": "谨慎",
        "Fast": "快速",
        "Slow": "慢速",
        "Normal": "正常",
        "Careful waits for the screen to settle after every step.": "“谨慎”模式会在每一步操作后等待画面稳定。",
        "Show the buddy": "显示屏幕小助手",
        "Follow my cursor when idle": "空闲时跟随鼠标指针",
        "Drawing on screen": "屏幕标注",
        "Let Freefall draw on my screen": "允许 Freefall 在屏幕上画标注",
        "Boxes, arrows, numbered steps, notes and written answers. Esc clears them; click one to dismiss it.": "绘制方框、箭头、步骤编号、提示和文字回复。按 Esc 清除，点击单个即可关闭。",
        "Let the model see its drawings": "让模型看到自己的标注",
        "On: the drawings are in the screenshots, so the model can check where it drew. Private mode never includes them.": "开启后截图会包含屏幕标注，方便模型核对位置。隐私模式下不会包含。",
        "Pointer speed": "指针移动速度",
        "Startup": "启动与更新",
        "Open Freefall at login": "登录时自动启动 Freefall",
        "Check for updates once a day": "每天检查一次更新",
        "Asks GitHub for a newer signed release and only tells you; nothing downloads without your OK. Off: Freefall checks only when you pick Check for Updates in the menu-bar icon's right-click menu.": "仅向 GitHub 查询新版本并提醒，未经确认不会下载。关闭后仅在手动点击菜单栏“检查更新”时检查。",
        "Setup": "引导设置",
        "Onboarding": "首次引导",
        "Run onboarding again": "重新运行新手引导",

        // Safety settings
        "Ask before sending, deleting, paying or entering a password": "发送、删除、付款或输入密码前先询问确认",
        "Everything else runs without asking. Off: Freefall never asks.": "其他操作直接执行；关闭后所有操作均不再询问。",
        "Countdown": "确认倒计时",
        "How long a confirmation waits. If you don't choose Now, Freefall does not do it.": "确认框等待时长，超时未确认则取消执行。",
        "Allow Drive mode": "允许“接管键鼠”模式",
        "Drive uses your real mouse and keyboard. Press Esc twice to stop.": "接管模式会操作你的真实鼠标和键盘，连按两次 Esc 可立即急停。",
        "Stop": "急停",
        "Esc twice, always on": "连按两次 Esc（始终生效）",
        "Pointer tolerance": "鼠标接管灵敏度",

        // Brain & Models settings
        "Brain": "核心大脑与模型",
        "Start the brain automatically": "自动启动本地大脑服务",
        "When nothing answers at a local brain URL, Freefall starts one with your model and keys.": "当本地大脑地址未响应时，自动按你配置的模型、Base URL 和密钥启动。",
        "Provider and model": "服务商与模型",
        "API keys": "API 密钥",
        "Key": "密钥变量",
        "Saved in Keychain": "已保存在系统钥匙串",
        "Replace": "替换",
        "Paste the key": "粘贴 API Key",
        "Save": "保存",
        "Could not save to Keychain. Try again.": "无法保存到系统钥匙串，请重试。",
        "Keys stay in your login Keychain. Freefall hands the selected model's key (and the OpenAI key, for voice) only to the brain it starts on this Mac, as that process's environment: never over the network, never to files or logs. Saving a key or changing the model restarts that brain. A brain you start yourself, or a remote one, uses its own environment.": "密钥仅保存在本机登录钥匙串中，仅在启动本机大脑时通过环境变量传入子进程，绝不写入文件或日志。保存密钥、切换模型或修改 Base URL 后会自动重启大脑。",
        "Use my ChatGPT plan": "使用我的 ChatGPT 订阅",
        "Check again": "重新检测",

        // Privacy settings
        "What leaves your Mac": "离开本机的数据",
        "Share": "共享范围",
        "Whole screen": "整个屏幕",
        "Private mode: one app": "隐私模式：仅单个应用",
        "App to share": "要共享的应用",
        "Pick an app": "选择一个应用",
        "Every window on the display you are using streams to the model while Freefall runs, plus your voice and the text of the app you are using.": "运行时会将当前显示器的所有窗口画面、语音及当前应用文本发送给所选模型。",
        "Only that app's windows are sent; everything else is blacked out, and Freefall reads and acts in that app only.": "仅发送该应用的窗口，其余区域全部遮黑，且 Freefall 只在该应用内读取和操作。",
        "What the model sees": "模型可见内容",
        "Let the model see Freefall": "让模型看到 Freefall 自身界面",
        "Off: the buddy, pills and popover are hidden from screen capture.": "关闭后小助手、提示气泡和弹窗都会从截图中隐藏。",
        "Permissions": "系统权限",
        "Screen Recording": "录屏权限",
        "Accessibility": "辅助功能权限",
        "Microphone": "麦克风权限",
        "Open": "打开设置",
        "Allow": "授权",
        "Memory": "任务记忆",
        "Remember my recent tasks and preferences": "记住我最近的任务和偏好",
        "Kept only on this Mac in ~/.freefall/memory.json (readable by you alone). A short summary goes to the model you picked with each request, so it plans with your context. Nothing else leaves the Mac.": "仅保存在本机 ~/.freefall/memory.json 中，每次请求附带简短摘要帮助模型理解上下文。",
        "Nothing remembered yet.": "暂无记忆记录。",
        "Preference": "偏好",
        "Task": "任务",
        "Clear memory": "清空记忆",
        "Notes for one app": "单应用专属规则",
        "Instructions the model follows in one app only, such as how to sign emails in your mail app. An app's notes are sent only with requests while that app is the one Freefall works in or the one in front, never for other apps. They never turn confirmations off.": "仅为某个应用生效的专属指令（如邮件签名格式），仅在操作该应用时附带发送。",
        "Notes are off in the brain's config (app_notes = false), so none are sent.": "大脑配置中已关闭应用规则（app_notes = false）。",
        "Remove": "删除",
        "App": "应用",
        "Choose a running app": "选择运行中的应用",
        "Note": "规则内容",
        "One line, up to 200 characters": "一行规则，最多 200 字",
        "Add note": "添加规则",
        "Remove all notes": "删除全部规则",
        "Cancel": "取消",
        "Every note for this app is deleted. This cannot be undone.": "该应用的所有规则都会被删除，且无法恢复。",

        // Shortcuts settings
        "Keys": "快捷键配置",
        "Push to talk (hold)": "按住说话",
        "Open the command box": "打开命令框",
        "Stop everything": "全局急停",
        "Also stop with": "额外急停快捷键",
        "Confirm / cancel": "确认 / 取消",
        "Esc twice always stops everything and cannot be changed. Shortcuts macOS already uses (Spotlight, screenshots, app switching and others) are refused.": "连按两次 Esc 始终触发急停且不可更改；系统已占用的快捷键会被拒绝。",
        "Restore ⌃Space": "恢复默认 ⌃Space",

        // Voice settings
        "System default": "系统默认",
        "Not connected (system default)": "未连接（使用系统默认）",
        "Format": "音频格式",
        "24 kHz mono, 40 ms chunks": "24 kHz 单声道，40 ms 分片",
        "The microphone opens while you hold the talk keys, and stays open while Live is on. A chosen microphone that is unplugged falls back to the system default.": "按住说话键时开启麦克风，Live 模式下持续开启；所选设备拔出时自动回退到系统默认。",
        "Speech to text": "语音转文字 (STT)",
        "Voice stays on this Mac": "语音仅在本机识别",
        "Language": "识别语言",
        "The language you speak. It goes to speech to text and tells the model how to read your request. Applies to the brain Freefall starts.": "你说话的语言，会传给语音识别并告知规划模型（对本应用启动的大脑生效）。",
        "Speech recognition": "语音识别引擎",
        "Understand speech with": "语音识别来源",
        "Cloud": "云端识别",
        "Models on this Mac": "本机离线语音模型",
        "Download": "下载",
        "In use": "使用中",
        "Spoken replies": "语音播报回复",
        "Speak replies": "朗读模型回复",
        "Off by default. Answers are always written on screen; this reads them out loud too.": "默认关闭。文字回复始终显示在屏幕上，开启后会同时朗读出来。",
        "Voice engine": "播报引擎",
        "On this Mac": "本机系统语音",
        "OpenAI (cloud)": "OpenAI 云端语音",
        "Default": "默认",
        "Rate": "语速",
        "Test": "试听",
        "Play a test reply": "播放测试语音",

        // Popover
        "Ask Freefall to do something": "输入指令，让 Freefall 帮你操作…",
        "Hold": "按住",
        "to talk from any app": "在任意应用内语音提问",
        "Instant: \u{201C}scroll down\u{201D}": "快捷指令：“scroll down”",
        "OK": "知道了",
        "Change": "修改",
        "Download…": "去下载…",
        "Later": "稍后",
        "Live": "实时对话 (Live)",
        "Listening and watching": "正在持续聆听并看屏",
        "Talk while it watches and acts": "边说边看屏并实时操作",
        "The Demo model always runs as a dry run (or Guide): it plans and clicks nothing.": "演示模型仅支持预演或指引模式，只规划步骤，不会真的点击。",
        "What happened": "发生错误",
        "Answer": "回复",
        "Dismiss": "关闭",
        "Copy": "复制",
        "Insert": "输入到当前光标",
        "Now": "当前任务",
        "Recent": "最近任务",
        "See all": "查看全部",
        "Nothing yet. Ask for something above.": "暂无记录，在上方输入或语音提问开始。",
        "Other models": "其他模型",

        // History
        "Today": "今天",
        "Yesterday": "昨天",
        "Earlier": "更早",
        "Search tasks": "搜索任务",
        "No tasks yet": "暂无任务记录",
        "No tasks match your search": "没有匹配的任务",
        "Replay in Dry-run": "以预演模式重放",
        "Copy log": "复制日志",
        "Waited for you": "等待确认",
        "See": "截屏",
        "Send": "传输",
        "Think": "思考",
        "Act": "执行",
        "Check": "校验",

        // Disclosure & Onboarding
        "I understand": "我已了解并同意",
        "Use Private mode instead": "改用隐私模式（仅单个应用）",
        "Share the whole screen": "共享整个屏幕",
        "Continue": "继续",
        "Done": "完成",
        "Back": "上一步",
        "Skip": "跳过",
        "Pick your agent": "选择你的 AI 模型",
        "It plans every step. Use an account already on this Mac, or set one up.": "模型负责看屏和规划步骤，可直接用本机已登录账号或自行配置接口。",
        "What is sent, and to whom": "数据会发往哪里",
        "Nothing leaves your Mac until you agree.": "在你同意之前，不会发送任何屏幕或语音数据。",
        "All allowed": "权限已全部开启",
        "Freefall can see, hear and act. Nothing more to do here.": "Freefall 已获得看屏、收音和操作权限，可以继续下一步。",
        "Let Freefall see, hear and act": "授予 Freefall 所需权限",
        "Allowed ones fold away. Each button opens the right page in System Settings.": "已授权项会自动折叠，点击按钮可直接跳转到对应的系统设置页。",
        "Talk to it": "语音设置",
        "Pick a speech model to keep your voice on this Mac. Answers appear written on screen.": "可选择本机离线语音识别模型；文字回复始终显示在屏幕上。",
        "Try it safely": "安全试用",
        "Optional. A practice app, right here; nothing on your Mac is touched.": "可选步骤：在内置演示界面里试跑，不会改动你电脑上的任何内容。",
        "Allowed": "已授权",
        "Next": "下一步",
        "Not yet": "未授权",
        "Open Settings": "打开系统设置",
        "Show me": "看一遍演示",
        "Run again": "再看一次",
        "Mode": "默认模式",
        "Background: acts for you": "后台模式：自动操作不抢鼠标",
        "Guide: points, you click": "指引模式：只标注由你来点",
        "Press Esc twice to stop everything, any time.": "随时连按两次 Esc 可立即停止所有操作。",
        "It asks first before sends, deletes, purchases, payments and passwords.": "发送、删除、下单、付款和输入密码前都会先征求你的确认。",
        "Asking first is off. Turn it on in Settings > Safety.": "高危操作确认已关闭，可在“设置 > 安全”中重新开启。",
        "Remember my recent tasks": "记住最近的任务",
        "Kept on this Mac. A short summary goes with each request.": "仅存在本机，每次请求附带简短摘要。",

        // Voice language names
        "Detect automatically": "自动检测",
        "English": "英语",
        "Spanish": "西班牙语",
        "French": "法语",
        "German": "德语",
        "Portuguese (Brazil)": "葡萄牙语（巴西）",
        "Arabic": "阿拉伯语",
        "Hindi": "印地语",
        "Chinese": "中文",
        "Japanese": "日语",
        "Korean": "韩语",
        "Russian": "俄语",
    ]

    static func t(_ key: String) -> String {
        table[key] ?? key
    }

    static func providerName(_ name: String) -> String {
        table[name] ?? name
    }

    static func defaultBaseURLPlaceholder(for vendor: String) -> String {
        switch vendor {
        case "openai": return "默认：https://api.openai.com/v1"
        case "anthropic": return "默认：https://api.anthropic.com/v1"
        case "gemini": return "默认：https://generativelanguage.googleapis.com/v1beta"
        case "openrouter": return "默认：https://openrouter.ai/api/v1"
        case "deepseek": return "默认：https://api.deepseek.com"
        case "ollama": return "默认：http://localhost:11434/v1"
        case "openai-compatible": return "例如：https://your-relay.com/v1"
        default: return "留空使用默认地址"
        }
    }
}

/// Shorthand for localized Chinese UI strings with English fallback.
func zh(_ key: String) -> String {
    L10n.t(key)
}
