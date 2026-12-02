import AppKit
import SwiftUI
import UniformTypeIdentifiers

@main
struct DictationApp: App {
    var body: some Scene {
        WindowGroup("智声默学 · 默写助手") {
            PracticeView()
                .frame(minWidth: 640, minHeight: 430)
        }
        .defaultSize(width: 700, height: 480)
    }
}

private struct Entry: Identifiable {
    let id = UUID()
    let text: String
}

private struct PracticeView: View {
    @StateObject private var playback = Playback()
    @State private var entries: [Entry] = []
    @State private var selection: Entry.ID?
    @State private var draft = ""
    @State private var language: PracticeLanguage = .chinese
    @State private var mode: RepeatMode = .wholeList
    @State private var interval = 3
    @State private var repeats = 2
    @State private var importError: String?

    var body: some View {
        HStack(spacing: 0) {
            wordList
            Divider()
            settings
                .frame(width: 245)
        }
        .alert("无法导入词表", isPresented: Binding(
            get: { importError != nil },
            set: { if !$0 { importError = nil } }
        )) {
            Button("好", role: .cancel) { }
        } message: {
            Text(importError ?? "")
        }
        .onDisappear { playback.stop() }
    }

    private var wordList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("默写清单").font(.headline)
                Spacer()
                Text("\(entries.count) 条").foregroundStyle(.secondary).monospacedDigit()
            }

            HStack {
                TextField("输入词汇或短句", text: $draft).onSubmit(addEntry)
                Button("录入", action: addEntry)
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            List(entries, selection: $selection) { entry in
                Text(entry.text).tag(entry.id)
            }
            .overlay {
                if entries.isEmpty {
                    Text("录入、导入或载入示例词表")
                        .foregroundStyle(.secondary)
                        .allowsHitTesting(false)
                }
            }

            HStack {
                Button("导入词表…", action: pickFile)
                Menu("示例词表") {
                    ForEach(PracticeLanguage.allCases) { sample in
                        Button(sample.rawValue) { loadExample(sample) }
                    }
                }
                .fixedSize()
                Spacer()
                Button("删除") {
                    entries.removeAll { $0.id == selection }
                    selection = nil
                }
                .disabled(selection == nil)
                Button("清空") { replaceWords([]) }.disabled(entries.isEmpty)
            }
        }
        .padding(20)
        .disabled(playback.isPlaying)
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("练习设置").font(.headline)
            Form {
                Picker("朗读语言", selection: $language) {
                    ForEach(PracticeLanguage.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("间隔", selection: $interval) {
                    ForEach(2...10, id: \.self) { Text("\($0) 秒").tag($0) }
                }
                Picker("循环方式", selection: $mode) {
                    ForEach(RepeatMode.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("循环次数", selection: $repeats) {
                    ForEach(2...10, id: \.self) { Text("\($0) 次").tag($0) }
                }
            }
            .disabled(playback.isPlaying)

            Spacer()
            Text(playback.status)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            if playback.isPlaying {
                Button("停止朗读") { playback.stop() }
                    .keyboardShortcut(.cancelAction)
            } else {
                Button("开始朗读") {
                    playback.start(words: entries.map(\.text), language: language, mode: mode, repeats: repeats, interval: interval)
                }
                .buttonStyle(.borderedProminent)
                .disabled(entries.isEmpty)
            }
        }
        .padding(20)
    }

    private func addEntry() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        entries.append(Entry(text: text))
        draft = ""
    }

    private func pickFile() {
        let panel = NSOpenPanel()
        panel.message = "选择 UTF-8 文本词表，每行一条。"
        panel.allowedContentTypes = [.plainText]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url { load(url) }
    }

    private func loadExample(_ sample: PracticeLanguage) {
        guard let url = Bundle.main.url(forResource: sample.example, withExtension: "txt") else {
            importError = "找不到应用内的示例词表。"
            return
        }
        if load(url) { language = sample }
    }

    @discardableResult
    private func load(_ url: URL) -> Bool {
        do {
            let words = try WordList.load(from: url)
            guard !words.isEmpty else {
                importError = "文件没有可朗读的内容。"
                return false
            }
            replaceWords(words)
            return true
        } catch {
            importError = "请确认文件可读取，并以 UTF-8 编码保存。"
            return false
        }
    }

    private func replaceWords(_ words: [String]) {
        entries = words.map(Entry.init(text:))
        selection = nil
    }
}
