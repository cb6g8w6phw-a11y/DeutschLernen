import SwiftUI

struct DeTurn {
    let speaker: String
    let text: String
}

/// Compatibility facade for the existing dialogue screens.
/// All playback is delegated to VoiceBox, which uses Gemini TTS only.
@MainActor
final class GermanVoice {
    static let shared = GermanVoice()
    static let sample = "Größe: 12,50 €. Käse, süß und spät. Die Tür ist zu. Ich heiße Jürgen."

    private init() {}

    func speak(text: String, voiceID: String? = nil) {
        Talk.de(text)
    }

    func speak(lines: [DeTurn], force: String? = nil) {
        let dialogue = lines.map { "\($0.speaker): \($0.text)" }.joined(separator: "\n")
        Talk.de(dialogue)
    }

    func stop() { VoiceBox.shared.stop() }
    func pause() { VoiceBox.shared.pause() }
    func resume() { VoiceBox.shared.resumeOrPlay(VoiceBox.shared.lastText) }
    func replay() { VoiceBox.shared.replay() }
}

struct LocalPlayBar: View {
    @ObservedObject private var box = VoiceBox.shared

    var body: some View {
        VoiceControls(text: box.lastText)
    }
}

struct GermanVoicesView: View {
    var body: some View {
        Form {
            Section("Głos Gemini") {
                Text("Wszystkie przykłady, dialogi i odsłuchy są generowane przez Google Gemini. Wymagają internetu i klucza Gemini.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Odsłuchaj próbkę") {
                    Talk.de(GermanVoice.sample)
                }
                PaceButtons()
                VoiceSexButtons()
            }
            Section("Gdy Gemini nie działa") {
                Text("Aplikacja pokaże błąd i nie przełączy się na głos iPhone’a ani innego dostawcy.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Głos Gemini")
        .scrollContentBackground(.hidden)
        .containerBackground(for: .navigation) { NightGlow() }
        .onDisappear { Talk.stop() }
    }
}
