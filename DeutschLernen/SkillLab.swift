import SwiftUI

enum FaultScan {
    static func kind(said: String, expected: String) -> String? {
        let spoken = Normalizer.clean(said)
        let target = Normalizer.clean(expected)
        guard !spoken.isEmpty, spoken != target else { return nil }
        if target.contains("weil") || target.contains("dass") || target.contains("wenn") {
            return "zdanie"
        }
        if target.contains("habe") || (target.contains("bin") && target.split(separator: " ").count > 3) {
            let last = target.split(separator: " ").last.map(String.init) ?? ""
            if last.count > 4, !spoken.contains(last) { return "perfekt" }
        }
        if target.contains("muss") || target.contains("kann") || target.contains("soll") || target.contains("mochte") {
            return "modalne"
        }
        for word in ["den", "dem", "einen", "einem"] where target.contains(word) && !spoken.contains(word) {
            return "przypadek"
        }
        for word in ["der", "die", "das"] where target.contains(word) && !spoken.contains(word) {
            return "rodzajnik"
        }
        let left = Set(target.split(separator: " ").map(String.init))
        let right = Set(spoken.split(separator: " ").map(String.init))
        if left == right { return "szyk" }
        return "slowo"
    }

    static func close(_ said: String, _ expected: String) -> Bool {
        if Normalizer.same(said, expected) { return true }
        let keys = Normalizer.clean(expected).split(separator: " ").map(String.init).filter { $0.count > 2 }
        guard !keys.isEmpty else { return false }
        let spoken = Normalizer.clean(said)
        let hit = keys.filter { spoken.contains($0) }.count
        return Double(hit) / Double(keys.count) >= 0.7
    }

    static func explain(_ kind: String) -> String {
        switch kind {
        case "zdanie": return "Po weil, dass i wenn czasownik idzie na koniec."
        case "perfekt": return "habe albo bin stoi drugi, imiesłów zamyka zdanie."
        case "modalne": return "muss, kann i soll są drugie. Drugi czasownik zostaje na końcu."
        case "przypadek": return "der przy widzę i biorę staje się den. Osobie dajesz dem albo der."
        case "rodzajnik": return "Rzeczownik bierz razem z der, die albo das."
        case "szyk": return "Te same słowa, inna kolejność. Czasownik w zwykłym zdaniu jest drugi."
        default: return "Brakuje słowa ze zdania. Powiedz je w całości, nie sam rzeczownik."
        }
    }
}

struct FaultRepair: View {
    @EnvironmentObject var store: LearningStore
    @State private var index = 0
    @State private var typed = ""
    @State private var note = ""
    @State private var done = 0

    private var kind: String { store.topFault()?.name ?? "" }
    private var drills: [CourseLesson] {
        let pool = CourseBank.all.filter { lesson in
            switch kind {
            case "zdanie": return lesson.chapter == "A2" && (lesson.id == "weil" || lesson.id == "dass" || lesson.id == "wenn")
            case "perfekt": return lesson.id == "perfekt" || lesson.id == "wczoraj"
            case "modalne": return lesson.id == "musze" || lesson.id == "modal-zostac" || lesson.id == "zadanie"
            case "przypadek": return lesson.id == "przypadek" || lesson.id == "akk-klucz" || lesson.id == "dativ-plan"
            case "rodzajnik": return lesson.id == "rodzaj" || lesson.id == "narzedzia"
            default: return true
            }
        }
        return Array(pool.prefix(5))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let top = store.topFault(), top.hits >= 3, !drills.isEmpty {
                    Text("Ten sam kłopot wrócił \(top.hits) razy.")
                        .font(.title3.bold())
                    Text(FaultScan.explain(top.name))
                    ThickBar(value: Double(done) / Double(drills.count))
                    if index < drills.count {
                        let lesson = drills[index]
                        Text(lesson.check.pl).font(.title3.bold())
                        TextField("Po niemiecku", text: $typed, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                        if !note.isEmpty { Text(note).foregroundStyle(Theme.text2) }
                        Button("Sprawdź") {
                            if Normalizer.same(typed, lesson.check.de) || FaultScan.kind(said: typed, expected: lesson.check.de) == nil && Normalizer.clean(typed).split(separator: " ").count > 2 && Normalizer.clean(lesson.check.de).split(separator: " ").filter({ Normalizer.clean(typed).contains($0) }).count >= 2 {
                                note = ""
                                typed = ""
                                done += 1
                                index += 1
                                Haptic.good()
                            } else {
                                note = "Jeszcze nie. Wzorzec: \(lesson.check.de)"
                                Haptic.bad()
                            }
                        }
                        .primaryButton()
                        .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                    } else {
                        Text("Ta seria jest zrobiona. Te zdania wrócą w zwykłych powtórkach.")
                    }
                } else {
                    Text("Jeszcze nie ma jednego błędu, który wraca kilka razy.")
                        .font(.title3.bold())
                    Text("Gdy trzy razy pomylisz tę samą zasadę, tutaj będą 3 do 5 zdań tylko z niej.")
                        .foregroundStyle(Theme.text2)
                }
            }
            .padding(20)
        }
        .navigationTitle("Napraw")
        .containerBackground(for: .navigation) { NightGlow() }
    }
}

struct WeekCheck: View {
    @EnvironmentObject var store: LearningStore
    @StateObject private var mic = Mic()
    @State private var step = 0
    @State private var typed = ""
    @State private var heard = false
    @State private var picked: Int?
    @State private var marks: [String: Bool] = [:]

    private var lesson: CourseLesson {
        let open = CourseGate.current()
        return CourseBank.all.first { $0.id == open.id } ?? CourseBank.all[0]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Test tygodnia. Zgadywanie kafelka nic tu nie zalicza.")
                    .foregroundStyle(Theme.text2)
                ThickBar(value: Double(step) / 4)
                switch step {
                case 0: grammar
                case 1: writing
                case 2: listening
                case 3: speaking
                default: result
                }
            }
            .padding(20)
        }
        .navigationTitle("Tydzień")
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear { mic.arm("de-DE") }
        .onDisappear { mic.stop() }
    }

    private var grammar: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Gramatyka").font(.headline)
            Text(lesson.explain)
            Text(lesson.question).font(.title3.bold())
            ForEach(lesson.options.indices, id: \.self) { i in
                Button(lesson.options[i]) {
                    guard picked == nil else { return }
                    picked = i
                    let ok = i == lesson.answer
                    marks["grammar"] = ok
                    store.noteSkill("grammar", ok: ok)
                }
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(picked == i ? Color(hex: "10231A") : Theme.text)
                .background(picked == i ? (i == lesson.answer ? Theme.ok : Theme.bad) : Theme.card2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            if picked != nil {
                Button("Dalej") { step = 1 }.primaryButton()
            }
        }
    }

    private var writing: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pisanie").font(.headline)
            Text(lesson.solo.pl).font(.title3.bold())
            TextField("Po niemiecku", text: $typed, axis: .vertical)
                .textFieldStyle(.roundedBorder)
            Button("Sprawdź") {
                let ok = Normalizer.same(typed, lesson.solo.de)
                marks["write"] = ok
                store.noteSkill("sentence", ok: ok)
                if !ok, let kind = FaultScan.kind(said: typed, expected: lesson.solo.de) { store.noteFault(kind) }
                step = 2
            }
            .primaryButton()
            .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private var listening: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Słuchanie. Najpierw bez napisów.").font(.headline)
            Text("To jeden głos telefonu, nie rozmowa dwóch osób.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            Button("Odtwórz") {
                heard = true
                Talk.de(lesson.listenDe, rate: 0.42)
            }
            .buttonStyle(MatteGlassButton())
            Button("Wolniej") { Talk.de(lesson.listenDe, rate: 0.34) }
                .buttonStyle(MatteGlassButton())
            if heard {
                Text(lesson.question).font(.title3.bold())
                ForEach(lesson.options.indices, id: \.self) { i in
                    Button(lesson.options[i]) {
                        let ok = i == lesson.answer
                        marks["listen"] = ok
                        store.noteSkill("listen", ok: ok)
                        step = 3
                    }
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Theme.card2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    private var speaking: some View {
        let said = mic.text.trimmingCharacters(in: .whitespacesAndNewlines)
        return VStack(alignment: .leading, spacing: 10) {
            Text("Mówienie. Tylko mikrofon.").font(.headline)
            Text(lesson.check.pl).font(.title3.bold())
            Button(mic.listening ? "Stop" : "Mówię") { mic.toggle() }
                .buttonStyle(MatteGlassButton())
            if !said.isEmpty { Text(said).foregroundStyle(Theme.text2) }
            Text("Rozpoznane słowa, nie ocena akcentu.").font(.footnote).foregroundStyle(Theme.text2)
            Button("Sprawdź") {
                let ok = FaultScan.close(said, lesson.check.de)
                marks["speak"] = ok
                store.noteSkill("speak", ok: ok)
                save()
                step = 4
            }
            .primaryButton()
            .disabled(said.isEmpty)
        }
    }

    private var result: some View {
        let weak = ["grammar": "gramatyki", "write": "pisania", "listen": "słuchania", "speak": "mówienia"].filter { marks[$0.key] != true }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Wynik tego tygodnia").font(.title3.bold())
            Text("Gramatyka: \(label("grammar")). Pisanie: \(label("write")). Słuch: \(label("listen")). Mowa: \(label("speak")).")
            if weak.isEmpty {
                Text("Cztery części zaliczone na materiale lekcji „\(lesson.title)”.")
            } else {
                Text("Wróć do lekcji „\(lesson.title)”. Słabiej wyszło: \(weak.map(\.value).joined(separator: ", ")).")
            }
        }
    }

    private func label(_ key: String) -> String { marks[key] == true ? "tak" : "nie" }

    private func save() {
        let week = Calendar.current.component(.weekOfYear, from: Date())
        let line = marks.map { "\($0.key)=\($0.value ? 1 : 0)" }.joined(separator: ",")
        UserDefaults.standard.set(line, forKey: "weekCheck-\(week)")
    }
}

struct DialogDrill: View {
    @EnvironmentObject var store: LearningStore
    @State private var index = 0
    @State private var heard = false
    @State private var revealed = false
    @State private var picked: Int?
    @State private var slow = false

    private struct Clip {
        var title: String
        var level: String
        var lines: [(String, String)]
        var question: String
        var options: [String]
        var answer: Int
        var pl: String
    }

    private let clips: [Clip] = [
        Clip(title: "Spóźnienie", level: "A1",
             lines: [("Szef", "Kommst du heute?"), ("Ty", "Der Bus hat Verspätung. Ich bin in zwanzig Minuten da.")],
             question: "Za ile będziesz?", options: ["Za dwadzieścia minut", "Jutro", "Wcale"], answer: 0,
             pl: "Autobus ma opóźnienie. Będziesz za dwadzieścia minut."),
        Clip(title: "Sklep", level: "A1",
             lines: [("Kasjer", "Was möchten Sie?"), ("Ty", "Ich möchte ein Brot, bitte. Was kostet das?")],
             question: "Co chcesz kupić?", options: ["Chleb", "Kask", "Bilet"], answer: 0,
             pl: "Chcesz chleb i pytasz o cenę."),
        Clip(title: "Lekarz", level: "A2",
             lines: [("Lekarz", "Was fehlt Ihnen?"), ("Ty", "Mir tut der Rücken weh, seit gestern.")],
             question: "Co ci dolega?", options: ["Plecy od wczoraj", "Kaucja", "Peron"], answer: 0,
             pl: "Plecy bolą od wczoraj."),
        Clip(title: "Szef", level: "A2",
             lines: [("Szef", "Was soll ich zuerst machen?"), ("Ty", "Ich fange an der Rampe an.")],
             question: "Gdzie zaczynasz?", options: ["Przy rampie", "W urzędzie", "W pociągu"], answer: 0,
             pl: "Zaczynasz przy rampie. Pytanie szefa jest tu powiedziane jednym głosem, tak jak reszta."),
        Clip(title: "Mieszkanie", level: "A2",
             lines: [("Wynajmujący", "Was gibt es denn?"), ("Ty", "Die Heizung geht nicht. Können Sie heute kommen?")],
             question: "O co prosisz?", options: ["Żeby przyszedł dziś", "O nowy dowód", "O nocną zmianę"], answer: 0,
             pl: "Ogrzewanie nie działa i prosisz o wizytę dziś."),
        Clip(title: "Telefon", level: "A2",
             lines: [("Firma", "Firma Meier, guten Tag."), ("Ty", "Hier ist Kacper. Ich komme zwanzig Minuten später.")],
             question: "Kim się przedstawiasz?", options: ["Kacper, będziesz później", "Kasjerem", "Lekarzem"], answer: 0,
             pl: "Dzwonisz jako Kacper i mówisz, że będziesz dwadzieścia minut później.")
    ]

    private var clip: Clip { clips[min(index, clips.count - 1)] }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(clip.level) · \(clip.title)").font(.headline)
            Text("Odtwarzam to jednym głosem. To nie są dwie osoby.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            ThickBar(value: Double(index) / Double(clips.count))
            Button(heard ? "Odtwórz jeszcze raz" : "Odtwórz rozmowę") { play(false) }
                .buttonStyle(MatteGlassButton())
            Button("Wolniej") { play(true) }
                .buttonStyle(MatteGlassButton())
            if heard {
                Text(clip.question).font(.title3.bold())
                ForEach(clip.options.indices, id: \.self) { i in
                    Button(clip.options[i]) {
                        guard picked == nil else { return }
                        picked = i
                        let ok = i == clip.answer
                        store.noteSkill("listen", ok: ok)
                        revealed = true
                        if ok { Haptic.good() } else { Haptic.bad() }
                    }
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .padding(.horizontal, 14)
                    .foregroundStyle(picked == i ? Color(hex: "10231A") : Theme.text)
                    .background(fill(i), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            if revealed {
                ForEach(Array(clip.lines.enumerated()), id: \.offset) { _, line in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.0).font(.caption.weight(.bold)).foregroundStyle(Theme.text2)
                        Text(line.1).font(.headline)
                        Button("Ten fragment") { Talk.de(line.1, rate: slow ? 0.34 : 0.46) }
                            .buttonStyle(MatteGlassButton())
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.card2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                Text(clip.pl).foregroundStyle(Theme.text2)
                Button(index + 1 >= clips.count ? "Koniec" : "Następna rozmowa") {
                    index = min(index + 1, clips.count - 1)
                    if index + 1 >= clips.count && picked != nil { return }
                    heard = false
                    revealed = false
                    picked = nil
                }
                .primaryButton()
            }
        }
    }

    private func play(_ slower: Bool) {
        slow = slower
        heard = true
        let text = clip.lines.map(\.1).joined(separator: ". ")
        Talk.de(text, rate: slower ? 0.34 : 0.46)
    }

    private func fill(_ i: Int) -> Color {
        guard let picked else { return Theme.card2 }
        if i == clip.answer { return Theme.ok }
        if i == picked { return Theme.bad }
        return Theme.card2
    }
}
