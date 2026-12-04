import SwiftUI

struct Beat {
    var pl: String
    var de: String
}

struct CourseLesson: Identifiable {
    var id: String
    var title: String
    var explain: String
    var again: String
    var words: [Beat]
    var examples: [Beat]
    var help: Beat
    var solo: Beat
    var listenDe: String
    var listenPl: String
    var question: String
    var options: [String]
    var answer: Int
    var check: Beat
    var canSay: String
    var chapter: String = "A1"
    var symbol: String = "circle.fill"
}

enum CourseBank {
    static let all: [CourseLesson] = base + CoursePack.more
    static let base: [CourseLesson] = [
        CourseLesson(
            id: "jestem", title: "Jestem i nazywam się",
            explain: "„Jestem” to ich bin, nie ich habe. Imię: ich heiße. Skąd jesteś: ich komme aus. Czasownik stoi na drugim miejscu.",
            again: "Nie mów ich habe Kacper. Imię to ich heiße. Skąd to ich komme aus Polen.",
            words: [Beat(pl: "jestem", de: "ich bin"), Beat(pl: "nazywam się", de: "ich heiße"), Beat(pl: "pochodzę z", de: "ich komme aus"), Beat(pl: "Polska", de: "Polen"), Beat(pl: "tu pracuję", de: "ich arbeite hier")],
            examples: [Beat(pl: "Jestem Kacper i pochodzę z Polski.", de: "Ich bin Kacper und ich komme aus Polen."), Beat(pl: "Nazywam się Kacper. Pracuję tutaj.", de: "Ich heiße Kacper. Ich arbeite hier.")],
            help: Beat(pl: "Nazywam się Kacper.", de: "Ich heiße Kacper."),
            solo: Beat(pl: "Pochodzę z Polski.", de: "Ich komme aus Polen."),
            listenDe: "Wer bist du? Ich heiße Kacper und ich komme aus Polen.",
            listenPl: "Szef pyta, kim jesteś. Podajesz imię i że jesteś z Polski.",
            question: "Skąd jesteś?", options: ["Z Polski", "Z Berlina", "Z urzędu"], answer: 0,
            check: Beat(pl: "Nazywam się Kacper i pochodzę z Polski.", de: "Ich heiße Kacper und ich komme aus Polen."),
            canSay: "Potrafisz się przedstawić: imię i skąd jesteś."
        ),
        CourseLesson(
            id: "czas", title: "Godzina i przerwa",
            explain: "Godzinę mówisz z um: um neun to o dziewiątej. die Pause to przerwa. Zwanzig Minuten to dwadzieścia minut.",
            again: "Najpierw Ich komme albo Die Pause ist, potem um neun. Nie zaczynaj od godziny.",
            words: [Beat(pl: "o dziewiątej", de: "um neun"), Beat(pl: "przerwa", de: "die Pause"), Beat(pl: "dwadzieścia minut", de: "zwanzig Minuten"), Beat(pl: "dziś", de: "heute"), Beat(pl: "zaczynam", de: "ich fange an")],
            examples: [Beat(pl: "Przerwa jest o dziewiątej.", de: "Die Pause ist um neun."), Beat(pl: "Przyjdę za dwadzieścia minut.", de: "Ich bin in zwanzig Minuten da.")],
            help: Beat(pl: "Przerwa jest o dziewiątej.", de: "Die Pause ist um neun."),
            solo: Beat(pl: "Będę za dwadzieścia minut.", de: "Ich bin in zwanzig Minuten da."),
            listenDe: "Wann ist die Pause? Die Pause ist um neun, zwanzig Minuten.",
            listenPl: "Pytają o przerwę. O dziewiątej, dwadzieścia minut.",
            question: "Kiedy jest przerwa?", options: ["O dziewiątej", "O szóstej", "W południe"], answer: 0,
            check: Beat(pl: "Przerwa jest o dziewiątej.", de: "Die Pause ist um neun."),
            canSay: "Potrafisz podać godzinę przerwy."
        ),
        CourseLesson(
            id: "spoznienie", title: "Spóźnienie na zmianę",
            explain: "Poranna zmiana to die Frühschicht. Autobus się spóźnił: Der Bus hat Verspätung. Potem mówisz, za ile będziesz.",
            again: "hat Verspätung znaczy „ma opóźnienie”. Nie ich bin Verspätung. Najpierw przyczyna, potem czas.",
            words: [Beat(pl: "poranna zmiana", de: "die Frühschicht"), Beat(pl: "autobus", de: "der Bus"), Beat(pl: "ma opóźnienie", de: "hat Verspätung"), Beat(pl: "przepraszam", de: "Entschuldigung"), Beat(pl: "będę", de: "ich bin da")],
            examples: [Beat(pl: "Autobus się spóźnił. Będę za dwadzieścia minut.", de: "Der Bus hat Verspätung. Ich bin in zwanzig Minuten da.")],
            help: Beat(pl: "Autobus się spóźnił.", de: "Der Bus hat Verspätung."),
            solo: Beat(pl: "Przepraszam, będę za dwadzieścia minut.", de: "Entschuldigung, ich bin in zwanzig Minuten da."),
            listenDe: "Kommst du heute zur Frühschicht? Der Bus hat Verspätung. Ich bin in zwanzig Minuten da. Fang dann an der Rampe an.",
            listenPl: "Pytają o poranną. Autobus ma opóźnienie. Za dwadzieścia minut zaczynasz przy rampie.",
            question: "Co zrobisz po przyjeździe?", options: ["Zacznę przy rampie", "Idę do lekarza", "Kończę zmianę"], answer: 0,
            check: Beat(pl: "Autobus ma opóźnienie. Będę za dwadzieścia minut.", de: "Der Bus hat Verspätung. Ich bin in zwanzig Minuten da."),
            canSay: "Potrafisz usprawiedliwić spóźnienie i podać czas."
        ),
        CourseLesson(
            id: "rodzaj", title: "der, die, das",
            explain: "Rzeczownik bierz razem z rodzajnikiem. der Bus, die Pause, das Formular. Samo słowo bez rodzajnika jest niedokończone.",
            again: "Nie tłumacz rodzaju z polskiego. der Bus, die Pause, das Formular. Rodzajnik jest częścią słowa.",
            words: [Beat(pl: "autobus", de: "der Bus"), Beat(pl: "przerwa", de: "die Pause"), Beat(pl: "formularz", de: "das Formular"), Beat(pl: "szef", de: "der Chef"), Beat(pl: "zmiana", de: "die Schicht")],
            examples: [Beat(pl: "Wypełniam formularz.", de: "Ich fülle das Formular aus."), Beat(pl: "Autobus ma opóźnienie.", de: "Der Bus hat Verspätung.")],
            help: Beat(pl: "Przerwa jest o dziewiątej.", de: "Die Pause ist um neun."),
            solo: Beat(pl: "Wypełniam formularz.", de: "Ich fülle das Formular aus."),
            listenDe: "Haben Sie das Formular? Ja. Ich fülle das Formular aus.",
            listenPl: "W urzędzie pytają o formularz. Mówisz, że go wypełniasz.",
            question: "Jaki rodzajnik ma Formular?", options: ["das", "die", "der"], answer: 0,
            check: Beat(pl: "Szef jest tutaj.", de: "Der Chef ist hier."),
            canSay: "Wkładasz der, die albo das, zamiast mówić samo słowo."
        ),
        CourseLesson(
            id: "przypadek", title: "eine, den, dem",
            explain: "Widzę szefa: den Chef. Pomagam koledze: dem Kollegen, bo helfen chce celownika. Zwolnienie: eine Krankschreibung.",
            again: "sehen bierze den. helfen bierze dem. die zostaje eine, nie einen. einen jest przy der: einen Bus.",
            words: [Beat(pl: "zwolnienie", de: "eine Krankschreibung"), Beat(pl: "widzę szefa", de: "ich sehe den Chef"), Beat(pl: "pomagam koledze", de: "ich helfe dem Kollegen"), Beat(pl: "potrzebuję", de: "ich brauche"), Beat(pl: "jeden autobus", de: "einen Bus")],
            examples: [Beat(pl: "Potrzebuję zwolnienia.", de: "Ich brauche eine Krankschreibung."), Beat(pl: "Widzę szefa.", de: "Ich sehe den Chef.")],
            help: Beat(pl: "Potrzebuję zwolnienia.", de: "Ich brauche eine Krankschreibung."),
            solo: Beat(pl: "Widzę szefa.", de: "Ich sehe den Chef."),
            listenDe: "Was brauchen Sie? Ich brauche eine Krankschreibung.",
            listenPl: "Lekarz pyta, czego potrzebujesz. Zwolnienia.",
            question: "Czego potrzebujesz?", options: ["Zwolnienia", "Kasku", "Klucza"], answer: 0,
            check: Beat(pl: "Pomagam koledze.", de: "Ich helfe dem Kollegen."),
            canSay: "Rozróżniasz eine, den i dem."
        ),
        CourseLesson(
            id: "musze", title: "Muszę i mogę",
            explain: "muss i kann stoją na drugim miejscu. Drugi czasownik idzie na koniec: Ich muss zum Arzt gehen. Nie ich muss gehen zum Arzt.",
            again: "Dwa czasowniki. Ten od musieć albo móc jest drugi, gehen i zahlen zostają na końcu.",
            words: [Beat(pl: "muszę", de: "ich muss"), Beat(pl: "mogę", de: "ich kann"), Beat(pl: "iść do lekarza", de: "zum Arzt gehen"), Beat(pl: "płacić kartą", de: "mit Karte zahlen"), Beat(pl: "zostać w domu", de: "zu Hause bleiben")],
            examples: [Beat(pl: "Muszę iść do lekarza.", de: "Ich muss zum Arzt gehen."), Beat(pl: "Czy mogę zapłacić kartą?", de: "Kann ich mit Karte zahlen?")],
            help: Beat(pl: "Muszę iść do lekarza.", de: "Ich muss zum Arzt gehen."),
            solo: Beat(pl: "Czy mogę zapłacić kartą?", de: "Kann ich mit Karte zahlen?"),
            listenDe: "Ich muss zum Arzt gehen. Heute? Ja. Ich kann morgen wieder arbeiten.",
            listenPl: "Musisz do lekarza. Jutro znowu możesz pracować.",
            question: "Kiedy znowu możesz pracować?", options: ["Jutro", "Za miesiąc", "Wcale"], answer: 0,
            check: Beat(pl: "Muszę iść do lekarza.", de: "Ich muss zum Arzt gehen."),
            canSay: "Układasz muss i kann, a drugi czasownik zostawiasz na końcu."
        ),
        CourseLesson(
            id: "pytania", title: "Pytania i odpowiedzi",
            explain: "Pytanie z czasownikiem zaczyna się od czasownika: Wohnst du hier? Odpowiedź wraca do zwykłego szyku: Ich wohne hier.",
            again: "Nie zaczynaj pytania od ich. Najpierw czasownik, potem du albo ich w odpowiedzi.",
            words: [Beat(pl: "mieszkasz", de: "wohnst du"), Beat(pl: "mieszkam", de: "ich wohne"), Beat(pl: "tutaj", de: "hier"), Beat(pl: "jak się nazywasz", de: "wie heißt du"), Beat(pl: "gdzie", de: "wo")],
            examples: [Beat(pl: "Gdzie mieszkasz?", de: "Wo wohnst du?"), Beat(pl: "Mieszkam tutaj.", de: "Ich wohne hier.")],
            help: Beat(pl: "Gdzie mieszkasz?", de: "Wo wohnst du?"),
            solo: Beat(pl: "Mieszkam tutaj.", de: "Ich wohne hier."),
            listenDe: "Wo wohnst du? Ich wohne hier, neben der Arbeit.",
            listenPl: "Pytają, gdzie mieszkasz. Tutaj, obok pracy.",
            question: "Co odpowiadasz?", options: ["Mieszkam tutaj", "Jestem autobus", "Przerwa jest o szóstej"], answer: 0,
            check: Beat(pl: "Jak się nazywasz?", de: "Wie heißt du?"),
            canSay: "Zadajesz krótkie pytanie i odpowiadasz całym zdaniem."
        ),
        CourseLesson(
            id: "perfekt", title: "Co już zrobiłem",
            explain: "Perfekt: haben albo sein na drugim miejscu, imiesłów na końcu. Ich habe gearbeitet. Ich bin gekommen.",
            again: "Nie ich gearbeitet habe. habe jest drugi, gearbeitet na końcu. Ruch z sein: ich bin gekommen.",
            words: [Beat(pl: "pracowałem", de: "ich habe gearbeitet"), Beat(pl: "przyszedłem", de: "ich bin gekommen"), Beat(pl: "już", de: "schon"), Beat(pl: "wczoraj", de: "gestern"), Beat(pl: "skończyłem", de: "ich bin fertig")],
            examples: [Beat(pl: "Wczoraj pracowałem.", de: "Gestern habe ich gearbeitet."), Beat(pl: "Już przyszedłem.", de: "Ich bin schon gekommen.")],
            help: Beat(pl: "Wczoraj pracowałem.", de: "Gestern habe ich gearbeitet."),
            solo: Beat(pl: "Już przyszedłem.", de: "Ich bin schon gekommen."),
            listenDe: "Hast du gestern gearbeitet? Ja, ich habe gestern gearbeitet.",
            listenPl: "Pytają, czy wczoraj pracowałeś. Tak, pracowałeś.",
            question: "Kiedy pracowałeś?", options: ["Wczoraj", "Jutro", "Nigdy"], answer: 0,
            check: Beat(pl: "Wczoraj pracowałem.", de: "Gestern habe ich gearbeitet."),
            canSay: "Mówisz, co już zrobiłeś: habe i imiesłów na końcu.",
            chapter: "A2",
            symbol: "checkmark.circle"
        ),
        CourseLesson(
            id: "przyimki", title: "Gdzie to jest",
            explain: "auf der Baustelle, in der Pause, zum Chef. Przyimek stoi przy rzeczowniku, nie na końcu zdania.",
            again: "Nie Baustelle auf. Najpierw auf, potem der Baustelle. Do szefa: zum Chef.",
            words: [Beat(pl: "na budowie", de: "auf der Baustelle"), Beat(pl: "na przerwie", de: "in der Pause"), Beat(pl: "do szefa", de: "zum Chef"), Beat(pl: "w aucie", de: "im Auto"), Beat(pl: "obok rampy", de: "neben der Rampe")],
            examples: [Beat(pl: "Jestem na budowie.", de: "Ich bin auf der Baustelle."), Beat(pl: "Idę do szefa.", de: "Ich gehe zum Chef.")],
            help: Beat(pl: "Jestem na budowie.", de: "Ich bin auf der Baustelle."),
            solo: Beat(pl: "Idę do szefa.", de: "Ich gehe zum Chef."),
            listenDe: "Wo bist du? Ich bin auf der Baustelle, neben der Rampe.",
            listenPl: "Pytają, gdzie jesteś. Na budowie, obok rampy.",
            question: "Gdzie jesteś?", options: ["Na budowie", "U lekarza", "W pociągu"], answer: 0,
            check: Beat(pl: "Jestem na budowie.", de: "Ich bin auf der Baustelle."),
            canSay: "Mówisz, gdzie jesteś: na budowie, na przerwie, u szefa.",
            chapter: "A2",
            symbol: "mappin"
        ),
        CourseLesson(
            id: "weil", title: "Dlaczego",
            explain: "weil wysyła czasownik na koniec: Ich komme später, weil der Bus Verspätung hat.",
            again: "Po weil nie der Bus hat. Czasownik hat idzie na koniec.",
            words: [Beat(pl: "później", de: "später"), Beat(pl: "bo", de: "weil"), Beat(pl: "autobus ma opóźnienie", de: "der Bus Verspätung hat"), Beat(pl: "jestem chory", de: "ich krank bin"), Beat(pl: "przyjdę", de: "ich komme")],
            examples: [Beat(pl: "Przyjdę później, bo autobus ma opóźnienie.", de: "Ich komme später, weil der Bus Verspätung hat.")],
            help: Beat(pl: "Przyjdę później, bo autobus ma opóźnienie.", de: "Ich komme später, weil der Bus Verspätung hat."),
            solo: Beat(pl: "Zostaję w domu, bo jestem chory.", de: "Ich bleibe zu Hause, weil ich krank bin."),
            listenDe: "Warum kommst du später? Weil der Bus Verspätung hat.",
            listenPl: "Pytają, czemu później. Bo autobus ma opóźnienie.",
            question: "Dlaczego później?", options: ["Autobus ma opóźnienie", "Przerwa jest krótka", "Szef jest tutaj"], answer: 0,
            check: Beat(pl: "Zostaję w domu, bo jestem chory.", de: "Ich bleibe zu Hause, weil ich krank bin."),
            canSay: "Podajesz powód i czasownik po weil stoi na końcu.",
            chapter: "A2",
            symbol: "text.bubble"
        ),
        CourseLesson(
            id: "sklep", title: "W sklepie",
            explain: "Ich möchte to grzeczne „chcę”. Potem rzeczownik: ein Brot, eine Flasche Wasser. Proszę: bitte.",
            again: "Nie ich will das. W sklepie: Ich möchte ein Brot, bitte.",
            words: [Beat(pl: "chciałbym", de: "ich möchte"), Beat(pl: "chleb", de: "ein Brot"), Beat(pl: "woda", de: "eine Flasche Wasser"), Beat(pl: "proszę", de: "bitte"), Beat(pl: "ile kosztuje", de: "was kostet das")],
            examples: [Beat(pl: "Chciałbym chleb, proszę.", de: "Ich möchte ein Brot, bitte."), Beat(pl: "Ile to kosztuje?", de: "Was kostet das?")],
            help: Beat(pl: "Chciałbym chleb, proszę.", de: "Ich möchte ein Brot, bitte."),
            solo: Beat(pl: "Ile to kosztuje?", de: "Was kostet das?"),
            listenDe: "Was möchten Sie? Ich möchte ein Brot, bitte. Das kostet zwei Euro.",
            listenPl: "Kasjer pyta, czego chcesz. Chleb. Kosztuje dwa euro.",
            question: "Ile kosztuje chleb?", options: ["Dwa euro", "Dwadzieścia minut", "Jedno zwolnienie"], answer: 0,
            check: Beat(pl: "Chciałbym chleb, proszę.", de: "Ich möchte ein Brot, bitte."),
            canSay: "Zamawiasz w sklepie i pytasz o cenę.",
            chapter: "A2",
            symbol: "bag"
        ),
        CourseLesson(
            id: "polecenie", title: "Polecenie na budowie",
            explain: "Polecenie jest krótkie: Räum die Palette weg. Pytasz, gdy nie wiesz: Wo soll die Palette hin?",
            again: "Nie ich räume, gdy szef każe tobie. Powtórz polecenie albo zapytaj gdzie.",
            words: [Beat(pl: "odsuń paletę", de: "räum die Palette weg"), Beat(pl: "gdzie ma stanąć", de: "wo soll die Palette hin"), Beat(pl: "ostrożnie", de: "vorsichtig"), Beat(pl: "kask", de: "der Helm"), Beat(pl: "załóż kask", de: "setz den Helm auf")],
            examples: [Beat(pl: "Odsuń paletę.", de: "Räum die Palette weg."), Beat(pl: "Gdzie ma stanąć paleta?", de: "Wo soll die Palette hin?")],
            help: Beat(pl: "Odsuń paletę.", de: "Räum die Palette weg."),
            solo: Beat(pl: "Gdzie ma stanąć paleta?", de: "Wo soll die Palette hin?"),
            listenDe: "Räum die Palette weg. Und setz den Helm auf.",
            listenPl: "Masz odsunąć paletę i założyć kask.",
            question: "Co masz zrobić?", options: ["Odsunąć paletę i założyć kask", "Iść do sklepu", "Kończyć zmianę"], answer: 0,
            check: Beat(pl: "Gdzie ma stanąć paleta?", de: "Wo soll die Palette hin?"),
            canSay: "Rozumiesz polecenie i pytasz, gdy miejsce nie jest jasne.",
            chapter: "A2",
            symbol: "hammer"
        )
    ]
}

enum CourseRule {
    static func mastered(write: Bool, speak: Bool) -> Bool { write && speak }

    static func unlocked(index: Int, previousDone: Bool) -> Bool {
        index <= 0 || previousDone
    }
}

enum CourseGate {
    struct Stop: Identifiable {
        let id: String
        let title: String
        let chapter: String
        let symbol: String
    }

    static var stops: [Stop] {
        CourseBank.all.map { lesson in
            let mark = lesson.symbol == "circle.fill" ? symbol(lesson.id) : lesson.symbol
            return Stop(id: lesson.id, title: lesson.title, chapter: lesson.chapter, symbol: mark)
        }
    }

    static func current() -> Stop {
        stops.first { !mastered($0.id) } ?? stops[stops.count - 1]
    }

    static func mastered(_ id: String) -> Bool {
        if list("coursePassed").contains(id) { return true }
        return CourseRule.mastered(write: has("write", id), speak: has("speak", id))
    }

    static func has(_ skill: String, _ id: String) -> Bool {
        list("courseSkill-\(skill)").contains(id)
    }

    static func mark(_ skill: String, _ id: String) {
        let key = "courseSkill-\(skill)"
        var rows = list(key)
        if !rows.contains(id) {
            rows.append(id)
            UserDefaults.standard.set(rows, forKey: key)
        }
    }

    static func brief() -> String {
        let now = current()
        let lesson = CourseBank.all.first { $0.id == now.id }
        let words = lesson?.words.map { "\($0.de) = \($0.pl)" }.joined(separator: ", ") ?? ""
        let hard = list("courseMiss").suffix(4).joined(separator: ", ")
        return "Aktualna lekcja: \(now.title), \(now.chapter). Słówka: \(words). Zasada: \(lesson?.explain ?? ""). Trudne zdania: \(hard.isEmpty ? "brak" : hard)."
    }

    private static func list(_ key: String) -> [String] {
        UserDefaults.standard.stringArray(forKey: key) ?? []
    }

    private static func symbol(_ id: String) -> String {
        switch id {
        case "jestem": return "person.fill"
        case "czas": return "clock.fill"
        case "spoznienie": return "bus.fill"
        case "rodzaj": return "textformat"
        case "przypadek": return "arrow.left.arrow.right"
        case "musze": return "bolt.fill"
        case "pytania": return "questionmark.bubble"
        default: return "hammer"
        }
    }
}

struct CourseView: View {
    var startID: String? = nil
    @EnvironmentObject var store: LearningStore
    @StateObject private var mic = Mic()
    @State private var index = 0
    @State private var step = 0
    @State private var typed = ""
    @State private var built: [String] = []
    @State private var note = ""
    @State private var alt = false
    @State private var heard = false
    @State private var picked: Int?
    @State private var passed: [String] = []
    @State private var misses: [String] = []
    @State private var recall = ""
    @State private var recallDone = true
    @FocusState private var writing: Bool

    private var lesson: CourseLesson { CourseBank.all[min(index, CourseBank.all.count - 1)] }
    private var names: [String] { ["Wyjaśnienie", "Słowa", "Przykłady", "Z pomocą", "Pisanie", "Słuch", "Pisanie bez pomocy", "Mówienie", "Umiesz"] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Lekcja \(index + 1) z \(CourseBank.all.count) · \(names[min(step, names.count - 1)])")
                    .font(.footnote)
                    .foregroundStyle(Theme.text2)
                ProgressView(value: Double(step + 1), total: 9).tint(Theme.accent)
                Text(lesson.title).font(.title2.bold())
                content
            }
            .padding(20)
            .padding(.bottom, 40)
        }
        .navigationTitle("Lekcja")
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear {
            passed = UserDefaults.standard.stringArray(forKey: "coursePassed") ?? []
            misses = UserDefaults.standard.stringArray(forKey: "courseMiss") ?? []
            mic.arm("de-DE")
            if let startID, let found = CourseBank.all.firstIndex(where: { $0.id == startID }) {
                let previousDone = found == 0 || CourseGate.mastered(CourseBank.all[found - 1].id)
                if CourseRule.unlocked(index: found, previousDone: previousDone) {
                    index = found
                    recallDone = found == 0 || CourseGate.mastered(CourseBank.all[found].id)
                }
            } else if let open = CourseBank.all.firstIndex(where: { !CourseGate.mastered($0.id) }) {
                index = open
                recallDone = open == 0
            }
        }
        .onDisappear { Talk.stop(); mic.stop() }
    }

    @ViewBuilder private var content: some View {
        if index > 0, !recallDone {
            recallBox
        } else {
            switch step {
            case 0: explain
            case 1: words
            case 2: examples
            case 3: help
            case 4: write(lesson.solo, next: 5)
            case 5: listen
            case 6: write(lesson.check, next: 7)
            case 7: speak
            default: finish
            }
        }
    }

    private var explain: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(alt ? lesson.again : lesson.explain)
            Button("Pokaż słowa") { step = 1 }.primaryButton()
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lesson.words, id: \.de) { word in
                Button { Talk.de(word.de, rate: 0.42) } label: {
                    HStack {
                        Text(word.de).font(.headline)
                        Spacer()
                        Text(word.pl).font(.subheadline).foregroundStyle(Theme.text2)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Button("Pokaż zdania") { step = 2 }.primaryButton()
        }
    }

    private var examples: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lesson.examples, id: \.de) { line in
                Button { Talk.de(line.de, rate: 0.42) } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.de).font(.headline)
                        Text(line.pl).font(.subheadline).foregroundStyle(Theme.text2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            Button("Ćwiczenie z pomocą") {
                built = []
                note = ""
                step = 3
            }
            .primaryButton()
        }
    }

    private var help: some View {
        let parts = lesson.help.de
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: "?", with: "")
            .replacingOccurrences(of: "!", with: "")
            .split(separator: " ")
            .map(String.init)
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedDescending }
        return VStack(alignment: .leading, spacing: 10) {
            Text("Ułóż zdanie. Kafelki są pomocą.").font(.subheadline).foregroundStyle(Theme.text2)
            Text(lesson.help.pl).font(.title3.bold())
            Text(built.isEmpty ? "Stuknij kafelki po kolei" : built.joined(separator: " "))
                .font(.title3.bold())
                .foregroundStyle(built.isEmpty ? Theme.text2 : Theme.text)
                .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                .padding(12)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 8)], spacing: 8) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    Button(part) {
                        built.append(part)
                        note = ""
                    }
                    .font(.headline)
                    .foregroundStyle(Color(hex: "10231A"))
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Theme.ok, in: Capsule())
                }
            }
            HStack {
                Button("Cofnij") { if !built.isEmpty { built.removeLast(); note = "" } }
                    .buttonStyle(MatteGlassButton())
                Button("Od nowa") { built = []; note = "" }
                    .buttonStyle(MatteGlassButton())
            }
            if !note.isEmpty { Text(note).font(.footnote).foregroundStyle(Theme.bad) }
            Button("Sprawdź układ") {
                let said = built.joined(separator: " ")
                if close(said, lesson.help.de) {
                    CourseGate.mark("recog", lesson.id)
                    typed = ""
                    alt = false
                    note = ""
                    step = 4
                } else {
                    note = said.isEmpty
                        ? "Najpierw stuknij kafelki. Kropki na końcu nie trzeba."
                        : "Widzę „\(said)”. Ułóż jeszcze raz w kolejności zdania."
                    built = []
                    keep(lesson.help)
                }
            }
            .primaryButton()
        }
    }

    private func write(_ beat: Beat, next: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Bez kafelków. Napisz sam.").font(.subheadline).foregroundStyle(Theme.text2)
            Text(beat.pl).font(.title3.bold())
            TextField("Po niemiecku", text: $typed, axis: .vertical)
                .lineLimit(2...4)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($writing)
            Button("Sprawdź") {
                if close(typed, beat.de) {
                    if next == 7 {
                        CourseGate.mark("write", lesson.id)
                        store.grade(word(beat), .easy, produced: true)
                    }
                    alt = false
                    typed = ""
                    heard = false
                    picked = nil
                    step = next
                    writing = false
                } else {
                    alt = true
                    let wrong = typed
                    typed = ""
                    store.noteSkill("sentence", ok: false)
                    keep(beat, said: wrong)
                }
            }
            .primaryButton()
            .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
            if alt {
                Text(lesson.again).foregroundStyle(Theme.text2)
                Text("Jedno spojrzenie: \(beat.de). Potem napisz to sam.").font(.footnote)
            }
        }
    }

    private var listen: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Najpierw samo ucho.").font(.subheadline).foregroundStyle(Theme.text2)
            Button { Talk.de(lesson.listenDe, rate: 0.42) } label: { Label("Odtwórz", systemImage: "speaker.wave.2.fill") }
                .buttonStyle(MatteGlassButton())
            if !heard {
                Button("Słyszałem") { heard = true }.primaryButton()
            } else {
                Text(lesson.listenDe).font(.headline)
                Text(lesson.listenPl).foregroundStyle(Theme.text2)
                Text(lesson.question).font(.headline)
                ForEach(lesson.options.indices, id: \.self) { i in
                    Button(lesson.options[i]) {
                        guard picked == nil else { return }
                        picked = i
                        if i != lesson.answer {
                            store.noteSkill("listen", ok: false)
                            keep(Beat(pl: lesson.question, de: lesson.options[lesson.answer]))
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundStyle(.white)
                    .background(fill(i), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                if picked != nil {
                    Button(picked == lesson.answer ? "Dalej, pisanie bez podpowiedzi" : "Najpierw poprawna odpowiedź") {
                        guard picked == lesson.answer else { return }
                        CourseGate.mark("listen", lesson.id)
                        store.noteSkill("listen", ok: true)
                        typed = ""
                        alt = false
                        step = 6
                    }
                    .primaryButton()
                    .disabled(picked != lesson.answer)
                }
            }
        }
    }

    private var speak: some View {
        let heard = mic.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = heard.isEmpty ? [] : Heard.parts(target: lesson.check.de, heard: heard)
        return VStack(alignment: .leading, spacing: 10) {
            Text("Powiedz zdanie do mikrofonu. Wpisywanie nie zalicza mówienia.")
                .font(.subheadline)
                .foregroundStyle(Theme.text2)
            Text(lesson.check.pl).font(.title3.bold())
            Button { Talk.de(lesson.check.de, rate: 0.42) } label: { Label("Posłuchaj wzoru", systemImage: "speaker.wave.2.fill") }
                .buttonStyle(MatteGlassButton())
            Button { mic.toggle() } label: { Label(mic.listening ? "Stop" : "Mówię", systemImage: "mic.fill") }
                .buttonStyle(MatteGlassButton())
            if !heard.isEmpty {
                HStack(spacing: 4) {
                    ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                        Text(part.word)
                            .font(.headline)
                            .foregroundStyle(part.ok ? Theme.ok : Theme.bad)
                    }
                }
            }
            Text("Telefon rozpoznaje słowa. Nie ocenia akcentu.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            if !mic.note.isEmpty { Text(mic.note).font(.footnote).foregroundStyle(Theme.text2) }
            Button("Sprawdź mówienie") {
                guard !heard.isEmpty else { return }
                if close(heard, lesson.check.de) {
                    CourseGate.mark("speak", lesson.id)
                    store.noteSkill("speak", ok: true)
                    if CourseGate.has("write", lesson.id), !passed.contains(lesson.id) {
                        passed.append(lesson.id)
                        UserDefaults.standard.set(passed, forKey: "coursePassed")
                        if !UserDefaults.standard.bool(forKey: "xp-\(lesson.id)") {
                            UserDefaults.standard.set(true, forKey: "xp-\(lesson.id)")
                            let chapterDone = CourseGate.stops.filter { $0.chapter == lesson.chapter }.allSatisfy { CourseGate.mastered($0.id) }
                            store.grantXP(15, badge: passed.count == 1 ? "pierwsza-lekcja" : (chapterDone ? "rozdzial-\(lesson.chapter)" : nil))
                        }
                    }
                    mic.stop()
                    step = 8
                } else {
                    store.noteSkill("speak", ok: false)
                    alt = true
                    keep(lesson.check, said: heard)
                }
            }
            .primaryButton()
            .disabled(heard.isEmpty)
            if alt { Text(lesson.again).foregroundStyle(Theme.text2) }
        }
    }

    private var finish: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(lesson.canSay)
            Text(lesson.check.de).font(.title3.bold())
            Text(lesson.check.pl).foregroundStyle(Theme.text2)
            Text("Lekcja jest zaliczona, bo napisałeś i powiedziałeś zdanie. Rozpoznanie kafelka tego nie robi.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            if !misses.isEmpty {
                Text("Do powtórki: \(misses.suffix(3).joined(separator: " · "))")
                    .font(.footnote)
                    .foregroundStyle(Theme.text2)
            }
            if index + 1 < CourseBank.all.count {
                Button("Następna lekcja") { open(index + 1) }.primaryButton()
            } else {
                Text("Koniec tej ścieżki. Trudniejsze tematy dochodzą, gdy te zdania piszesz sam.")
            }
        }
    }

    private var recallBox: some View {
        let previous = CourseBank.all[index - 1]
        return VStack(alignment: .leading, spacing: 10) {
            Text("Najpierw zdanie z poprzedniej lekcji").font(.subheadline).foregroundStyle(Theme.text2)
            Text(previous.check.pl).font(.title3.bold())
            TextField("Po niemiecku", text: $recall, axis: .vertical)
                .textFieldStyle(.roundedBorder)
            Button("Sprawdź") {
                if close(recall, previous.check.de) {
                    recallDone = true
                    alt = false
                } else {
                    alt = true
                    keep(previous.check)
                }
            }
            .primaryButton()
            if alt { Text("\(previous.again) Wzorzec: \(previous.check.de)").foregroundStyle(Theme.text2) }
        }
    }

    private func fill(_ i: Int) -> Color {
        guard let picked else { return Theme.card }
        if i == lesson.answer { return Theme.ok.opacity(0.85) }
        if i == picked { return Theme.bad.opacity(0.85) }
        return Theme.card
    }

    private func open(_ next: Int) {
        index = next
        step = 0
        typed = ""
        built = []
        note = ""
        alt = false
        heard = false
        picked = nil
        recall = ""
        recallDone = next == 0
    }

    private func keep(_ beat: Beat, said: String = "") {
        if !misses.contains(beat.pl) { misses.append(beat.pl) }
        UserDefaults.standard.set(misses, forKey: "courseMiss")
        store.grade(word(beat), .hard, produced: false)
        if !said.isEmpty, let kind = FaultScan.kind(said: said, expected: beat.de) {
            store.noteFault(kind)
        }
        HardBook.add(de: beat.de, pl: beat.pl)
        Haptic.bad()
    }

    private func word(_ beat: Beat) -> Word {
        Word(de: beat.de, pl: beat.pl, ex: beat.de, exPl: beat.pl, topic: "Lekcja", level: lesson.chapter)
    }

    private func close(_ typed: String, _ expected: String) -> Bool {
        if Normalizer.same(typed, expected) { return true }
        let said = Normalizer.clean(typed)
        let keys = Normalizer.clean(expected).split(separator: " ").map(String.init).filter { $0.count > 2 }
        guard !keys.isEmpty else { return false }
        let hit = keys.filter { said.contains($0) }.count
        return Double(hit) / Double(keys.count) >= 0.7
    }
}

private struct FlexibleChips: View {
    let parts: [String]
    let tap: (String) -> Void
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(parts, id: \.self) { part in
                    Button(part) { tap(part) }
                        .buttonStyle(MatteGlassButton())
                }
            }
        }
    }
}
