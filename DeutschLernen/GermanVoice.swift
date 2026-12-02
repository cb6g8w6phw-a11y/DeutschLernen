import SwiftUI

struct GermanVoicesView: View {
    var body: some View {
        Form {
            Section("Głos Gemini") {
                Text("Wszystkie przykłady, dialogi i odsłuchy są generowane przez Google Gemini. Wymagają internetu i klucza Gemini.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Odsłuchaj próbkę") {
                    Talk.de("Guten Tag! Wie geht es Ihnen heute? Ich lerne Deutsch.")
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
