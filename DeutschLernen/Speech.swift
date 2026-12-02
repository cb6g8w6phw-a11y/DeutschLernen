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

    private let male = ["nPczCjzI2devNBz1zQrb", "onwK4e9ZLuTAKqWW03F9"]
    private let female = ["21m00Tcm4TlvDq8ikWAM", "MF3mGyEYCl7XYWbV9V6O"]

    func speak(_ text: String, rate: Float, voice: String?) {
        let clean = Talk.spoken(text.replacingOccurrences(of: "*", with: "")).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        generation += 1
        let gen = generation
        job?.cancel()
        player?.stop()
        Speaker.shared.stop()
        lastText = clean
        note = ""
        let geminiOn = UserDefaults.standard.object(forKey: "geminiVoice") as? Bool ?? true
        let geminiKey = Secret.load("geminiKey").trimmingCharacters(in: .whitespacesAndNewlines)
        let elevenKey = Secret.load("elevenKey").trimmingCharacters(in: .whitespacesAndNewlines)
        playing = true
        Speaker.shared.speaking = true
        job = Task { [weak self] in
            guard let self else { return }
            if geminiOn, !geminiKey.isEmpty {
                do {
                    let data = try await GeminiVoice.clip(for: clean, key: geminiKey, pace: self.paceName(rate))
                    guard gen == self.generation else { return }
                    self.lastClip = data
                    try self.play(data, speechRate: rate)
                    return
                } catch is CancellationError {
                    return
                } catch {
                    guard gen == self.generation else { return }
                    self.note = "Głos Gemini niedostępny. Czytam głosem zapasowym."
                }
            }
            guard !elevenKey.isEmpty else {
                self.playing = false
                Speaker.shared.speaking = false
                if self.note.isEmpty {
                    self.note = "Brak klucza Gemini. Ustawienia → wklej klucz, wtedy mówi Gemini."
                }
                Speaker.shared.speak(clean, rate: rate, voice: voice)
                return
            }
            do {
                let data = try await self.fetch(clean, key: elevenKey)
                guard gen == self.generation else { return }
                self.lastClip = data
                try self.play(data, speechRate: rate)
            } catch is CancellationError {
                return
            } catch {
                guard gen == self.generation else { return }
                self.playing = false
                Speaker.shared.speaking = false
                self.note = self.message(error)
                Speaker.shared.speak(clean, rate: rate, voice: voice)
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
            do { try play(lastClip, speechRate: 0) } catch {
                note = "Nie dało się odtworzyć nagrania jeszcze raz."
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
        audio.play()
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

    private func fetch(_ text: String, key: String) async throws -> Data {
        let sex = UserDefaults.standard.string(forKey: "voiceSex")
        let voices = sex == "f" ? female : male
        let pace = UserDefaults.standard.string(forKey: "talkPace") ?? "slow"
        let speed = pace == "fast" ? 1.12 : (pace == "normal" ? 1.0 : 0.82)
        var last = "ElevenLabs nie oddał nagrania."
        for voice in voices {
            var req = URLRequest(url: URL(string: "https://api.elevenlabs.io/v1/text-to-speech/\(voice)?output_format=mp3_44100_128")!)
            req.httpMethod = "POST"
            req.timeoutInterval = 35
            req.setValue(key, forHTTPHeaderField: "xi-api-key")
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue("audio/mpeg", forHTTPHeaderField: "Accept")
            let body: [String: Any] = [
                "text": text,
                "model_id": "eleven_multilingual_v2",
                "language_code": "de",
                "voice_settings": [
                    "stability": 0.62,
                    "similarity_boost": 0.8,
                    "style": 0.0,
                    "use_speaker_boost": true,
                    "speed": speed
                ]
            ]
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if (200..<300).contains(code), !data.isEmpty { return data }
            last = String(data: data, encoding: .utf8) ?? ""
            if code == 401 { throw ElevenFail.rejected }
            if code == 429 { throw ElevenFail.limit }
        }
        throw ElevenFail.other(last)
    }

    private func message(_ error: Error) -> String {
        if let url = error as? URLError {
            switch url.code {
            case .notConnectedToInternet, .dataNotAllowed, .networkConnectionLost:
                return "Brak internetu. Naturalny głos potrzebuje sieci. Na razie mówię głosem iPhone'a."
            case .timedOut:
                return "ElevenLabs nie zdążył. Spróbuj odtworzyć jeszcze raz."
            default:
                return "Nie udało się pobrać głosu. Na razie mówię głosem iPhone'a."
            }
        }
        if let fail = error as? ElevenFail {
            switch fail {
            case .rejected: return "Klucz ElevenLabs odrzucony. Wklej go jeszcze raz w Ustawieniach."
            case .limit: return "Limit ElevenLabs na dziś. Odczekaj albo sprawdź konto."
            case .other: return "Synteza mowy nie wyszła. Na razie mówię głosem iPhone'a."
            }
        }
        return "Synteza mowy nie wyszła. Na razie mówię głosem iPhone'a."
    }
}

private enum ElevenFail: Error {
    case rejected, limit, other(String)
}

extension VoiceBox: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            VoiceBox.shared.playing = false
            Speaker.shared.speaking = false
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            VoiceBox.shared.playing = false
            Speaker.shared.speaking = false
            VoiceBox.shared.note = "Nagranie jest uszkodzone. Stuknij odtwórz jeszcze raz."
        }
    }
}

@MainActor
final class Mic: ObservableObject {
    @Published var text = ""
    @Published var listening = false
    @Published var note = ""
    @Published var level: Double = 0
    @Published var wantsPrompt = false

    private var prefer = "de-DE"
    private var recognizer = SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))
    private var engine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var tapped = false
    private var recorder: AVAudioRecorder?
    private var recordURL: URL?
    private var ear: CaptureEar?
    private var queueEar: QueueEar?
    private var meter = Meter()
    private var generation = 0
    private var heardError: String?

    func arm(_ locale: String) {
        prefer = locale
    }

    func toggle() {
        if listening {
            stop()
            return
        }
        let audio = AVCaptureDevice.authorizationStatus(for: .audio)
        let speech = SFSpeechRecognizer.authorizationStatus()
        if audio == .authorized, speech == .authorized {
            begin()
            return
        }
        if audio == .denied || audio == .restricted || speech == .denied || speech == .restricted {
            note = permissionLine() + " iPhone nie zapyta drugi raz. Ustawienia → Prywatność → Mikrofon i Rozpoznawanie mowy → włącz Deutsch albo LiveContainer."
            wantsPrompt = false
            return
        }
        allowPrompt()
    }

    func allowPrompt() {
        let before = AVCaptureDevice.authorizationStatus(for: .audio)
        note = "Wysyłam pytanie do iPhone'a…"
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            AVAudioApplication.requestRecordPermission { sessionOK in
                SFSpeechRecognizer.requestAuthorization { speech in
                    Task { @MainActor in
                        let micOK = granted || sessionOK
                        let window = before == .notDetermined
                            ? "iPhone powinien pokazać pytanie."
                            : "iPhone nie pokaże pytania drugi raz, decyzja już była."
                        let speechOK = speech == .authorized
                        self.note = "Mikrofon: \(micOK ? "tak" : "nie"). Rozpoznawanie mowy: \(speechOK ? "tak" : "nie"). \(window)"
                        self.wantsPrompt = false
                        guard micOK else { return }
                        self.begin()
                    }
                }
            }
        }
    }

    func permissionLine() -> String {
        let audio: String
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .notDetermined: audio = "jeszcze niepytany"
        case .authorized: audio = "zgoda jest"
        case .denied: audio = "odmowa"
        case .restricted: audio = "zablokowany"
        @unknown default: audio = "nieznany"
        }
        let speech: String
        switch SFSpeechRecognizer.authorizationStatus() {
        case .notDetermined: speech = "jeszcze niepytany"
        case .authorized: speech = "zgoda jest"
        case .denied: speech = "odmowa"
        case .restricted: speech = "zablokowany"
        @unknown default: speech = "nieznany"
        }
        return "Mikrofon: \(audio). Rozpoznawanie mowy: \(speech)."
    }

    static func plain(_ error: Error) -> String {
        let raw = error.localizedDescription.lowercased()
        if raw.contains("no speech") || raw.contains("nie wykryto") {
            return "Słucham dalej. Powiedz całe zdanie, nie pojedyncze słowo."
        }
        if raw.contains("denied") || raw.contains("not authorized") || raw.contains("niedozwol") {
            return "Brak zgody. Ustawienia → Prywatność → Mikrofon i Rozpoznawanie mowy → LiveContainer."
        }
        return error.localizedDescription
    }

    private func begin() {
        Task { await boot() }
    }

    private func boot() async {
        stopAll()
        generation += 1
        let token = generation
        Talk.stop()
        text = ""
        level = 0
        heardError = nil
        meter.peak = 0
        rearmCount = 0
        note = "Włączam mikrofon…"
        guard pickRecognizer() else {
            listening = false
            return
        }
        let allowed = await askMic()
        guard token == generation else { return }

        do {
            try calmSession()
            try startQueue()
            listening = true
            note = "Słucham. Mów całe zdanie."
            watch(token)
            return
        } catch {
            stopQueue()
            heardError = error.localizedDescription
        }
        guard token == generation else { return }

        do {
            try await startCapture()
            listening = true
            note = "Słucham. Mów całe zdanie."
            watch(token)
            return
        } catch {
            ear?.stop()
            ear = nil
            stopEngine()
            heardError = error.localizedDescription
        }
        guard token == generation else { return }

        do {
            try calmSession()
            try startRecorder()
            listening = true
            note = "Nagrywam. Powiedz zdanie i stuknij kwadrat."
            return
        } catch {
            let prior = heardError.map { " \($0)" } ?? ""
            if allowed {
                note = "Nie mogę włączyć mikrofonu. Zamknij inne aplikacje w LiveContainer, odpal Deutsch samą, bez podziału ekranu, i stuknij jeszcze raz. (\(error.localizedDescription)\(prior))"
            } else {
                note = "Brak zgody. Ustawienia → Prywatność → Mikrofon → włącz LiveContainer."
            }
            listening = false
        }
    }

    private func watch(_ token: Int) {
        Task { @MainActor in
            while token == self.generation, self.listening {
                try? await Task.sleep(nanoseconds: 200_000_000)
                self.level = Double(min(1, self.meter.peak * 8))
                if !self.text.isEmpty {
                    self.note = "Słyszę…"
                } else if self.meter.peak > 0.012 {
                    self.note = "Słyszę głos…"
                }
            }
        }
    }

    private func askMic() async -> Bool {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            return true
        case .denied:
            return false
        default:
            return await withCheckedContinuation { cont in
                AVAudioApplication.requestRecordPermission { ok in
                    cont.resume(returning: ok)
                }
            }
        }
    }

    private func calmSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .mixWithOthers, .allowBluetoothHFP])
        try session.setActive(true)
    }

    private func pickRecognizer() -> Bool {
        // This microphone is used to assess German. Falling back to Polish or
        // the iPhone's UI language silently transcribes the wrong language.
        guard let selected = SFSpeechRecognizer(locale: Locale(identifier: prefer)),
              selected.isAvailable else {
            recognizer = nil
            note = "Rozpoznawanie niemieckiej mowy jest teraz niedostępne. Spróbuj ponownie później albo wpisz zdanie ręcznie."
            return false
        }
        recognizer = selected
        return true
    }

    private var rearmCount = 0

    private func handleSpeech(_ result: SFSpeechRecognitionResult?, _ error: Error?) {
        if let result {
            let said = result.bestTranscription.formattedString
            if !said.isEmpty { text = said }
        }
        if result?.isFinal == true, !text.isEmpty {
            finishListen()
            return
        }
        guard let error, text.isEmpty, listening else { return }
        let raw = error.localizedDescription.lowercased()
        if raw.contains("no speech") || raw.contains("nie wykryto"), rearmCount < 5 {
            rearmCount += 1
            note = meter.peak > 0.012 ? "Słyszę głos. Mów całe zdanie." : "Słucham. Mów bliżej dolnej krawędzi telefonu."
            rearm()
            return
        }
        note = Self.plain(error)
    }

    private func rearm() {
        task?.cancel()
        let request = makeRequest()
        self.request = request
        ear?.request = request
        queueEar?.request = request
        task = recognizer?.recognitionTask(with: request) { result, error in
            Task { @MainActor in
                self.handleSpeech(result, error)
            }
        }
    }

    private func makeRequest() -> SFSpeechAudioBufferRecognitionRequest {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        request.taskHint = .dictation
        return request
    }

    private func listen(to request: SFSpeechAudioBufferRecognitionRequest) {
        task = recognizer?.recognitionTask(with: request) { result, error in
            Task { @MainActor in
                self.handleSpeech(result, error)
            }
        }
    }

    private func startEngine() throws {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        request.taskHint = .dictation
        self.request = request
        meter.peak = 0
        var last = "brak formatu"
        for attempt in 0..<3 {
            let engine = AVAudioEngine()
            self.engine = engine
            let input = engine.inputNode
            let output = input.outputFormat(forBus: 0)
            let incoming = input.inputFormat(forBus: 0)
            let hw: AVAudioFormat?
            if output.sampleRate > 0, output.channelCount > 0 { hw = output }
            else if incoming.sampleRate > 0, incoming.channelCount > 0 { hw = incoming }
            else { hw = nil }
            if let hw {
                let meter = self.meter
                try? engine.connect(input, to: engine.mainMixerNode, format: hw)
                engine.mainMixerNode.outputVolume = 0
                input.installTap(onBus: 0, bufferSize: 1024, format: hw) { buffer, _ in
                    request.append(buffer)
                    meter.eat(buffer)
                }
                tapped = true
                engine.prepare()
                try engine.start()
                task = recognizer?.recognitionTask(with: request) { result, error in
                    Task { @MainActor in
                        if let result {
                            let said = result.bestTranscription.formattedString
                            if !said.isEmpty { self.text = said }
                        }
                        if let error {
                            self.heardError = error.localizedDescription
                            self.note = Self.plain(error)
                        }
                        if result?.isFinal == true, !self.text.isEmpty { self.finishListen() }
                    }
                }
                return
            }
            engine.stop()
            self.engine = nil
            last = "format 0, próba \(attempt + 1)"
            Thread.sleep(forTimeInterval: 0.12)
        }
        throw NSError(domain: "Mic", code: 2, userInfo: [NSLocalizedDescriptionKey: last])
    }

    private func startCapture() async throws {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        self.request = request
        let ear = CaptureEar()
        ear.request = request
        ear.meter = meter
        try await ear.start()
        self.ear = ear
        listen(to: request)
    }

    private func startQueue() throws {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        request.taskHint = .dictation
        self.request = request
        let ear = QueueEar(request: request, meter: meter)
        try ear.start()
        queueEar = ear
        listen(to: request)
    }

    private func stopQueue() {
        queueEar?.stop()
        queueEar = nil
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
    }

    private func startRecorder() throws {
        let folders = [
            URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true),
            FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first,
            FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        ].compactMap { $0 }
        let rate = AVAudioSession.sharedInstance().sampleRate > 0 ? AVAudioSession.sharedInstance().sampleRate : 16_000
        let formats: [(String, [String: Any])] = [
            ("mowa.caf", [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: rate,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: false
            ]),
            ("mowa.m4a", [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue
            ])
        ]
        var writable = 0
        for folder in folders {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let probe = folder.appendingPathComponent("probe.txt")
            if (try? Data("x".utf8).write(to: probe)) != nil { writable += 1 }
            for (name, settings) in formats {
                let url = folder.appendingPathComponent(name)
                try? FileManager.default.removeItem(at: url)
                guard let rec = try? AVAudioRecorder(url: url, settings: settings) else { continue }
                rec.prepareToRecord()
                if rec.record() {
                    recorder = rec
                    recordURL = url
                    return
                }
            }
        }
        let session = AVAudioSession.sharedInstance()
        let inputs = session.currentRoute.inputs.map(\.portName).joined(separator: ", ")
        let seen = session.availableInputs?.map(\.portName).joined(separator: ", ") ?? ""
        throw NSError(
            domain: "Mic",
            code: 3,
            userInfo: [NSLocalizedDescriptionKey: "zapis \(writable), trasa \(inputs.isEmpty ? "pusta" : inputs), widzi \(seen.isEmpty ? "nic" : seen)"]
        )
    }

    func stop() {
        if recorder?.isRecording == true {
            recorder?.stop()
            recorder = nil
            note = "Rozpoznaję…"
            recognizeFile()
            return
        }
        finishListen()
    }

    private func finishListen() {
        ear?.stop()
        ear = nil
        stopQueue()
        stopEngine()
        listening = false
        if note.hasPrefix("Słyszę") || note.hasPrefix("Słucham") || note == "Włączam mikrofon…" {
            note = ""
        }
    }

    private func stopEngine() {
        if let engine {
            if tapped {
                engine.inputNode.removeTap(onBus: 0)
                tapped = false
            }
            if engine.isRunning { engine.stop() }
        }
        engine = nil
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
    }

    private func stopAll() {
        recorder?.stop()
        recorder = nil
        ear?.stop()
        ear = nil
        stopQueue()
        stopEngine()
        listening = false
    }

    private func recognizeFile() {
        guard let url = recordURL else {
            listening = false
            note = "Nie ma nagrania."
            return
        }
        let req = SFSpeechURLRecognitionRequest(url: url)
        req.shouldReportPartialResults = false
        recognizer?.recognitionTask(with: req) { result, error in
            Task { @MainActor in
                if let result {
                    self.text = result.bestTranscription.formattedString
                    if result.isFinal {
                        self.listening = false
                        self.note = ""
                    }
                } else if error != nil {
                    self.listening = false
                    self.note = "Nie rozpoznałem mowy. Powiedz jeszcze raz albo użyj plusa i wpisz."
                }
            }
        }
    }
}

final class QueueEar {
    let meter: Meter
    var request: SFSpeechAudioBufferRecognitionRequest
    private var queue: AudioQueueRef?
    private var rate: Double = 16_000

    init(request: SFSpeechAudioBufferRecognitionRequest, meter: Meter) {
        self.request = request
        self.meter = meter
    }

    func start() throws {
        let sessionRate = AVAudioSession.sharedInstance().sampleRate
        rate = sessionRate > 8_000 ? sessionRate : 16_000
        var desc = AudioStreamBasicDescription(
            mSampleRate: rate,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked,
            mBytesPerPacket: 2,
            mFramesPerPacket: 1,
            mBytesPerFrame: 2,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 16,
            mReserved: 0
        )
        let pointer = Unmanaged.passUnretained(self).toOpaque()
        var created: AudioQueueRef?
        let made = AudioQueueNewInput(&desc, { user, queue, buffer, _, _, _ in
            guard let user else { return }
            let ear = Unmanaged<QueueEar>.fromOpaque(user).takeUnretainedValue()
            ear.consume(buffer)
            AudioQueueEnqueueBuffer(queue, buffer, 0, nil)
        }, pointer, nil, nil, 0, &created)
        guard made == noErr, let created else {
            throw NSError(domain: "Mic", code: 8, userInfo: [NSLocalizedDescriptionKey: "kolejka \(made)"])
        }
        queue = created
        let bytes = UInt32(rate / 10) * 2
        for _ in 0..<3 {
            var buffer: AudioQueueBufferRef?
            guard AudioQueueAllocateBuffer(created, bytes, &buffer) == noErr, let buffer else { continue }
            AudioQueueEnqueueBuffer(created, buffer, 0, nil)
        }
        let started = AudioQueueStart(created, nil)
        guard started == noErr else {
            AudioQueueDispose(created, true)
            queue = nil
            throw NSError(domain: "Mic", code: 9, userInfo: [NSLocalizedDescriptionKey: "start kolejki \(started)"])
        }
    }

    func stop() {
        guard let queue else { return }
        self.queue = nil
        AudioQueueStop(queue, false)
        AudioQueueDispose(queue, false)
    }

    private func consume(_ buffer: AudioQueueBufferRef) {
        let bytes = Int(buffer.pointee.mAudioDataByteSize)
        let frames = bytes / 2
        guard frames > 0,
              let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate, channels: 1, interleaved: false),
              let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames)),
              let dest = pcm.floatChannelData?[0] else { return }
        let source = buffer.pointee.mAudioData.assumingMemoryBound(to: Int16.self)
        pcm.frameLength = AVAudioFrameCount(frames)
        for index in 0..<frames {
            dest[index] = Float(source[index]) / 32768
        }
        request.append(pcm)
        meter.eat(pcm)
    }
}

final class CaptureEar: NSObject, AVCaptureAudioDataOutputSampleBufferDelegate {
    var request: SFSpeechAudioBufferRecognitionRequest?
    var meter: Meter?
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "deutsch.capture")

    func start() async throws {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            queue.async {
                do {
                    self.session.usesApplicationAudioSession = false
                    self.session.beginConfiguration()
                    self.session.inputs.forEach { self.session.removeInput($0) }
                    self.session.outputs.forEach { self.session.removeOutput($0) }
                    guard let device = AVCaptureDevice.default(for: .audio) else {
                        throw NSError(domain: "Mic", code: 4, userInfo: [NSLocalizedDescriptionKey: "brak urządzenia audio"])
                    }
                    let input = try AVCaptureDeviceInput(device: device)
                    guard self.session.canAddInput(input) else {
                        throw NSError(domain: "Mic", code: 5, userInfo: [NSLocalizedDescriptionKey: "nie mogę podłączyć mikrofonu"])
                    }
                    self.session.addInput(input)
                    let output = AVCaptureAudioDataOutput()
                    output.setSampleBufferDelegate(self, queue: self.queue)
                    guard self.session.canAddOutput(output) else {
                        throw NSError(domain: "Mic", code: 6, userInfo: [NSLocalizedDescriptionKey: "brak wyjścia audio"])
                    }
                    self.session.addOutput(output)
                    self.session.commitConfiguration()
                    self.session.startRunning()
                    if self.session.isRunning {
                        cont.resume()
                    } else {
                        cont.resume(throwing: NSError(domain: "Mic", code: 7, userInfo: [NSLocalizedDescriptionKey: "sesja kamery-audio nie ruszyła"]))
                    }
                } catch {
                    cont.resume(throwing: error)
                }
            }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

    deinit {
        if session.isRunning { session.stopRunning() }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let buffer = Self.pcm(sampleBuffer) else { return }
        request?.append(buffer)
        meter?.eat(buffer)
    }

    private static func pcm(_ sampleBuffer: CMSampleBuffer) -> AVAudioPCMBuffer? {
        guard let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbdPtr = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc) else { return nil }
        var asbd = asbdPtr.pointee
        guard let src = AVAudioFormat(streamDescription: &asbd) else { return nil }
        let frames = AVAudioFrameCount(CMSampleBufferGetNumSamples(sampleBuffer))
        guard frames > 0, let dst = AVAudioPCMBuffer(pcmFormat: src, frameCapacity: frames) else { return nil }
        dst.frameLength = frames
        guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else { return nil }
        var length = 0
        var dataPointer: UnsafeMutablePointer<Int8>?
        guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &dataPointer) == kCMBlockBufferNoErr,
              let dataPointer else { return nil }
        let bytes = Int(frames) * Int(asbd.mBytesPerFrame == 0 ? asbd.mBitsPerChannel / 8 : asbd.mBytesPerFrame)
        guard bytes > 0, length >= bytes else { return nil }
        if let channels = dst.floatChannelData {
            dataPointer.withMemoryRebound(to: Float.self, capacity: Int(frames)) { ptr in
                channels[0].update(from: ptr, count: Int(frames))
            }
        } else if let channels = dst.int16ChannelData {
            dataPointer.withMemoryRebound(to: Int16.self, capacity: Int(frames)) { ptr in
                channels[0].update(from: ptr, count: Int(frames))
            }
        } else {
            return nil
        }
        return dst
    }
}

final class Meter: @unchecked Sendable {
    var peak: Float = 0

    func eat(_ buffer: AVAudioPCMBuffer) {
        let count = Int(buffer.frameLength)
        guard count > 0 else { return }
        var energy: Float = 0
        if let channel = buffer.floatChannelData?[0] {
            for index in 0..<count {
                let sample = channel[index]
                energy += sample * sample
            }
        } else if let channel = buffer.int16ChannelData?[0] {
            for index in 0..<count {
                let sample = Float(channel[index]) / 32768
                energy += sample * sample
            }
        } else {
            return
        }
        let rms = sqrt(energy / Float(count))
        peak = max(peak * 0.85, rms)
    }
}

enum Heard {
    static func parts(target: String, heard: String) -> [(word: String, ok: Bool)] {
        let bag = Set(Normalizer.clean(heard).split(separator: " ").map { String($0.filter(\.isLetter)) })
        return target.split(separator: " ").map { raw in
            let token = String(raw)
            let key = Normalizer.clean(token).filter(\.isLetter)
            let ok = key.count > 1 && bag.contains(where: { $0 == key || $0.contains(key) || key.contains($0) })
            return (token, ok)
        }
    }
}

extension View {
    func micPrompt(_ mic: Mic) -> some View {
        modifier(MicPrompt(mic: mic))
    }
}

private struct MicPrompt: ViewModifier {
    @ObservedObject var mic: Mic

    func body(content: Content) -> some View {
        content.alert("Dostęp do mikrofonu", isPresented: $mic.wantsPrompt) {
            Button("Pozwól") { mic.allowPrompt() }
            Button("Nie teraz", role: .cancel) {}
        } message: {
            Text("Aplikacja chce dostępu do mikrofonu, żeby słyszeć, jak mówisz po niemiecku.")
        }
    }
}
