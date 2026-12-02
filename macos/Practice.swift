import AVFoundation
import Combine
import Foundation

enum PracticeLanguage: String, CaseIterable, Identifiable {
    case chinese = "中文"
    case english = "英语"
    case japanese = "日语"

    var id: Self { self }

    var locale: String {
        switch self {
        case .chinese: "zh-CN"
        case .english: "en-US"
        case .japanese: "ja-JP"
        }
    }

    var example: String {
        switch self {
        case .chinese: "chinese"
        case .english: "english"
        case .japanese: "japanese"
        }
    }

    var voice: AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let prefix = locale.prefix(2)
        if voices.contains(where: { $0.language == locale }),
           let voice = AVSpeechSynthesisVoice(language: locale), voice.language == locale {
            return voice
        }
        return voices.first { $0.language == locale }
            ?? voices.first { $0.language.hasPrefix("\(prefix)-") }
    }
}

enum RepeatMode: String, CaseIterable, Identifiable {
    case individual = "逐条重复"
    case wholeList = "整表循环"

    var id: Self { self }

    func wordIndex(for step: Int, wordCount: Int, repeatCount: Int) -> Int {
        switch self {
        case .individual: step / repeatCount
        case .wholeList: step % wordCount
        }
    }
}

enum WordList {
    static func load(from url: URL) throws -> [String] {
        var text = try String(contentsOf: url, encoding: .utf8)
        if text.first == "\u{FEFF}" { text.removeFirst() }
        return text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}

@MainActor
final class Playback: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var isPlaying = false
    @Published private(set) var status = ""

    private struct Session {
        let words: [String]
        let voice: AVSpeechSynthesisVoice
        let mode: RepeatMode
        let repeats: Int
        let interval: Int
        var step = 0

        var total: Int { words.count * repeats }
        var word: String { words[mode.wordIndex(for: step, wordCount: words.count, repeatCount: repeats)] }
    }

    private let synthesizer = AVSpeechSynthesizer()
    private var session: Session?
    private var utterance: AVSpeechUtterance?
    private var delay: Task<Void, Never>?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func start(words: [String], language: PracticeLanguage, mode: RepeatMode, repeats: Int, interval: Int) {
        guard !isPlaying, !words.isEmpty else { return }
        guard let voice = language.voice else {
            status = "缺少\(language.rawValue)语音。请在系统设置的辅助功能中下载对应语音。"
            return
        }
        session = Session(words: words, voice: voice, mode: mode, repeats: repeats, interval: interval)
        isPlaying = true
        speakNext()
    }

    func stop() {
        guard isPlaying else { return }
        finish("已停止")
        synthesizer.stopSpeaking(at: .immediate)
    }

    private func speakNext() {
        guard let session else { return }
        status = "朗读进度 \(session.step + 1) / \(session.total)"
        let utterance = AVSpeechUtterance(string: session.word)
        utterance.voice = session.voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        self.utterance = utterance
        synthesizer.speak(utterance)
    }

    private func finish(_ message: String) {
        delay?.cancel()
        delay = nil
        utterance = nil
        session = nil
        isPlaying = false
        status = message
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            guard self.utterance === utterance, let session else { return }
            self.utterance = nil
            if session.step + 1 == session.total {
                finish("默写完成")
                return
            }
            self.session?.step += 1
            delay = Task { [weak self] in
                try? await Task.sleep(for: .seconds(session.interval))
                guard !Task.isCancelled else { return }
                self?.speakNext()
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            guard self.utterance === utterance else { return }
            finish("系统中止了朗读")
        }
    }
}
