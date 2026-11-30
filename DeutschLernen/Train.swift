import AVFoundation
import SwiftUI

enum CoachData {
    struct Line: Identifiable {
        var id: String { de }
        let de: String
        let pl: String
        let topic: String
    }

    struct ListenQ: Identifiable {
        var id: String { de }
        let de: String
        let pl: String
        let question: String
        let options: [String]
        let answer: Int
    }

    struct Prompt: Identifiable {
        var id: String { pl }
        let pl: String
        let de: String
    }

    static let listen: [ListenQ] = [
        ListenQ(de: "Chef: Kommst du heute zur Frühschicht?\nDu: Der Bus hat Verspätung. Ich bin in zwanzig Minuten da.\nChef: Gut. Fang dann an der Rampe an.", pl: "Szef pyta, czy jesteś na porannej. Autobus się spóźnił, będziesz za dwadzieścia minut. Masz zacząć przy rampie.", question: "Kiedy będziesz na miejscu?", options: ["Za dwadzieścia minut", "Jutro rano", "Za godzinę", "Już jesteś"], answer: 0),
        ListenQ(de: "Arzt: Was fehlt Ihnen?\nDu: Mir tut der Rücken weh und ich brauche eine Krankschreibung.\nArzt: Seit wann ist das so?", pl: "Lekarz pyta, co dolega. Boli cię plecy i potrzebujesz zwolnienia. Pyta, od kiedy.", question: "Czego potrzebujesz od lekarza?", options: ["Zwolnienia", "Nowego kasku", "Recepty na okulary", "Skierowania na rentgen kolana"], answer: 0),
        ListenQ(de: "Verkäufer: Zusammen oder getrennt?\nDu: Getrennt, bitte. Kann ich mit Karte zahlen?\nVerkäufer: Ja. Möchten Sie eine Tüte?", pl: "Kasjer pyta, czy razem. Płacisz osobno kartą. Pyta o torbę.", question: "Jak płacisz?", options: ["Kartą, osobno", "Gotówką za wszystkich", "Bonem", "Nie płacisz"], answer: 0),
        ListenQ(de: "Amt: Haben Sie den Ausweis dabei?\nDu: Ja. Ich möchte den Wohnsitz anmelden.\nAmt: Füllen Sie bitte das Formular aus.", pl: "W urzędzie pytają o dowód. Chcesz zameldować adres. Masz wypełnić formularz.", question: "Co masz zrobić?", options: ["Wypełnić formularz", "Zapłacić kaucję", "Iść do lekarza", "Czekać na szefa"], answer: 0),
        ListenQ(de: "Kacper, hol bitte die Schaufel und komm zur Baustelle.", pl: "Kacper, przynieś proszę łopatę i przyjdź na budowę.", question: "Co masz zrobić?", options: ["Przynieść łopatę i przyjść na budowę", "Zostać w aucie", "Iść do lekarza"], answer: 0),
        ListenQ(de: "Wir fangen morgen um sechs Uhr an.", pl: "Jutro zaczynamy o szóstej.", question: "O której zaczynacie?", options: ["O ósmej", "O szóstej", "W południe"], answer: 1),
        ListenQ(de: "Mach das Loch achtzig Zentimeter tief.", pl: "Zrób dół na osiemdziesiąt centymetrów.", question: "Jak głęboki ma być dół?", options: ["40 cm", "80 cm", "2 metry"], answer: 1),
        ListenQ(de: "Pass auf, hier ist ein Kabel.", pl: "Uważaj, tu jest kabel.", question: "O co chodzi?", options: ["Uważaj, tu jest kabel", "Weź drabinę", "Idź na przerwę"], answer: 0),
        ListenQ(de: "Die Lieferung kommt erst um zehn.", pl: "Dostawa przyjedzie dopiero o dziesiątej.", question: "Kiedy jest dostawa?", options: ["O siódmej", "Już stoi", "Dopiero o dziesiątej"], answer: 2),
        ListenQ(de: "Kannst du den Transporter alleine beladen?", pl: "Czy możesz sam załadować busa?", question: "O co pyta?", options: ["Czy sam załadujesz busa", "Czy masz prawo jazdy na busa", "Czy bus jest zepsuty"], answer: 0),
        ListenQ(de: "Ich bin krank und komme heute nicht.", pl: "Jestem chory i dziś nie przyjdę.", question: "Co mówi pracownik?", options: ["Jest chory i dziś nie przyjdzie", "Spóźni się 10 minut", "Skończył robotę"], answer: 0),
        ListenQ(de: "Der Chef sagt, dass du morgen um sieben Uhr anfangen sollst.", pl: "Szef mówi, że masz jutro zacząć o siódmej.", question: "O której masz zacząć?", options: ["O 6:00", "O 7:00", "O 9:00"], answer: 1),
        ListenQ(de: "Die Pause ist um neun, fünfzehn Minuten.", pl: "Przerwa jest o dziewiątej, piętnaście minut.", question: "Kiedy jest przerwa?", options: ["O dziewiątej, 15 minut", "O dwunastej, godzina", "Nie ma przerwy"], answer: 0),
        ListenQ(de: "Zieh die Sicherheitsschuhe an, bevor du in die Halle gehst.", pl: "Załóż buty ochronne, zanim wejdziesz na halę.", question: "Co masz zrobić przed wejściem?", options: ["Założyć buty ochronne", "Zadzwonić do szefa", "Zostawić kask"], answer: 0),
        ListenQ(de: "Der Lkw steht an Tor drei. Bitte entladen.", pl: "Ciężarówka stoi przy bramie trzy. Proszę rozładować.", question: "Gdzie stoi ciężarówka?", options: ["Przy bramie 1", "Przy bramie 3", "Na parkingu gości"], answer: 1),
        ListenQ(de: "Wir brauchen noch zehn Paletten, nicht fünf.", pl: "Potrzebujemy jeszcze dziesięć palet, nie pięć.", question: "Ile palet?", options: ["Pięć", "Dziesięć", "Dwadzieścia"], answer: 1),
        ListenQ(de: "Kannst du die Spätschicht übernehmen? Der Kollege ist krank.", pl: "Możesz wziąć popołudniową zmianę? Kolega jest chory.", question: "O co prosi?", options: ["Żebyś wziął popołudniową zmianę", "Żebyś poszedł do lekarza", "Żebyś skończył wcześniej"], answer: 0),
        ListenQ(de: "Die Sendung ist beschädigt. Mach ein Foto und sag dem Chef Bescheid.", pl: "Przesyłka jest uszkodzona. Zrób zdjęcie i powiedz szefowi.", question: "Co z przesyłką?", options: ["Jest w drodze", "Jest uszkodzona", "Już poszła do klienta"], answer: 1),
        ListenQ(de: "Fahr nicht mit dem Stapler, wenn die Batterie rot ist.", pl: "Nie jedź wózkiem, kiedy bateria jest na czerwono.", question: "Kiedy nie wolno jechać wózkiem?", options: ["Gdy bateria jest czerwona", "Gdy jest przerwa", "Gdy szef patrzy"], answer: 0),
        ListenQ(de: "Der Arzt hat morgen um elf Zeit.", pl: "Lekarz ma jutro czas o jedenastej.", question: "O której jest lekarz?", options: ["O ósmej", "O jedenastej", "O trzeciej"], answer: 1),
        ListenQ(de: "Die Miete ist 450 Euro warm, inklusive Heizung.", pl: "Czynsz to 450 euro z mediami, z ogrzewaniem.", question: "Ile kosztuje pokój?", options: ["450 euro z ogrzewaniem", "450 euro plus prąd", "350 euro"], answer: 0),
        ListenQ(de: "Haben Sie eine Karte? Bar geht heute nicht.", pl: "Ma pan kartę? Gotówką dziś się nie da.", question: "Jak można zapłacić?", options: ["Tylko gotówką", "Kartą", "Przelewem za tydzień"], answer: 1),
        ListenQ(de: "Der Bus nach Burgwedel fährt um Viertel nach sechs.", pl: "Autobus do Burgwedel jedzie piętnaście po szóstej.", question: "O której jest autobus?", options: ["6:15", "6:45", "7:15"], answer: 0),
        ListenQ(de: "Bitte den Helm aufsetzen. Ohne Helm darfst du nicht hoch.", pl: "Proszę założyć kask. Bez kasku nie wolno iść na górę.", question: "Czego nie wolno?", options: ["Iść na górę bez kasku", "Pić wody", "Rozmawiać"], answer: 0),
        ListenQ(de: "Wir montieren zuerst links, dann rechts.", pl: "Najpierw montujemy z lewej, potem z prawej.", question: "Od której strony zaczynacie?", options: ["Od prawej", "Od lewej", "Od środka"], answer: 1),
        ListenQ(de: "Ruf mich an, wenn du auf dem Hof bist.", pl: "Zadzwoń, jak będziesz na placu.", question: "Kiedy masz zadzwonić?", options: ["Jak będziesz na placu", "Jutro rano", "Po fajrancie"], answer: 0),
        ListenQ(de: "Die Schrauben liegen im Regal B, Fach vier.", pl: "Śruby leżą w regale B, półka cztery.", question: "Gdzie są śruby?", options: ["Regał A, półka 2", "Regał B, półka 4", "W aucie"], answer: 1),
        ListenQ(de: "Heute ist Inventur. Zähl bitte die Kisten in Reihe zwei.", pl: "Dziś jest inwentaryzacja. Policz proszę skrzynki w rzędzie dwa.", question: "Co masz policzyć?", options: ["Skrzynki w rzędzie 2", "Ludzi na zmianie", "Kilometry"], answer: 0),
        ListenQ(de: "Ich habe das Werkzeug schon zurückgebracht.", pl: "Już oddałem narzędzie.", question: "Co zrobił z narzędziem?", options: ["Zgubił je", "Oddał je", "Kupił nowe"], answer: 1),
        ListenQ(de: "Die Schicht dauert bis 14 Uhr, nicht bis 16.", pl: "Zmiana trwa do 14, nie do 16.", question: "Do której trwa zmiana?", options: ["Do 14", "Do 16", "Do 18"], answer: 0),
        ListenQ(de: "Pass auf den nassen Boden auf. Da kann man ausrutschen.", pl: "Uważaj na mokrą podłogę. Można się poślizgnąć.", question: "Na co uważać?", options: ["Na mokrą podłogę", "Na zamknięte drzwi", "Na przerwę"], answer: 0)
    ]

    static let build: [Line] = [
        Line(de: "die Schaufel", pl: "łopata", topic: "Narzędzia"),
        Line(de: "die Schubkarre", pl: "taczka", topic: "Narzędzia"),
        Line(de: "der Vorschlaghammer", pl: "młot", topic: "Narzędzia"),
        Line(de: "die Wasserwaage", pl: "poziomica", topic: "Narzędzia"),
        Line(de: "Grab ein Loch.", pl: "Wykop dół.", topic: "Dół i wymiary"),
        Line(de: "Mach das Loch 80 Zentimeter tief.", pl: "Zrób dół na 80 centymetrów.", topic: "Dół i wymiary"),
        Line(de: "Das ist zu breit.", pl: "To jest za szerokie.", topic: "Dół i wymiary"),
        Line(de: "Miss noch mal nach.", pl: "Zmierz jeszcze raz.", topic: "Dół i wymiary"),
        Line(de: "Pass auf!", pl: "Uważaj!", topic: "Bezpieczeństwo"),
        Line(de: "Zieh die Handschuhe an.", pl: "Załóż rękawice.", topic: "Bezpieczeństwo"),
        Line(de: "Hier ist der Helm Pflicht.", pl: "Tu kask jest obowiązkowy.", topic: "Bezpieczeństwo"),
        Line(de: "Geh da nicht lang.", pl: "Tamtędy nie idź.", topic: "Bezpieczeństwo"),
        Line(de: "Hol bitte die Schaufel.", pl: "Przynieś proszę łopatę.", topic: "Polecenia"),
        Line(de: "Wir fangen um sechs Uhr an.", pl: "Zaczynamy o szóstej.", topic: "Polecenia"),
        Line(de: "Mach erst die andere Seite.", pl: "Najpierw zrób drugą stronę.", topic: "Polecenia"),
        Line(de: "Sag Bescheid, wenn du fertig bist.", pl: "Daj znać, jak skończysz.", topic: "Polecenia"),
        Line(de: "der Beton", pl: "beton", topic: "Materiały"),
        Line(de: "der Kies", pl: "żwir", topic: "Materiały"),
        Line(de: "das Kabel", pl: "kabel", topic: "Materiały"),
        Line(de: "die Schraube", pl: "śruba", topic: "Materiały")
    ]

    static let prompts: [Prompt] = [
        Prompt(pl: "Jutro mogę zacząć o szóstej.", de: "Ich kann morgen um sechs Uhr anfangen."),
        Prompt(pl: "Brakuje nam materiału.", de: "Uns fehlt Material."),
        Prompt(pl: "Zaraz będę.", de: "Ich bin gleich da."),
        Prompt(pl: "Nie rozumiem, proszę wolniej.", de: "Ich verstehe nicht, bitte langsamer."),
        Prompt(pl: "Gdzie mam to postawić?", de: "Wo soll ich das hinstellen?"),
        Prompt(pl: "Jestem chory i dziś nie przyjdę.", de: "Ich bin krank und komme heute nicht."),
        Prompt(pl: "Ile to kosztuje?", de: "Was kostet das?"),
        Prompt(pl: "Mogę jutro przyjść na rozmowę.", de: "Ich kann morgen zum Gespräch kommen.")
    ]

    static let say: [Prompt] = [
        Prompt(pl: "Pracuję dziś na budowie.", de: "Ich arbeite heute auf der Baustelle."),
        Prompt(pl: "Pracowałem sześć lat w Niemczech.", de: "Ich habe sechs Jahre in Deutschland gearbeitet."),
        Prompt(pl: "Proszę łopatę.", de: "Hol bitte die Schaufel."),
        Prompt(pl: "Uważaj, tu jest kabel.", de: "Pass auf, hier ist ein Kabel."),
        Prompt(pl: "Mogę zacząć o szóstej.", de: "Ich kann um sechs Uhr anfangen."),
        Prompt(pl: "Gdzie jest kierownik?", de: "Wo ist der Chef?")
    ]
}

enum HomeLayout {
    static let seed: [PracticeSlot] = [
        PracticeSlot(id: "pisanie", onHome: true),
        PracticeSlot(id: "slowka", onHome: true),
        PracticeSlot(id: "mowienie", onHome: true),
        PracticeSlot(id: "sluchanie", onHome: true),
        PracticeSlot(id: "bledy", onHome: true),
        PracticeSlot(id: "egzamin", onHome: true),
        PracticeSlot(id: "gramatyka", onHome: false),
        PracticeSlot(id: "postepy", onHome: false),
        PracticeSlot(id: "wymowa", onHome: false),
        PracticeSlot(id: "zwroty", onHome: false),
        PracticeSlot(id: "zeszyt", onHome: false),
        PracticeSlot(id: "zycie", onHome: false),
        PracticeSlot(id: "gry", onHome: false),
        PracticeSlot(id: "dyktando", onHome: false),
        PracticeSlot(id: "wiadomosci", onHome: false),
        PracticeSlot(id: "shadowing", onHome: false),
        PracticeSlot(id: "mowia", onHome: false),
        PracticeSlot(id: "trener", onHome: false),
        PracticeSlot(id: "praca", onHome: false),
        PracticeSlot(id: "plan", onHome: false),
        PracticeSlot(id: "offline", onHome: false),
        PracticeSlot(id: "ratunek", onHome: false)
    ]

    static func load() -> [PracticeSlot] {
        let known = Set(seed.map(\.id))
        guard let data = UserDefaults.standard.data(forKey: "homeLayout"),
              let saved = try? JSONDecoder().decode([PracticeSlot].self, from: data) else { return seed }
        var rows = saved.filter { known.contains($0.id) }
        for item in seed where !rows.contains(where: { $0.id == item.id }) {
            rows.append(item)
        }
        return rows
    }

    static func save(_ slots: [PracticeSlot]) {
        if let data = try? JSONEncoder().encode(slots) {
            UserDefaults.standard.set(data, forKey: "homeLayout")
        }
    }

    static func title(_ id: String) -> String {
        switch id {
        case "pisanie": return "Pisanie"
        case "slowka": return "Słówka"
        case "mowienie": return "Mówienie"
        case "sluchanie": return "Słuchanie"
        case "bledy": return "Błędy"
        case "egzamin": return "Egzamin"
        case "gramatyka": return "Gramatyka"
        case "postepy": return "Postępy"
        case "wymowa": return "Wymowa"
        case "zwroty": return "Zwroty"
        case "zeszyt": return "Zeszyt"
        case "zycie": return "Z życia"
        case "gry": return "Gry"
        case "dyktando": return "Dyktando"
        case "wiadomosci": return "Wiadomości"
        case "shadowing": return "Shadowing"
        case "mowia": return "Jak mówią"
        case "trener": return "Trener"
        case "praca": return "W pracy"
        case "plan": return "Plan dnia"
        case "offline": return "Offline"
        default: return "Ratunek"
        }
    }
}

struct HomeArrange: View {
    @Binding var slots: [PracticeSlot]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(slots) { slot in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(HomeLayout.title(slot.id))
                            Text(slot.onHome ? "Na głównej" : "Schowane")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(slot.onHome ? "Schowaj" : "Na główną") { toggle(slot.id) }
                            .font(.caption.weight(.semibold))
                    }
                }
                .onMove(perform: move)
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Co na głównej")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func move(_ source: IndexSet, _ destination: Int) {
        slots.move(fromOffsets: source, toOffset: destination)
    }

    private func toggle(_ id: String) {
        guard let index = slots.firstIndex(where: { $0.id == id }) else { return }
        if slots[index].onHome, slots.filter(\.onHome).count <= 2 { return }
        slots[index].onHome.toggle()
    }
}

struct TodayView: View {
    @EnvironmentObject var store: LearningStore
    @AppStorage("dailyMinutes") private var dailyMinutes = 20
    @AppStorage("didPlace") private var didPlace = false
    @AppStorage("paceChosen") private var paceChosen = false
    @AppStorage("dailyDoor") private var dailyDoor = ""
    @State private var planTick = 0
    @State private var showTest = false
    @State private var showPace = false
    @State private var showDoor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Halo!")
                                .font(.system(size: 34, weight: .bold))
                            Text("Dzisiaj nauczymy się czegoś nowego.")
                                .foregroundStyle(Theme.text2)
                        }
                        Spacer()
                        Text(Theme.dni(store.streak))
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.08), in: Capsule())
                    }
                    NavigationLink { CourseView() } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("DZIŚ")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color(hex: "16301C"))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Theme.ok, in: Capsule())
                            Text(CourseGate.current().title)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(.white)
                            Text("\(CourseGate.current().chapter) · jedna lekcja: słowa, słuch, pisanie i mówienie.")
                                .foregroundStyle(Theme.text2)
                            Text("Rozpocznij lekcję")
                                .font(.body.weight(.bold))
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .background(Theme.ok, in: Capsule())
                        }
                        .padding(16)
                        .background(Color(hex: "13241C"), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    LessonPath()
                    VStack(spacing: 10) {
                        homeLink("Mówienie", "Powiedz zdanie z lekcji", "mic.fill") { AITrainerView() }
                        homeLink("Słuchanie", "Najpierw ucho, potem pytanie", "headphones") { ListenView() }
                        homeLink("Słówka", "Powtórki i nowe słowa", "rectangle.stack") { WortHome() }
                        homeLink("Postępy", "Co już piszesz i mówisz", "chart.bar") { StatsView() }
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("TWÓJ PLAN NA DZIŚ")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color(hex: "16301C"))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Theme.ok, in: Capsule())
                            Spacer()
                            MinutePick(minutes: $dailyMinutes)
                                .frame(maxWidth: 220)
                        }
                        if let current {
                            Text(current.title)
                                .font(.system(size: 32, weight: .bold))
                            Text("Aplikacja dobiera kolejność z powtórek, błędów i słabszej umiejętności.")
                                .foregroundStyle(Theme.text2)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("1. TERAZ – ZACZNIJ TUTAJ")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Theme.ok)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Theme.ok.opacity(0.16), in: Capsule())
                                Text(current.title).font(.title3.bold())
                                Text("\(current.minutes) minut · \(current.detail)")
                                    .foregroundStyle(Theme.text2)
                                Text("Dlaczego? \(current.why)")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.ok)
                                PlanStepLink(block: current, prominent: true)
                                Button("Pomiń") {
                                    DayPlan.advance(done: false)
                                    planTick += 1
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.text2)
                            }
                            .padding(14)
                            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            ForEach(Array(upcoming.enumerated()), id: \.element.id) { offset, step in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(offset + 2)")
                                        .font(.headline)
                                        .foregroundStyle(Theme.text2)
                                        .frame(width: 18)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(step.title).font(.headline)
                                        Text("\(step.minutes) minut · \(step.detail)")
                                            .font(.subheadline)
                                            .foregroundStyle(Theme.text2)
                                    }
                                }
                            }
                            HStack {
                                Text("Krok \(min(DayPlan.index() + 1, max(planBlocks.count, 1))) z \(planBlocks.count)")
                                    .foregroundStyle(Theme.text2)
                                Spacer()
                                Text("\(studiedMinutes) / \(dailyMinutes) min")
                                    .font(.headline)
                            }
                            ProgressView(value: Double(DayPlan.index()), total: Double(max(planBlocks.count, 1)))
                                .tint(Theme.ok)
                        } else {
                            Text("Dzień zamknięty")
                                .font(.system(size: 32, weight: .bold))
                            Text("Zrobione: \(DayPlan.finished().count). Pominięte: \(DayPlan.skipped().count).")
                            Text("Czas dziś: \(studiedMinutes) min. Poprawne odpowiedzi: \(store.journal.day == LearningStore.dayKey() ? store.journal.todayOK : 0).")
                                .foregroundStyle(Theme.text2)
                            if let strong = strongSkill {
                                Text("Mocniej wychodzi: \(strong).").foregroundStyle(Theme.ok)
                            }
                            if let miss = store.journal.mistakes.first {
                                Text("Do poprawy: \(miss.fix.isEmpty ? miss.text : miss.fix)")
                                    .foregroundStyle(Theme.text2)
                            }
                            Text("Jutro plan zacznie się od innego tematu, nie od tego samego kroku.")
                                .foregroundStyle(Theme.text2)
                        }
                    }
                    .padding(16)
                    .background(Color(hex: "13241C"), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .id(planTick)
                    Text("Reszta nauki")
                        .font(.title3.weight(.semibold))
                    NavigationLink { MoreTools() } label: {
                        HStack {
                            Text("Rozmowy, gramatyka, praca i testy")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundStyle(.white)
                        .padding(16)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Text("Szybko")
                        .font(.title3.weight(.semibold))
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        trainTile("15 słów", "Rodzajnik i zdanie", "text.book.closed", 15) { FifteenView() }
                        trainTile("Test poziomu", "Osiem pytań, A1–B2", "checkmark.seal", 4) { PlacementTest(onDone: { didPlace = true }) }
                        trainTile("Odpowiedz", "Słyszysz i mówisz", "bubble.left.and.bubble.right", 8) { SpeakBackView() }
                        trainTile("Luki", "Ze słuchu", "ear", 8) { GapListenView() }
                        trainTile("Trudne", "To, co mylisz", "exclamationmark.triangle", 10) { HardWords() }
                        trainTile("Tempo", "10, 20, 30 albo 60 min", "timer", dailyMinutes) { PaceSheet(onDone: { paceChosen = true }) }
                    }
                    NavigationLink { RepairView() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "brain")
                                .font(.title2)
                                .foregroundStyle(Theme.ok)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Trener błędów").font(.headline)
                                Text("Powtarzaj to, co sprawia Ci trudność")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.text2)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Theme.text2)
                        }
                        .padding(16)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Twój rozwój").font(.headline)
                        HStack {
                            statBlock("\(sentences)", "Zdań")
                            statBlock("\(phrases)", "Zwrotów")
                            statBlock(bandNow, "Poziom")
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .navigationTitle("Start")
            .screenChrome()
            .containerBackground(for: .navigation) { Color.black }
            .onAppear {
                if ![10, 20, 30, 60].contains(dailyMinutes) { dailyMinutes = 30 }
                DayPlan.ensure(store)
                planTick += 1
                if !didPlace { showTest = true }
                else if !paceChosen { showPace = true }
                else if dailyDoor != LearningStore.dayKey() { showDoor = true }
            }
            .onChange(of: dailyMinutes) { _, _ in
                if DayPlan.index() == 0 { DayPlan.rebuild(store) }
                planTick += 1
            }
            .sheet(isPresented: $showTest, onDismiss: {
                if didPlace, !paceChosen { showPace = true }
            }) {
                PlacementTest { didPlace = true }
            }
            .sheet(isPresented: $showPace) {
                PaceSheet {
                    paceChosen = true
                    dailyDoor = LearningStore.dayKey()
                }
            }
            .sheet(isPresented: $showDoor) {
                NavigationStack {
                    DailyDoor { dailyDoor = LearningStore.dayKey() }
                }
            }
        }
    }

    private var planBlocks: [PlanBlock] {
        _ = planTick
        return DayPlan.ensure(store)
    }

    private var current: PlanBlock? {
        let blocks = planBlocks
        let cursor = DayPlan.index()
        guard cursor < blocks.count else { return nil }
        return blocks[cursor]
    }

    private var upcoming: [PlanBlock] {
        let blocks = planBlocks
        let cursor = DayPlan.index() + 1
        guard cursor < blocks.count else { return [] }
        return Array(blocks[cursor...])
    }

    private var studiedMinutes: Int {
        let ids = ["vocab", "vocab2", "listen", "speak", "talk", "work", "life", "fix"]
        return ids.reduce(0) { $0 + LessonClock.seconds($1) } / 60
    }

    private var strongSkill: String? {
        let rows = [
            ("słuchanie", store.journal.skillListenOK, store.journal.skillListenBad),
            ("mówienie", store.journal.skillSpeakOK, store.journal.skillSpeakBad),
            ("zdania", store.journal.skillSentenceOK, store.journal.skillSentenceBad),
            ("słówka", store.journal.skillVocabOK, store.journal.skillVocabBad)
        ]
        return rows.filter { $0.1 + $0.2 >= 3 }.max { lhs, rhs in
            Double(lhs.1) / Double(lhs.1 + lhs.2) < Double(rhs.1) / Double(rhs.1 + rhs.2)
        }?.0
    }

    private var dayPlan: (blocks: [PlanBlock], note: String) { DayPlan.make(store.journal) }

    private var planNow: Int { min(dailyMinutes, store.creditedToday) }

    private var sentences: Int {
        store.stats.filter { $0.key.contains(" ") && $0.value.correct > 0 }.count
    }

    private var phrases: Int {
        HardBook.all().filter { $0.hits >= 1 }.count
    }

    private var bandNow: String {
        let bands = store.bandProgress()
        return bands.first { Double($0.known) / Double(max($0.total, 1)) < 0.8 }?.name ?? "B2"
    }

    private func statBlock(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.system(size: 32, weight: .bold))
            Text(label).font(.caption).foregroundStyle(Theme.text2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func homeLink<Dest: View>(_ title: String, _ text: String, _ icon: String, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Theme.ok)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundStyle(.white)
                    Text(text).font(.subheadline).foregroundStyle(Theme.text2)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.text2)
            }
            .padding(14)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func trainTile<Dest: View>(_ title: String, _ text: String, _ icon: String, _ minutes: Int, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Theme.ok)
                Text(title).font(.headline).foregroundStyle(.white)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(Theme.text2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(minutes > 0 ? "\(minutes) minut" : "bez limitu")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.08), in: Capsule())
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var todayScore: Int {
        store.journal.day == LearningStore.dayKey() ? store.journal.todayOK : 0
    }

    private var planProgress: Double {
        Double(goals.filter(\.1).count) / 4
    }

    private func quick<Dest: View>(_ title: String, _ text: String, _ icon: String, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 108, alignment: .topLeading)
            .padding(14)
            .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func moreRow<Dest: View>(_ title: String, _ text: String, _ icon: String, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 42, height: 42)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundStyle(Theme.text)
                    Text(text).font(.subheadline).foregroundStyle(Theme.text2)
                }
                Spacer()
            }
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func homeTile(_ id: String) -> some View {
        switch id {
        case "pisanie": tile("Pisanie", "Po polsku, do nauki", "square.and.pencil") { WriteLearnView() }
        case "mowienie": tile("Mówienie", "Ćwicz rozmowę", "mic.fill") { TutorView() }
        case "slowka": tile("Słówka", "Najpierw zdanie", "rectangle.stack.fill") { StudyView() }
        case "sluchanie": tile("Słuchanie", "Rozumiej Niemców", "headphones") { ListenView() }
        case "postepy": tile("Postępy", "Sprawdzaj wyniki", "chart.bar.fill") { StatsView() }
        case "gramatyka": tile("Gramatyka", "Krótko, na przykładach", "textformat") { GrammarView() }
        case "wymowa": tile("Wymowa", "Powiedz i popraw", "waveform") { PronounceView() }
        case "bledy": tile("Błędy", "8 najczęstszych", "exclamationmark.bubble") { MistakeReview() }
        case "gry": tile("Gry", "Pary, zdania, czas", "gamecontroller") { GamesHome() }
        case "dyktando": tile("Dyktando", "Usłysz i zapisz", "pencil.line") { DictationView() }
        case "wiadomosci": tile("Wiadomości", "Czytaj i dodawaj", "newspaper") { NewsListView() }
        case "zycie": tile("Z życia", "Tekst, zdjęcie, głos", "plus.circle.fill") { CaptureView() }
        case "zwroty": tile("Zwroty", "Całe zdanie", "text.bubble") { PhraseView() }
        case "zeszyt": tile("Zeszyt", "Trudne zdania", "book.closed") { NotebookView() }
        case "egzamin": tile("Egzamin", "Z twoich błędów", "checkmark.seal") { ExamView() }
        case "shadowing": tile("Shadowing", "Powtórz na głos", "ear") { ShadowView() }
        case "mowia": tile("Jak mówią", "Potoczne zwroty", "quote.bubble") { StreetView() }
        case "trener": tile("Trener", "Twoje powtórki", "wrench.and.screwdriver") { RepairView() }
        case "praca": tile("W pracy", "Szef i kask", "hammer") { WorkHubView() }
        case "plan": tile("Plan dnia", "Słabsza umiejętność", "calendar") { DayPlanView() }
        case "offline": tile("Offline", "Bez sieci", "arrow.down.circle") { OfflineView() }
        default: tile("Ratunek", "Powtórz, wolniej", "exclamationmark.bubble") { RescueView() }
        }
    }

    private var levelName: String {
        switch store.masteredCount {
        case 0..<40: return "A1"
        case 40..<120: return "A1–A2"
        case 120..<220: return "A2"
        default: return "B1"
        }
    }

    private var todayKey: String { LearningStore.dayKey() }

    private var goals: [(String, Bool)] {
        [
            ("10 nowych słówek", store.reviewsToday >= 10),
            ("Rozmowa z AI", UserDefaults.standard.string(forKey: "didTalkDay") == todayKey),
            ("Słuchanie", UserDefaults.standard.string(forKey: "didListenDay") == todayKey),
            ("Powtórka błędów", UserDefaults.standard.string(forKey: "didFixDay") == todayKey)
        ]
    }

    private var goalCard: some View {
        let done = goals.filter(\.1).count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Dzisiejszy cel").font(.headline)
                Spacer()
                Text("\(done)/4 ukończone").font(.caption).foregroundStyle(Theme.text2)
            }
            ProgressView(value: Double(done), total: 4).tint(Theme.accent)
            goalRow("10 nowych słówek", goals[0].1) { StudyView() }
            goalRow("Rozmowa z AI", goals[1].1) { TutorView() }
            goalRow("Słuchanie", goals[2].1) { ListenView() }
            goalRow("Powtórka błędów", goals[3].1) { MistakeReview() }
        }
        .padding(12)
        .themedCard()
    }

    private func goalRow<Dest: View>(_ title: String, _ done: Bool, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 10) {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(done ? Theme.ok : Theme.text2)
                Text(title).foregroundStyle(Theme.text)
                Spacer()
            }
            .frame(minHeight: 36)
        }
        .buttonStyle(.plain)
    }

    private func tile<Dest: View>(_ title: String, _ text: String, _ icon: String, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            VStack(alignment: .leading, spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                Text(text)
                    .font(.caption2)
                    .foregroundStyle(Theme.text2)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
        }
        .buttonStyle(MatteGlassButton())
    }

    private var skillPills: some View {
        let journal = store.journal
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                pill("Słuch", journal.skillListenOK, journal.skillListenBad)
                pill("Gramatyka", journal.skillGrammarOK, journal.skillGrammarBad)
                pill("Mówienie", journal.skillSpeakOK, journal.skillSpeakBad)
                pill("Zdania", journal.skillSentenceOK, journal.skillSentenceBad)
                pill("Słówka", journal.skillVocabOK, journal.skillVocabBad)
            }
        }
        .frame(height: 52)
    }

    private func pill(_ name: String, _ ok: Int, _ bad: Int) -> some View {
        let total = ok + bad
        let label = total == 0 ? "brak" : "\(ok * 100 / total)%"
        let width = total == 0 ? 0.0 : 64 * Double(ok) / Double(total)
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Text(name).font(.caption.weight(.semibold))
                Text(label).font(.caption.weight(.bold))
            }
            .foregroundStyle(Theme.text)
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.card2).frame(width: 64, height: 12)
                Capsule().fill(Theme.ok).frame(width: width, height: 12)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Theme.card2, in: Capsule())
    }

    private var plan: some View {
        let goal = UserDefaults.standard.integer(forKey: "dailyGoal")
        let target = goal == 0 ? 20 : goal
        let done = min(store.reviewsToday, target)
        let progress = Double(done) / Double(max(target, 1))
        return HStack(alignment: .center, spacing: 12) {
            TutorAvatar()
            VStack(alignment: .leading, spacing: 4) {
                Text("Plan na dziś")
                    .font(.headline)
                Text("Najpierw 3 zdania wolno, potem powtórki, 1 scena i krótki test")
                    .font(.subheadline)
                    .foregroundStyle(Theme.text2)
            }
            Spacer(minLength: 8)
            ZStack {
                Circle().stroke(Color.white.opacity(0.12), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.gradient, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(progress * 100))%")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.text)
                    .contentTransition(.numericText())
            }
            .frame(width: 72, height: 72)
            .animation(.spring(duration: 0.5), value: progress)
        }
        .padding(16)
        .themedCard()
    }

    private func stat(_ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
            Text(title)
                .font(.footnote)
                .foregroundStyle(Theme.text2)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .padding(14)
        .themedCard(radius: 20)
    }

    private func wordCard(_ word: Word) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Zdanie na dziś")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            Text(word.de)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.text)
            Text(word.pl)
                .font(.subheadline)
                .foregroundStyle(Theme.text2)
            Button { Talk.de(word.ex) } label: {
                Text("Odtwórz").ghostButton()
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .themedCard()
    }

    private func tile<Dest: View>(_ title: String, _ icon: String, _ tint: Color, @ViewBuilder dest: () -> Dest) -> some View {
        NavigationLink { dest() } label: {
            VStack(spacing: 8) {
                IconBadge(system: icon, tint: tint)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
            }
            .frame(width: 96, height: 96)
            .themedCard(radius: 18)
        }
        .buttonStyle(.plain)
    }
}

struct ListenView: View {
    @EnvironmentObject var store: LearningStore
    @State private var deck: [CoachData.ListenQ] = []
    @State private var index = 0
    @State private var speed: Float = 0.46
    @State private var voice = ""
    @State private var picked: Int?
    @State private var showPL = false
    @State private var heardOnce = false
    @State private var saved = false
    @State private var voices: [(id: String, name: String)] = []

    private var item: CoachData.ListenQ? { index < deck.count ? deck[index] : nil }
    private var finished: Bool { !deck.isEmpty && index >= deck.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if finished {
                    LessonDone(title: "Gotowe", line: "Trafione: \(store.journal.listenOk) z \(store.journal.listenTries). Następnym razem będą inne polecenia.")
                    Button {
                        loadDeck(forceAll: true)
                    } label: {
                        Text("Jeszcze raz, inna kolejność").primaryButton()
                    }
                    .buttonStyle(.plain)
                } else if item == nil {
                    Text("Ładuję…").font(.title2.bold())
                } else if let item {
                    ThickBar(value: Double(index) / Double(max(deck.count, 1)))
                    TutorSay(text: "Najpierw samo ucho. Pytanie wejdzie po odtworzeniu.")
                    Text("\(index + 1) z \(deck.count)")
                        .font(.footnote)
                        .foregroundStyle(Theme.text2)
                    Picker("Tempo", selection: $speed) {
                        Text("Wolno").tag(Float(0.35))
                        Text("Normalnie").tag(Float(0.46))
                        Text("Szybko").tag(Float(0.62))
                    }
                    .pickerStyle(.segmented)
                    VoiceSexButtons()
                    if voices.count > 1 {
                        Picker("Głos", selection: $voice) {
                            Text("Domyślny").tag("")
                            ForEach(voices, id: \.id) { v in Text(v.name).tag(v.id) }
                        }
                    }
                    Button {
                        heardOnce = true
                        Talk.de(item.de, rate: speed, voice: voice.isEmpty ? nil : voice)
                    } label: {
                        Label(heardOnce ? "Odtwórz jeszcze raz" : "Odtwórz bez napisów", systemImage: "speaker.wave.2.fill")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 52)
                            .background(Theme.ok, in: Capsule())
                            .foregroundStyle(Theme.ink)
                    }
                    .buttonStyle(.plain)
                    if !heardOnce {
                        Text("Najpierw samo ucho. Pytanie wejdzie po odtworzeniu, tekst dopiero po odpowiedzi.")
                            .font(.footnote)
                            .foregroundStyle(Theme.text2)
                    }
                    if heardOnce {
                    Text(item.question)
                        .font(.title3.bold())
                        .foregroundStyle(Theme.text)
                    ForEach(item.options.indices, id: \.self) { i in
                        Button { choose(i, item) } label: {
                            Text(item.options[i])
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(mark(i, item) ? Color(hex: "10231A") : Theme.text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 60)
                                .background(fill(i, item), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(picked != nil && i != picked && i != item.answer)
                    }
                    if picked != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.de).font(.title3.bold())
                            Text(item.pl).foregroundStyle(Theme.text2)
                            if picked == item.answer {
                                Text("Dobrze.")
                                    .font(.headline)
                                    .foregroundStyle(Theme.ok)
                            } else {
                                VocabHintCard(card: .line(Talk.spoken(item.de), item.pl))
                            }
                            Button { Talk.de(item.de, rate: speed, voice: voice.isEmpty ? nil : voice) } label: {
                                Label("Posłuchaj jeszcze raz, już z tekstem", systemImage: "speaker.wave.2")
                            }
                            .buttonStyle(MatteGlassButton())
                            Button {
                                store.pinForReview(Word(
                                    de: item.de,
                                    pl: item.pl,
                                    ex: item.de,
                                    exPl: item.pl,
                                    topic: "Słuchanie",
                                    level: "A2"
                                ))
                                saved = true
                            } label: {
                                Label(saved ? "Jest w powtórkach" : "Nie rozumiem — dodaj do powtórek", systemImage: saved ? "checkmark" : "plus.rectangle.on.rectangle")
                                    .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .buttonStyle(.plain)
                            .disabled(saved)
                        }
                        .padding(12)
                        .themedCard(radius: 16)
                        Button { advance(item) } label: {
                            Text(index + 1 >= deck.count ? "Zakończ" : "Dalej").primaryButton()
                        }
                        .buttonStyle(.plain)
                    }
                    }
                    if store.journal.listenTries > 0 {
                        Text("Trafione: \(store.journal.listenOk) z \(store.journal.listenTries)")
                            .font(.footnote)
                            .foregroundStyle(Theme.text2)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .navigationTitle("Słuchanie")
        .screenChrome()
        .lessonClock("listen", goal: DayPlan.minutes("listen", store.journal))
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear {
            if deck.isEmpty { loadDeck(forceAll: false) }
            voices = AVSpeechSynthesisVoice.speechVoices()
                .filter { $0.language.hasPrefix("de") }
                .map { ($0.identifier, $0.name) }
            showIsland()
        }
        .onDisappear {
            Talk.stop()
            Island.finish(reviews: store.reviewsToday)
        }
    }

    private func loadDeck(forceAll: Bool) {
        let heard = forceAll ? [] : (UserDefaults.standard.stringArray(forKey: "heardListen") ?? [])
        if forceAll { UserDefaults.standard.removeObject(forKey: "heardListen") }
        let fresh = (VocabBook.freshListen() + CoachData.listen + DailyPack.listen + SiteTalk.listen).filter { !heard.contains($0.de) }
        let pool = fresh.isEmpty ? (CoachData.listen + DailyPack.listen + SiteTalk.listen) : fresh
        let talks = pool.filter { $0.de.contains("\n") }
        let lines = pool.filter { !$0.de.contains("\n") }.shuffled()
        deck = talks + lines
        index = 0
        picked = nil
        showPL = false
        heardOnce = false
        saved = false
        showIsland()
    }

    private func choose(_ i: Int, _ item: CoachData.ListenQ) {
        guard picked == nil else { return }
        picked = i
        let ok = i == item.answer
        if ok { Haptic.good() } else { Haptic.bad() }
        store.noteListen(ok: ok)
    }

    private func advance(_ item: CoachData.ListenQ) {
        var heard = UserDefaults.standard.stringArray(forKey: "heardListen") ?? []
        if !heard.contains(item.de) { heard.append(item.de) }
        UserDefaults.standard.set(heard, forKey: "heardListen")
        picked = nil
        showPL = false
        heardOnce = false
        saved = false
        index += 1
        showIsland()
        if !deck.isEmpty, index >= deck.count {
            DayPlan.complete(kind: "listen")
        }
    }

    private func showIsland() {
        guard let item, !finished else {
            Island.finish(reviews: store.reviewsToday)
            return
        }
        Island.lesson(title: "Słuchanie", de: item.de, pl: item.pl, done: index, total: max(deck.count, 1))
    }

    private func fill(_ i: Int, _ item: CoachData.ListenQ) -> Color {
        guard let picked else { return Theme.card2 }
        if i == item.answer { return Theme.ok }
        if i == picked { return Theme.bad }
        return Theme.card2
    }

    private func mark(_ i: Int, _ item: CoachData.ListenQ) -> Bool {
        guard let picked else { return false }
        return i == item.answer || i == picked
    }
}

struct PronounceView: View {
    @EnvironmentObject var store: LearningStore
    @StateObject private var mic = Mic()
    @State private var deck: [CoachData.Prompt] = []
    @State private var index = 0
    @State private var parts: [(word: String, ok: Bool)] = []
    @State private var alive = true

    private var item: CoachData.Prompt {
        deck.indices.contains(index) ? deck[index] : CoachData.Prompt(pl: "Gotowe na dziś.", de: "Das war alles.")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(item.pl).font(.headline)
            Text(item.de).font(.title2.bold())
            Text("Mikrofon pokazuje tylko słowa, które naprawdę rozpoznał. To nie jest ocena akcentu.")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            VoiceSexButtons()
            PaceButtons()
            Text("\(min(index + 1, max(deck.count, 1))) z \(deck.count)")
                .font(.footnote)
                .foregroundStyle(Theme.text2)
            Button { Talk.de(item.de, rate: 0.42) } label: {
                Label("Posłuchaj", systemImage: "speaker.wave.2")
            }
            .buttonStyle(MatteGlassButton())
            if !parts.isEmpty {
                SaidWords(parts: parts)
                let bad = parts.filter { !$0.ok }.map(\.word)
                if bad.isEmpty {
                    Text("Całe zdanie było słyszalne.").foregroundStyle(Theme.ok)
                } else {
                    Text("Źle albo za cicho: \(bad.joined(separator: ", ")). Powiedz te słowa jeszcze raz.")
                        .foregroundStyle(Color(hex: "FF453A"))
                }
                Text("Usłyszałem: \(mic.text)").font(.footnote).foregroundStyle(Theme.text2)
            }
            if !mic.note.isEmpty { Text(mic.note).font(.caption).foregroundStyle(.secondary) }
            if mic.listening { Text(mic.text.isEmpty ? "Słucham…" : mic.text).font(.footnote) }
            if mic.note.contains("niepytany") || mic.note.contains("odmowa") || mic.note.contains("Brak zgody") {
                Button("Pozwól na mikrofon") { mic.allowPrompt() }
                    .buttonStyle(MatteGlassButton())
            }
            HStack {
                Button { mic.toggle() } label: {
                    Label(mic.listening ? "Stop" : "Powiedz", systemImage: "mic.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(MatteGlassButton())
                .tint(mic.listening ? Ink.clay : Ink.brass)
                Button(index + 1 >= deck.count ? "Od nowa" : "Następne") {
                    mic.stop()
                    parts = []
                    if index + 1 >= deck.count {
                        deck = DailyPack.say.shuffled()
                        index = 0
                    } else {
                        index += 1
                    }
                    showSpeak(listening: false)
                }
                .buttonStyle(MatteGlassButton())
            }
            Text("Zielone słowo było słyszalne. Czerwone popraw jeszcze raz, zwłaszcza końcówkę.")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Wymowa")
        .containerBackground(for: .navigation) { NightGlow() }
        .onAppear {
            if deck.isEmpty { deck = DailyPack.say.shuffled() }
            showSpeak(listening: false)
        }
        .onChange(of: mic.listening) { was, now in
            guard alive else { return }
            if now { showSpeak(listening: true) }
            guard was, !now else { return }
            let heard = mic.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !heard.isEmpty else {
                showSpeak(listening: false)
                return
            }
            parts = Heard.parts(target: item.de, heard: heard)
            store.noteSaid(ok: !parts.isEmpty && parts.allSatisfy(\.ok))
            showSpeak(listening: false)
        }
        .onDisappear {
            alive = false
            mic.stop()
            Talk.stop()
            Island.finish(reviews: store.reviewsToday)
        }
    }

    private func showSpeak(listening: Bool) {
        let bad = parts.filter { !$0.ok }
        Island.speak(
            de: item.de,
            pl: item.pl,
            done: index,
            total: max(deck.count, 1),
            ok: !parts.isEmpty && bad.isEmpty,
            marked: !parts.isEmpty,
            listening: listening
        )
    }
}

struct SaidWords: View {
    let parts: [(word: String, ok: Bool)]
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    Text(part.word)
                        .font(.headline)
                        .foregroundStyle(part.ok ? Ink.pine : Ink.clay)
                }
            }
        }
    }
}

struct BuildView: View {
    @EnvironmentObject var store: LearningStore
    @State private var topic = "Polecenia"
    @State private var added = ""

    private var topics: [String] {
        var seen: [String] = []
        for line in CoachData.build where !seen.contains(line.topic) { seen.append(line.topic) }
        return seen
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Krótkie polecenia z budowy. Stuknij, żeby usłyszeć. Potem powiedz je sam w Wymowie.")
                    .font(.footnote).foregroundStyle(.secondary)
                Picker("Dział", selection: $topic) {
                    ForEach(topics, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
                ForEach(CoachData.build.filter { $0.topic == topic }) { line in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.de).font(.headline)
                        Text(line.pl).font(.footnote).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .liquidGlass(radius: 18)
                    .onTapGesture { Talk.de(line.de, rate: 0.42) }
                }
                Button("Dodaj ten dział do fiszek") { saveTopic() }
                    .buttonStyle(MatteGlassButton())
                    .tint(Ink.brass)
                if !added.isEmpty { Text(added).font(.footnote).foregroundStyle(.secondary) }
            }
            .padding()
        }
        .navigationTitle("Budowa")
        .containerBackground(for: .navigation) { NightGlow() }
        .onDisappear { Talk.stop() }
    }

    private func saveTopic() {
        let words = CoachData.build.filter { $0.topic == topic }.map {
            Word(de: $0.de, pl: $0.pl, ex: $0.de, exPl: $0.pl, topic: "Budowa", level: "A2")
        }
        let n = store.addWords(words)
        added = n == 0 ? "Te zwroty już są w powtórkach." : "Doszło \(n). Wyjdą, kiedy przyjdzie ich kolej."
    }
}

struct SentenceView: View {
    @State private var index = 0
    @State private var typed = ""
    @State private var verdict = ""
    @State private var loading = false

    private var item: CoachData.Prompt { CoachData.prompts[index % CoachData.prompts.count] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Powiedz to po niemiecku. Najpierw sam, potem porównanie.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text(item.pl).font(.title2.bold())
                TextField("Twoje zdanie po niemiecku", text: $typed, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
                Button("Sprawdź") { check() }
                    .buttonStyle(MatteGlassButton())
                    .tint(Ink.brass)
                    .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                if !verdict.isEmpty {
                    Text(verdict).font(.body)
                    Text("Naturalnie: \(item.de)").font(.headline)
                    Button { Talk.de(item.de) } label: { Label("Posłuchaj", systemImage: "speaker.wave.2") }
                        .buttonStyle(MatteGlassButton())
                }
                Button(loading ? "Czekam…" : "Oceń przez AI") { Task { await ask() } }
                    .buttonStyle(MatteGlassButton())
                    .disabled(loading || typed.trimmingCharacters(in: .whitespaces).isEmpty)
                Button("Następne zdanie") {
                    index += 1
                    typed = ""
                    verdict = ""
                }
                .buttonStyle(MatteGlassButton())
            }
            .padding()
        }
        .navigationTitle("Zdania")
        .containerBackground(for: .navigation) { NightGlow() }
        .scrollDismissesKeyboard(.interactively)
        .onDisappear { Talk.stop() }
    }

    private func check() {
        let ok = Normalizer.same(typed, item.de) || Normalizer.clean(typed).contains(Normalizer.clean(item.de))
        verdict = ok ? "Dobrze. Tak się tego używa." : "Blisko albo inaczej. Porównaj z wersją poniżej i powiedz ją na głos."
    }

    private func ask() async {
        loading = true
        defer { loading = false }
        let prompt = """
        Uczeń miał powiedzieć po niemiecku zdanie: \(item.pl)
        Napisał: \(typed)
        Wzorzec: \(item.de)
        Daj najlepszą naturalną wersję i jedno zdanie po polsku, co poprawić.
        Format:
        DE: zdanie
        PL: wyjaśnienie
        """
        do {
            verdict = try await Gemini.send(
                messages: [GeminiMessage(role: "user", text: prompt)],
                system: "Jesteś nauczycielem niemieckiego dla Polaka z budowy. Krótko.")
        } catch {
            verdict = error.localizedDescription
        }
    }
}

struct ClipView: View {
    @EnvironmentObject var store: LearningStore
    @State private var text = ""
    @State private var note = ""
    @State private var loading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Wklej transkrypcję z YouTube albo kawałek rozmowy. Wyciągnę z tego słówka do powtórek.")
                    .font(.footnote).foregroundStyle(.secondary)
                TextField("Tekst po niemiecku", text: $text, axis: .vertical)
                    .lineLimit(6...14)
                    .textFieldStyle(.roundedBorder)
                Button(loading ? "Czytam…" : "Wyciągnij słówka") { Task { await pull() } }
                    .buttonStyle(MatteGlassButton())
                    .tint(Ink.brass)
                    .disabled(loading || text.trimmingCharacters(in: .whitespacesAndNewlines).count < 12)
                if !note.isEmpty { Text(note).font(.footnote) }
            }
            .padding()
        }
        .navigationTitle("Z filmu")
        .scrollDismissesKeyboard(.interactively)
        .containerBackground(for: .navigation) { NightGlow() }
    }

    private func pull() async {
        loading = true
        note = ""
        defer { loading = false }
        let prompt = """
        Tekst:
        \(text.prefix(4000))
        Wyciągnij do 8 przydatnych zwrotów z tego tekstu, poziom A2, praca albo codzienność.
        Pomiń dzień dobry, dziękuję i liczby.
        JSON {"items":[{"de":"","pl":"","ex":"","exPl":"","topic":"Z filmu"}]}. Nic poza JSON.
        """
        do {
            let raw = try await Gemini.send(
                messages: [GeminiMessage(role: "user", text: prompt)],
                system: "Odpowiadasz wyłącznie JSON-em.",
                json: true)
            let items = try WordJSON.decode(raw)
            let added = store.addWords(items.map {
                Word(de: $0.de, pl: $0.pl, ex: $0.ex, exPl: $0.exPl, topic: "Z filmu", level: "A2")
            })
            note = added == 0 ? "Nic nowego. Te zwroty już masz." : "Doszło \(added) do powtórek."
        } catch {
            note = error.localizedDescription
        }
    }
}

struct WordsView: View {
    @EnvironmentObject var store: LearningStore
    @State private var query = ""
    @State private var band = "Wszystkie"
    @State private var deck = false

    private var filtered: [Word] {
        store.catalog(level: band == "Wszystkie" || band == "Powtórka" ? "wszystkie" : band).filter { word in
            let bandOK = band != "Powtórka" || (store.stats[word.de]?.due ?? .distantFuture) <= Date()
            let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
            let textOK = q.isEmpty || word.de.localizedCaseInsensitiveContains(q) || word.pl.localizedCaseInsensitiveContains(q)
            return bandOK && textOK
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Szukaj słowa", text: $query)
                .textFieldStyle(.roundedBorder)
            Picker("Filtr", selection: $band) {
                Text("Wszystkie").tag("Wszystkie")
                Text("A1").tag("A1")
                Text("A2").tag("A2")
                Text("B1").tag("B1")
                Text("B2").tag("B2")
            }
            .pickerStyle(.menu)
            HStack {
                Text("\(filtered.count) słówek").font(.footnote).foregroundStyle(Ink.muted)
                Spacer()
                Button("Fiszki") { deck = true }
                    .buttonStyle(.plain)
                    .foregroundStyle(Ink.accent)
                    .disabled(filtered.isEmpty)
            }
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filtered) { word in
                        HStack(spacing: 12) {
                            Button { Talk.de(word.de) } label: {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Ink.accent)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(word.de).font(.headline)
                                Text(word.pl).font(.footnote).foregroundStyle(Ink.muted)
                            }
                            Spacer()
                            Image(systemName: (store.stats[word.de]?.days.count ?? 0) >= 3 ? "star.fill" : "star")
                                .foregroundStyle(Ink.accent.opacity((store.stats[word.de]?.box ?? 0) >= 4 ? 1 : 0.35))
                        }
                        .padding(12)
                        .liquidGlass(radius: 16)
                    }
                }
            }
        }
        .padding()
        .navigationTitle("Słownik")
        .containerBackground(for: .navigation) { NightGlow() }
        .fullScreenCover(isPresented: $deck) {
            FlashDeck(words: filtered)
        }
    }
}

struct FlashDeck: View {
    @EnvironmentObject var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    let words: [Word]
    @State private var index = 0
    @State private var revealed = false

    private var word: Word? { words.isEmpty ? nil : words[index % words.count] }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button { dismiss() } label: { Image(systemName: "xmark") }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                Spacer()
                Text("\(min(index + 1, max(words.count, 1))) / \(words.count)")
                    .foregroundStyle(Ink.muted)
            }
            GeometryReader { geo in
                Capsule().fill(Color.white.opacity(0.08))
                    .overlay(alignment: .leading) {
                        Capsule().fill(Ink.accent)
                            .frame(width: words.isEmpty ? 0 : geo.size.width * CGFloat(index + 1) / CGFloat(words.count))
                    }
            }
            .frame(height: 4)
            Spacer()
            if let word {
                VStack(spacing: 12) {
                    Text(word.level).font(.caption).foregroundStyle(Ink.accent)
                    Text(word.de).font(.system(size: 36, weight: .bold)).multilineTextAlignment(.center)
                    Text(revealed ? word.pl : "Stuknij, żeby odwrócić")
                        .font(revealed ? .title3 : .footnote)
                        .foregroundStyle(revealed ? .white : Ink.muted)
                        .multilineTextAlignment(.center)
                }
                .padding(28)
                .frame(maxWidth: .infinity, minHeight: 280)
                .liquidGlass(radius: 28)
                .onTapGesture { revealed.toggle() }
            }
            Spacer()
            HStack(spacing: 28) {
                Button { grade(.hard) } label: {
                    Image(systemName: "xmark").font(.title2).frame(width: 64, height: 64)
                        .background(Ink.clay, in: Circle())
                }
                .buttonStyle(.plain)
                Button { if let word { Talk.de(word.de) } } label: {
                    Image(systemName: "speaker.wave.2").font(.title3).frame(width: 56, height: 56)
                        .background(Ink.card, in: Circle())
                }
                .buttonStyle(.plain)
                Button { grade(.easy) } label: {
                    Image(systemName: "checkmark").font(.title2).frame(width: 64, height: 64)
                        .background(Ink.pine, in: Circle())
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(.white)
        }
        .padding()
        .background(Ink.bg.ignoresSafeArea())
    }

    private func grade(_ g: Grade) {
        guard let word else { return }
        store.grade(word, g)
        revealed = false
        if index + 1 >= words.count { dismiss() } else { index += 1 }
    }
}
