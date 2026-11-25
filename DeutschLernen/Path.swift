import SwiftUI

enum PaceMath {
    static func perDay(_ minutes: Int) -> Int {
        switch minutes {
        case 10: return 8
        case 30: return 22
        case 60: return 40
        default: return 15
        }
    }
}

struct PaceBars: View {
    let rows: [(String, Int)]
    let minutes: Int

    var body: some View {
        let per = max(PaceMath.perDay(minutes), 1)
        let months = rows.map { Double($0.1) / Double(per * 30) }
        let top = max(months.max() ?? 1, 0.4)
        VStack(alignment: .leading, spacing: 8) {
            Text("Miesiące do domknięcia poziomu przy \(minutes) min")
                .font(.caption)
                .foregroundStyle(Theme.text2)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    let value = months[index]
                    VStack(spacing: 4) {
                        Text(value < 0.15 ? "0" : "\(Int(value.rounded(.up)))")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.text)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Theme.gradient)
                            .frame(height: max(8, 110 * value / top))
                        Text(row.0).font(.caption2.weight(.semibold)).foregroundStyle(Theme.text)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 160, alignment: .bottom)
        }
    }
}

struct MinutePick: View {
    @Binding var minutes: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach([10, 20, 30, 60], id: \.self) { n in
                Button {
                    minutes = n
                } label: {
                    Text("\(n)")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(minutes == n ? Theme.accent : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct PaceSheet: View {
    @EnvironmentObject var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("dailyMinutes") private var dailyMinutes = 20
    @AppStorage("goalLevel") private var goalLevel = "A2"
    var onDone: () -> Void

    var body: some View {
        let bands = store.bandProgress()
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ile minut dziennie?")
                        .font(.title2.bold())
                    Text("Wykres pokazuje, po ilu miesiącach domkniesz każdy poziom, licząc od słów, których jeszcze nie umiesz.")
                        .foregroundStyle(Theme.text2)
                    MinutePick(minutes: $dailyMinutes)
                    Text("\(PaceMath.perDay(dailyMinutes)) nowych słów dziennie. 20 minut to 15 słów, tak jak jedna porządna sesja.")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    PaceBars(
                        rows: bands.map { ($0.name, max(0, $0.total - $0.known)) },
                        minutes: dailyMinutes
                    )
                    .padding(16)
                    .themedCard()
                    Picker("Cel", selection: $goalLevel) {
                        Text("A1").tag("A1")
                        Text("A2").tag("A2")
                        Text("B1").tag("B1")
                        Text("B2").tag("B2")
                    }
                    .pickerStyle(.segmented)
                    Button {
                        onDone()
                        dismiss()
                    } label: {
                        Text("Tak będę się uczyć").primaryButton()
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .containerBackground(for: .navigation) { NightGlow() }
            .navigationTitle("Tempo")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
    }
}

struct DailyDoor: View {
    @EnvironmentObject var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("dailyMinutes") private var dailyMinutes = 20
    var onSeen: () -> Void

    var body: some View {
        let line = DayLines.today()
        VStack(alignment: .leading, spacing: 16) {
            Text("Dzień \(max(store.streak, 1))")
                .font(.system(size: 42, weight: .bold, design: .rounded))
            Text(store.streak > 1 ? "Seria żyje. Jeden krótki powrót i nie spada." : "Zacznij serię. Jutro aplikacja będzie na Ciebie czekać.")
                .foregroundStyle(Theme.text2)
            VStack(alignment: .leading, spacing: 8) {
                Text(line.0).font(.title3.bold())
                Text(line.1).foregroundStyle(Theme.text2)
                Button("Odtwórz") { Talk.de(line.0) }
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.accent)
            }
            .padding(16)
            .themedCard()
            Text("Dziś: \(PaceMath.perDay(dailyMinutes)) słów, około \(dailyMinutes) min.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            NavigationLink {
                FifteenView()
            } label: {
                Text("15 słów na dziś").primaryButton()
            }
            .buttonStyle(.plain)
            Button("Później") {
                onSeen()
                dismiss()
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(Theme.text2)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Theme.bg)
        .onAppear { onSeen() }
    }
}

struct PlacementTest: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("goalLevel") private var goalLevel = "A2"
    @AppStorage("band") private var band = "A1"
    @AppStorage("placedLevel") private var placedLevel = ""
    var onDone: () -> Void

    @State private var index = 0
    @State private var correct: [String: Int] = [:]
    @State private var picked: Int?
    @State private var finished = false

    private struct Item {
        let band: String
        let ask: String
        let options: [String]
        let answer: Int
    }

    private let items: [Item] = [
        Item(band: "A1", ask: "Jak powiedzieć: jestem chory.", options: ["Ich bin krank.", "Ich habe krank.", "Ich bin Krankheit."], answer: 0),
        Item(band: "A1", ask: "Rodzajnik: ___ Tür (drzwi).", options: ["der", "die", "das"], answer: 1),
        Item(band: "A2", ask: "Wczoraj pracowałem do ósmej.", options: ["Ich arbeite gestern bis acht.", "Ich habe gestern bis acht gearbeitet.", "Ich bin gestern arbeiten."], answer: 1),
        Item(band: "A2", ask: "Muszę iść do lekarza.", options: ["Ich muss zum Arzt.", "Ich muss zu der Arzt.", "Ich mag Arzt gehen."], answer: 0),
        Item(band: "B1", ask: "Zostałem w domu, bo byłem chory.", options: ["Ich bin zu Hause geblieben, weil ich krank war.", "Ich habe zu Hause geblieben, weil ich krank.", "Ich blieb zu Hause, darum ich krank."], answer: 0),
        Item(band: "B1", ask: "Gdybym miał czas, przyjechałbym.", options: ["Wenn ich Zeit hätte, würde ich kommen.", "Wenn ich Zeit habe, ich käme.", "Hätte ich Zeit, ich komme."], answer: 0),
        Item(band: "B2", ask: "Auto jest właśnie naprawiane.", options: ["Das Auto wird gerade repariert.", "Das Auto repariert sich gerade.", "Das Auto ist reparieren gerade."], answer: 0),
        Item(band: "B2", ask: "Mimo że pada, pracujemy.", options: ["Obwohl es regnet, arbeiten wir.", "Trotz es regnet, arbeiten wir.", "Obwohl es regnet, wir arbeiten."], answer: 0)
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                if finished {
                    let outcome = result()
                    Text("Znasz: \(outcome.known)").font(.largeTitle.bold())
                    Text(outcome.line).foregroundStyle(Theme.text2)
                    Text("Cel ustawiony na \(outcome.next). Możesz go zmienić w postępach.")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    Button("Zapisz i pokaż tempo") {
                        goalLevel = outcome.next
                        band = outcome.known == "start" ? "A1" : outcome.known
                        placedLevel = outcome.known
                        onDone()
                        dismiss()
                    }
                    .buttonStyle(.plain)
                    .primaryButton()
                } else {
                    let item = items[index]
                    Text("\(index + 1) z \(items.count) · \(item.band)")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    Text(item.ask).font(.title3.bold())
                    ForEach(item.options.indices, id: \.self) { i in
                        Button {
                            guard picked == nil else { return }
                            picked = i
                            if i == item.answer {
                                correct[item.band, default: 0] += 1
                                Haptic.good()
                            } else {
                                Haptic.bad()
                            }
                        } label: {
                            Text(item.options[i])
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 58)
                                .background(fill(i, item.answer), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    if picked != nil {
                        Text(picked == item.answer ? "Dobrze." : "Poprawnie: \(item.options[item.answer])")
                            .foregroundStyle(picked == item.answer ? Theme.ok : Theme.bad)
                        Button(index + 1 >= items.count ? "Wynik" : "Dalej") {
                            if index + 1 >= items.count { finished = true }
                            else { index += 1; picked = nil }
                        }
                        .buttonStyle(.plain)
                        .primaryButton()
                    }
                }
                Spacer()
            }
            .padding(20)
            .containerBackground(for: .navigation) { NightGlow() }
            .navigationTitle("Szybki test")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func result() -> (known: String, next: String, line: String) {
        let order = ["A1", "A2", "B1", "B2"]
        var known = "start"
        for name in order {
            if (correct[name] ?? 0) >= 2 { known = name } else { break }
        }
        let next: String
        switch known {
        case "A1": next = "A2"
        case "A2": next = "B1"
        case "B1": next = "B2"
        case "B2": next = "B2"
        default: next = "A1"
        }
        let line: String
        if known == "start" {
            line = "A1 jeszcze się nie trzyma. Zaczynasz od podstaw, bez powitań."
        } else if known == "B2" {
            line = "Test B2 zaliczony. Dalej są trudniejsze zdania z pracy i urzędu."
        } else {
            line = "\(known) masz. Następny krok to \(next)."
        }
        return (known, next, line)
    }

    private func fill(_ i: Int, _ answer: Int) -> Color {
        guard let picked else { return Color.white.opacity(0.08) }
        if i == answer { return Theme.ok.opacity(0.85) }
        if i == picked { return Theme.bad.opacity(0.85) }
        return Color.white.opacity(0.05)
    }
}

struct FifteenView: View {
    @EnvironmentObject var store: LearningStore
    @AppStorage("band") private var band = "A1"
    @AppStorage("goalLevel") private var goalLevel = "A2"
    @State private var deck: [Word] = []
    @State private var index = 0
    @State private var plural = ""
    @State private var loadingPlural = false

    private var word: Word? { index < deck.count ? deck[index] : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let word {
                Text("\(index + 1) z \(deck.count) · \(word.level)")
                    .font(.footnote)
                    .foregroundStyle(Theme.text2)
                Text(NounFace.article(word.de))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.accent)
                Text(NounFace.head(word.de))
                    .font(.system(size: 34, weight: .bold))
                Text(word.pl).font(.title3).foregroundStyle(Theme.text2)
                Text(plural.isEmpty ? "Liczba mnoga: —" : "Liczba mnoga: \(plural)")
                    .font(.subheadline)
                Text(word.ex).font(.body)
                Text(word.exPl).foregroundStyle(Theme.text2)
                Button("Odtwórz") { Talk.de(word.ex.isEmpty ? word.de : word.ex) }
                    .buttonStyle(.plain)
                    .ghostButton()
                if plural.isEmpty {
                    Button(loadingPlural ? "Szukam…" : "Dopisz liczbę mnogą") {
                        Task { await loadPlural(word) }
                    }
                    .buttonStyle(.plain)
                    .disabled(loadingPlural)
                    .foregroundStyle(Theme.accent)
                }
                HStack {
                    Button("Jeszcze raz") { mark(word, .hard) }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Theme.bad.opacity(0.85), in: RoundedRectangle(cornerRadius: 14))
                    Button("Znam") { mark(word, .easy) }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Theme.ok.opacity(0.85), in: RoundedRectangle(cornerRadius: 14))
                }
                .foregroundStyle(.white)
            } else {
                Text(deck.isEmpty ? "Brak nowych słów na tym poziomie." : "15 słów na dziś zrobione.")
                    .font(.title2.bold())
                Text("Jutro przyjdzie następna piętnastka. Te wrócą w powtórkach.")
                    .foregroundStyle(Theme.text2)
            }
            Spacer()
        }
        .padding(20)
        .navigationTitle("15 słów")
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear {
            if deck.isEmpty {
                let level = band == "start" ? "A1" : (band.isEmpty ? goalLevel : band)
                deck = store.freshWords(level: level, limit: 15)
                rememberPlural()
            }
        }
    }

    private func mark(_ word: Word, _ grade: Grade) {
        _ = store.addWords([word])
        store.grade(word, grade)
        index += 1
        rememberPlural()
    }

    private func rememberPlural() {
        guard let word else { plural = ""; return }
        plural = UserDefaults.standard.string(forKey: "plural.\(word.de)") ?? NounFace.plural[NounFace.head(word.de).lowercased()] ?? ""
    }

    private func loadPlural(_ word: Word) async {
        loadingPlural = true
        defer { loadingPlural = false }
        let prompt = "Podaj tylko liczbę mnogą niemieckiego rzeczownika \"\(word.de)\" z rodzajnikiem, na przykład die Tische. Jedna linia, nic więcej."
        if let text = try? await Gemini.send(messages: [GeminiMessage(role: "user", text: prompt)], system: "Odpowiadasz jedną linią po niemiecku.") {
            let line = text.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: .newlines).first ?? text
            plural = line
            UserDefaults.standard.set(line, forKey: "plural.\(word.de)")
        }
    }
}

enum NounFace {
    static let plural: [String: String] = [
        "tisch": "die Tische", "tür": "die Türen", "auto": "die Autos", "mann": "die Männer",
        "frau": "die Frauen", "kind": "die Kinder", "tag": "die Tage", "nacht": "die Nächte",
        "stunde": "die Stunden", "schicht": "die Schichten", "kollege": "die Kollegen",
        "karte": "die Karten", "schlüssel": "die Schlüssel", "haus": "die Häuser"
    ]

    static func article(_ de: String) -> String {
        let first = de.split(separator: " ").first.map { $0.lowercased() } ?? ""
        return ["der", "die", "das"].contains(first) ? first : "rodzajnik w słowie"
    }

    static func head(_ de: String) -> String {
        let parts = de.split(separator: " ").map(String.init)
        guard let first = parts.first?.lowercased(), ["der", "die", "das"].contains(first), parts.count > 1 else { return de }
        return parts.dropFirst().joined(separator: " ")
    }
}

struct SpeakBackView: View {
    @StateObject private var mic = Mic()
    @State private var index = 0
    @State private var parts: [(word: String, ok: Bool)] = []
    @State private var showAnswer = false

    private struct Item {
        let hear: String
        let task: String
        let answer: String
    }

    private let items: [Item] = [
        Item(hear: "Wie geht es dir?", task: "Odpowiedz, że dobrze, i oddaj pytanie.", answer: "Gut, danke. Und dir?"),
        Item(hear: "Wann fängst du an?", task: "Powiedz, że zaczynasz o szóstej.", answer: "Ich fange um sechs an."),
        Item(hear: "Warum kommst du zu spät?", task: "Autobus nie przyjechał.", answer: "Der Bus ist nicht gekommen."),
        Item(hear: "Was fehlt Ihnen?", task: "Boli cię gardło.", answer: "Mir tut der Hals weh."),
        Item(hear: "Wo soll ich das hinstellen?", task: "Postaw to przy bramie.", answer: "Stell das bitte ans Tor."),
        Item(hear: "Kannst du morgen kommen?", task: "Tak, mogę przyjść jutro.", answer: "Ja, ich kann morgen kommen.")
    ]

    private var item: Item { items[index % items.count] }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("\(index + 1) z \(items.count)").font(.footnote).foregroundStyle(Theme.text2)
            Text("Posłuchaj pytania. Potem powiedz odpowiedź. Nie czytam jej, dopóki sam nie stukniesz.")
                .font(.subheadline)
                .foregroundStyle(Theme.text2)
            Text(item.hear).font(.title2.bold())
            Text(item.task).foregroundStyle(Theme.text2)
            Button("Odtwórz pytanie") { Talk.de(item.hear, rate: 0.44) }
                .buttonStyle(.plain)
                .ghostButton()
            Button(mic.listening ? "Stop" : "Powiedz odpowiedź") {
                mic.arm("de-DE")
                mic.toggle()
            }
            .buttonStyle(.plain)
            .primaryButton()
            if !parts.isEmpty {
                Text(parts.map { $0.ok ? $0.word : "[\($0.word)]" }.joined(separator: " "))
                let bad = parts.filter { !$0.ok }.map(\.word)
                Text(bad.isEmpty ? "Zgadza się." : "Do poprawy: \(bad.joined(separator: ", "))")
                    .foregroundStyle(bad.isEmpty ? Theme.ok : Theme.bad)
                Text("Usłyszałem: \(mic.text)").font(.footnote).foregroundStyle(Theme.text2)
            }
            if showAnswer {
                Text(item.answer).font(.headline)
                Button("Odtwórz poprawną") { Talk.de(item.answer, rate: 0.42) }
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.accent)
            }
            HStack {
                Button(showAnswer ? "Ukryj odpowiedź" : "Pokaż odpowiedź") { showAnswer.toggle() }
                Spacer()
                Button("Następne") {
                    mic.stop()
                    Talk.stop()
                    parts = []
                    showAnswer = false
                    index += 1
                }
            }
            .foregroundStyle(Theme.text)
            Spacer()
        }
        .padding(20)
        .navigationTitle("Odpowiedz")
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear { mic.arm("de-DE") }
        .onChange(of: mic.listening) { was, now in
            guard was, !now else { return }
            let heard = mic.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !heard.isEmpty else { return }
            parts = Heard.parts(target: item.answer, heard: heard)
        }
        .onDisappear { mic.stop(); Talk.stop() }
    }
}

struct GapListenView: View {
    @EnvironmentObject var store: LearningStore
    @State private var index = 0
    @State private var picked: Int?
    @State private var hits = 0

    private struct Item {
        let spoken: String
        let shown: String
        let options: [String]
        let answer: Int
    }

    private let items: [Item] = [
        Item(spoken: "Ich fange morgen um sechs an.", shown: "Ich fange morgen um ___ an.", options: ["sechs", "sechzehn", "sechzig"], answer: 0),
        Item(spoken: "Der Bus ist nicht gekommen.", shown: "Der Bus ist nicht ___.", options: ["gekommen", "gekommt", "kommen"], answer: 0),
        Item(spoken: "Ich muss zum Arzt.", shown: "Ich muss ___ Arzt.", options: ["zum", "zur", "nach"], answer: 0),
        Item(spoken: "Stell das bitte ans Tor.", shown: "Stell das bitte ___ Tor.", options: ["ans", "am", "ins"], answer: 0),
        Item(spoken: "Mir tut der Hals weh.", shown: "Mir tut der Hals ___.", options: ["weh", "wehst", "wehen"], answer: 0),
        Item(spoken: "Können Sie das wiederholen?", shown: "Können Sie das ___?", options: ["wiederholen", "wiederholt", "holen wieder"], answer: 0),
        Item(spoken: "Die Lieferung kommt erst um zehn.", shown: "Die Lieferung kommt erst um ___.", options: ["zehn", "zwei", "zwölf"], answer: 0),
        Item(spoken: "Ich bin krank und komme heute nicht.", shown: "Ich bin krank und komme heute ___.", options: ["nicht", "kein", "nie nicht"], answer: 0)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if index >= items.count {
                Text("Luki zrobione. \(hits) z \(items.count).")
                    .font(.title2.bold())
                Button("Jeszcze raz") { index = 0; hits = 0; picked = nil }
                    .buttonStyle(.plain)
                    .primaryButton()
            } else {
                let item = items[index]
                Text("\(index + 1) z \(items.count). Najpierw samo ucho, tekst jest z luką.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.text2)
                Button("Odtwórz") { Talk.de(item.spoken, rate: 0.42) }
                    .buttonStyle(.plain)
                    .primaryButton()
                Text(item.shown).font(.title3.bold())
                ForEach(item.options.indices, id: \.self) { i in
                    Button {
                        guard picked == nil else { return }
                        picked = i
                        if i == item.answer {
                            hits += 1
                            Haptic.good()
                        } else { Haptic.bad() }
                        UserDefaults.standard.set(LearningStore.dayKey(), forKey: "didListenDay")
                        store.noteListen(ok: i == item.answer)
                    } label: {
                        Text(item.options[i])
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 56)
                            .background(fill(i, item.answer), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                if picked != nil {
                    Text(item.spoken).foregroundStyle(Theme.text2)
                    Button("Dalej") { index += 1; picked = nil }
                        .buttonStyle(.plain)
                        .ghostButton()
                }
            }
            Spacer()
        }
        .padding(20)
        .navigationTitle("Luki ze słuchu")
        .containerBackground(for: .navigation) { NightGlow() }
        .onDisappear { Talk.stop() }
    }

    private func fill(_ i: Int, _ answer: Int) -> Color {
        guard let picked else { return Color.white.opacity(0.08) }
        if i == answer { return Theme.ok.opacity(0.85) }
        if i == picked { return Theme.bad.opacity(0.85) }
        return Color.white.opacity(0.05)
    }
}

struct HardWords: View {
    @EnvironmentObject var store: LearningStore

    var body: some View {
        if store.weakWords.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Nie masz jeszcze słówek, które często mylisz.")
                    .font(.title3.bold())
                Text("Jak coś źle zaznaczysz w sesji, wróci tutaj, dopóki nie siądzie.")
                    .foregroundStyle(Theme.text2)
                Spacer()
            }
            .padding(20)
            .navigationTitle("Trudne")
            .containerBackground(for: .navigation) { NightGlow() }
        } else {
            QuizView(preset: Array(store.weakWords.prefix(12)))
        }
    }
}
