import AudioToolbox
import AVFoundation
import Speech
import SwiftUI

enum Talk {
    @MainActor
    static func de(_ text: String, rate: Float = 0, voice: String? = nil) {
        VoiceBox.shared.speak(text, rate: rate, voice: voice)
    }

    @MainActor
    static func stop() {
        VoiceBox.shared.stop()
        Speaker.shared.stop()
    }

    static func spoken(_ raw: String) -> String {
        let labels: Set<String> = ["du", "chef", "arzt", "verkäufer", "verkaufer", "amt", "kollege", "kollegin", "kunde", "kassierer", "kassiererin", "nachbar", "kellner"]
        let lines = raw.components(separatedBy: .newlines).map { line -> String in
            var s = line.trimmingCharacters(in: .whitespaces)
            for _ in 0..<3 {
                guard let colon = s.firstIndex(of: ":") else { break }
                let head = s[..<colon].trimmingCharacters(in: .whitespaces)
                let key = head.lowercased()
                if labels.contains(key) {
                    s = s[s.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                } else {
                    break
                }
            }
            if s.lowercased().hasPrefix("chef,") {
                s = String(s.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            }
            return s
        }
        return lines.filter { !$0.isEmpty }.joined(separator: " ")
    }

    static func germanVoices() -> [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("de") }
            .sorted { rank($0) > rank($1) }
    }

    static func rank(_ voice: AVSpeechSynthesisVoice) -> Int {
        switch voice.quality {
        case .premium: return 3
        case .enhanced: return 2
        default: return voice.language == "de-DE" ? 1 : 0
        }
    }

    static func isGirl(_ voice: AVSpeechSynthesisVoice) -> Bool {
        if voice.gender == .female { return true }
        if voice.gender == .male { return false }
        let blob = (voice.name + " " + voice.identifier).lowercased()
        return ["female", "anna", "helena", "petra", "katja", "shelley", "sandy", "flo", "grandma"].contains { blob.contains($0) }
    }

    static func femaleVoice() -> AVSpeechSynthesisVoice? {
        let girls = germanVoices().filter { isGirl($0) }
        return girls.max { rank($0) < rank($1) }
            ?? AVSpeechSynthesisVoice(identifier: "com.apple.voice.compact.de-DE.Anna")
            ?? AVSpeechSynthesisVoice(language: "de-DE")
    }

    static func chosenVoice() -> AVSpeechSynthesisVoice? {
        if UserDefaults.standard.string(forKey: "voiceSex") == "f" { return femaleVoice() }
        return maleVoice()
    }

    static func maleVoice() -> AVSpeechSynthesisVoice? {
        let males = germanVoices().filter { !isGirl($0) }
        return males.max { rank($0) < rank($1) }
            ?? AVSpeechSynthesisVoice(identifier: "com.apple.voice.compact.de-DE.Markus")
            ?? AVSpeechSynthesisVoice(language: "de-DE")
    }

    static func qualityName(_ voice: AVSpeechSynthesisVoice) -> String {
        switch voice.quality {
        case .premium: return "najlepszy"
        case .enhanced: return "naturalny"
        default: return "zwykły"
        }
    }
}

final class Speaker: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = Speaker()
    @Published var speaking = false
    private let synth = AVSpeechSynthesizer()
    private var lines: [String] = []
    private var voiceId: String?
    private var pace: Float = 0.38
    private var generation = 0

    private override init() {
        super.init()
        synth.delegate = self
    }

    func speak(_ text: String, rate: Float, voice: String?) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        let clean = Talk.spoken(text.replacingOccurrences(of: "*", with: "")).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        generation += 1
        synth.stopSpeaking(at: .immediate)
        lines = sentences(clean)
        voiceId = voice
        pace = rate > 0 ? rate : Self.savedPace()
        speaking = true
        sayNext(generation)
    }

    func stop() {
        generation += 1
        lines = []
        synth.stopSpeaking(at: .immediate)
        speaking = false
    }

    static func savedPace() -> Float {
        switch UserDefaults.standard.string(forKey: "talkPace") {
        case "fast": return 0.56
        case "normal": return 0.46
        default: return 0.36
        }
    }

    private func sayNext(_ gen: Int) {
        guard gen == generation else { return }
        guard !lines.isEmpty else {
            speaking = false
            return
        }
        let line = lines.removeFirst()
        let utterance = AVSpeechUtterance(string: line)
        utterance.voice = picked(voiceId)
        utterance.rate = pace
        utterance.pitchMultiplier = 0.95
        utterance.preUtteranceDelay = 0.05
        utterance.postUtteranceDelay = 0.45
        synth.speak(utterance)
    }

    private func sentences(_ text: String) -> [String] {
        var parts: [String] = []
        var piece = ""
        for ch in text {
            piece.append(ch)
            if ".!?".contains(ch) {
                let trimmed = piece.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.count > 1 { parts.append(trimmed) }
                piece = ""
            }
        }
        let rest = piece.trimmingCharacters(in: .whitespacesAndNewlines)
        if rest.count > 1 { parts.append(rest) }
        return parts.isEmpty ? [text] : parts
    }

    private func picked(_ voice: String?) -> AVSpeechSynthesisVoice? {
        if let voice, !voice.isEmpty, let chosen = AVSpeechSynthesisVoice(identifier: voice) {
            return chosen
        }
        return Talk.chosenVoice()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.sayNext(self.generation) }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            if self.lines.isEmpty { self.speaking = false }
        }
    }
}

struct VoiceSexButtons: View {
    @AppStorage("voiceSex") private var sex = "m"

    var body: some View {
        HStack(spacing: 8) {
            one("Mężczyzna", "m")
            one("Kobieta", "f")
        }
    }

    private func one(_ title: String, _ value: String) -> some View {
        Button(title) { sex = value }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(sex == value ? Theme.ok : Theme.card, in: Capsule())
            .foregroundStyle(sex == value ? Theme.ink : Theme.text)
    }
}

struct PaceButtons: View {
    @AppStorage("talkPace") private var pace = "normal"

    var body: some View {
        HStack(spacing: 8) {
            paceButton("Wolno", "slow")
            paceButton("Zwykle", "normal")
            paceButton("Szybko", "fast")
        }
        .onAppear {
            if UserDefaults.standard.string(forKey: "paceNormal151") == nil {
                pace = "normal"
                UserDefaults.standard.set("1", forKey: "paceNormal151")
            }
        }
    }

    private func paceButton(_ title: String, _ value: String) -> some View {
        Button { pace = value } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .background(pace == value ? Theme.accent : Theme.card, in: Capsule())
                .foregroundStyle(pace == value ? Color.white : Theme.text)
        }
        .buttonStyle(.plain)
    }
}

struct VoiceControls: View {
    let text: String
    @ObservedObject private var box = VoiceBox.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 16) {
                Button {
                    if box.playing { box.pause() } else { box.resumeOrPlay(text) }
                } label: {
                    Image(systemName: box.playing ? "pause.fill" : "play.fill")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                Button { box.stop() } label: {
                    Image(systemName: "stop.fill")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                Button { box.replay() } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .disabled(box.lastClip == nil && box.lastText.isEmpty)
            }
            .foregroundStyle(Theme.accent)
            if !box.note.isEmpty, box.lastText == text || box.lastText.isEmpty {
                Text(box.note)
                    .font(.caption2)
                    .foregroundStyle(Theme.text2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

@MainActor
final class VoiceBox: NSObject, ObservableObject {
    static let shared = VoiceBox()
    @Published var playing = false
    @Published var note = ""
    @Published var lastText = ""
    private var player: AVAudioPlayer?
    private var job: Task<Void, Never>?
    private var generation = 0
    fileprivate var lastClip: Data?

    func speak(_ text: String, rate: Float, voice: String?) {
        let clean = Talk.spoken(text.replacingOccurrences(of: "*", with: "")).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        generation += 1
        let gen = generation
        job?.cancel()
        player?.stop()
        Speaker.shared.stop()
        lastText = clean
        lastClip = nil
        note = ""
        let key = Secret.load("geminiKey").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            playing = false
            Speaker.shared.speaking = false
            note = "Brak klucza Gemini. Otwórz Ustawienia i wklej klucz Gemini."
            return
        }
        playing = true
        Speaker.shared.speaking = true
        job = Task { [weak self] in
            guard let self else { return }
            do {
                let data = try await GeminiVoice.clip(for: clean, key: key, pace: self.paceName(rate))
                guard gen == self.generation else { return }
                self.lastClip = data
                try self.play(data, speechRate: rate)
            } catch is CancellationError {
                return
            } catch {
                guard gen == self.generation else { return }
                self.playing = false
                Speaker.shared.speaking = false
                self.note = "Gemini nie wygenerował teraz głosu. Spróbuj ponownie. \(error.localizedDescription)"
            }
        }
    }

    func pause() {
        player?.pause()
        playing = false
        Speaker.shared.speaking = false
    }

    func resumeOrPlay(_ text: String) {
        if player != nil, lastText == text, player?.currentTime ?? 0 > 0, player?.isPlaying == false {
            player?.play()
            playing = true
            Speaker.shared.speaking = true
            return
        }
        speak(text, rate: 0, voice: nil)
    }

    func replay() {
        if let lastClip {
            note = ""
            do { try play(lastClip, speechRate: 0) }
            catch {
                playing = false
                Speaker.shared.speaking = false
                note = "Nie udało się odtworzyć nagrania Gemini. Spróbuj ponownie."
            }
            return
        }
        if !lastText.isEmpty { speak(lastText, rate: 0, voice: nil) }
    }

    func dropCache() {
        generation += 1
        job?.cancel()
        player?.stop()
        player = nil
        lastClip = nil
        playing = false
        Speaker.shared.speaking = false
    }

    func stop() {
        generation += 1
        job?.cancel()
        player?.stop()
        player = nil
        playing = false
        Speaker.shared.speaking = false
    }

    private func play(_ data: Data, speechRate: Float) throws {
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try AVAudioSession.sharedInstance().setActive(true)
        let audio = try AVAudioPlayer(data: data)
        audio.enableRate = true
        audio.rate = geminiPace(speechRate)
        audio.delegate = self
        audio.prepareToPlay()
        player = audio
        guard audio.play() else { throw GeminiError.badResponse }
        playing = true
        Speaker.shared.speaking = true
    }

    private func geminiPace(_ speechRate: Float) -> Float {
        switch paceName(speechRate) {
        case "slow": return 0.92
        case "fast": return 1.08
        default: return 1.0
        }
    }

    private func paceName(_ speechRate: Float) -> String {
        if speechRate > 0.2 {
            if speechRate < 0.42 { return "slow" }
            if speechRate < 0.55 { return "normal" }
            return "fast"
        }
        return UserDefaults.standard.string(forKey: "talkPace") ?? "normal"
    }
}

extension VoiceBox: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            VoiceBox.shared.playing = false
            Speaker.shared.speaking = false
            if !flag { VoiceBox.shared.note = "Odtwarzanie głosu Gemini zostało przerwane." }
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            VoiceBox.shared.playing = false
            Speaker.shared.speaking = false
            VoiceBox.shared.note = "Nie udało się odczytać nagrania Gemini. Spróbuj ponownie."
        }
    }
}
