import SwiftUI

// MARK: - Model kroku lekcji

enum SpKind {
    case intro, pick, listen, cloze, type
}

struct SpStep: Identifiable {
    let id = UUID()
    let word: Word
    let kind: SpKind
    var options: [String] = []
    var answer: String = ""
    var prompt: String = ""
    var hint: String = ""

    var title: String {
        switch kind {
        case .intro: return "Nowe słowo. Posłuchaj i powtórz na głos."
        case .pick: return "Co to znaczy?"
        case .listen: return "Posłuchaj i wybierz, co usłyszałeś."
        case .cloze: return "Uzupełnij zdanie."
        case .type: return "Jak to będzie po niemiecku?"
        }
    }
}

struct SpFeedback {
    let ok: Bool
    let title: String
    let detail: String
}

struct SpResult: Identifiable {
    let id = UUID()
    let word: Word
    let misses: Int
    let isNew: Bool
}

// MARK: - Silnik lekcji

@MainActor
final class SpEngine: ObservableObject {
    @Published var current: SpStep?
    @Published var done = 0
    @Published var total = 1
    @Published var finished = false
    @Published var results: [SpResult] = []

    private var queue: [SpStep] = []
    private var lesson: [Word] = []
    private var newSet = Set<String>()
    private var misses: [String: Int] = [:]
    private var pool: [Word] = []
    private var store: LearningStore?

    var progress: Double {
        total <= 0 ? 0 : min(1, Double(done) / Double(total))
    }

    func start(store: LearningStore, level: String) {
        self.store = store
        pool = store.catalog(level: level)
        lesson = store.nextSession(size: 6, maxNew: 4, level: level)
        newSet = Set(lesson.filter { store.stats[$0.de] == nil }.map { $0.de })
        misses = [:]
        results = []
        finished = false
        done = 0

        var steps: [SpStep] = []
        for w in lesson {
            if newSet.contains(w.de) {
                steps.append(SpStep(word: w, kind: .intro))
            }
            steps.append(makePick(w))
        }
        for w in lesson.shuffled() {
            steps.append(makeListen(w))
        }
        for w in lesson.shuffled() {
            if let c = makeCloze(w) { steps.append(c) }
        }
        for w in lesson.shuffled() {
            steps.append(makeType(w))
        }
        queue = steps
        total = max(steps.count, 1)
        current = queue.first
        if steps.isEmpty { finish() }
    }

    func advance(correct: Bool) {
        guard let cur = current else { return }
        if !queue.isEmpty { queue.removeFirst() }
        if cur.kind == .intro || correct {
            done += 1
        } else {
            let key = cur.word.de
            misses[key, default: 0] += 1
            let m = misses[key] ?? 1
            if m <= 3 {
                let again: SpStep
                switch cur.kind {
                case .listen:
                    again = makeListen(cur.word)
                case .cloze:
                    again = makeCloze(cur.word) ?? makePick(cur.word)
                case .type:
                    again = m >= 2 ? makePick(cur.word) : makeType(cur.word)
                default:
                    again = makePick(cur.word)
                }
                let at = min(3, queue.count)
                queue.insert(again, at: at)
                total += 1
            } else {
                done += 1
            }
        }
        if queue.isEmpty {
            finish()
        } else {
            current = queue.first
        }
    }

    func judgeTyped(_ typed: String, step: SpStep) -> AnswerCheck.Verdict {
        let want = Normalizer.clean(step.word.de)
        let got = Normalizer.clean(typed)
        if got == want { return .exact }
        if pool.contains(where: { $0.pl == step.word.pl && Normalizer.clean($0.de) == got }) {
            return .exact
        }
        let verdict = AnswerCheck.judge(got, want)
        if verdict == .typo && want.count < 5 { return .wrong }
        return verdict
    }

    // MARK: kończenie

    private func finish() {
        var out: [SpResult] = []
        for w in lesson {
            let m = misses[w.de] ?? 0
            let isNew = newSet.contains(w.de)
            if let store {
                if m == 0 {
                    store.grade(w, isNew ? .mid : .easy, produced: true)
                } else if m == 1 {
                    store.grade(w, .mid)
                } else {
                    store.grade(w, .hard)
                }
                if m > 0 {
                    store.addMistake("\(w.pl) | \(w.de)")
                }
            }
            out.append(SpResult(word: w, misses: m, isNew: isNew))
        }
        results = out
        current = nil
        finished = true
    }

    // MARK: budowanie kroków

    private func distractors(_ w: Word, count: Int, polish: Bool) -> [String] {
        var out: [String] = []
        let ref = Normalizer.clean(polish ? w.pl : w.de)
        var tries = 0
        while out.count < count && tries < 300 {
            tries += 1
            guard let c = pool.randomElement() else { break }
            let val = polish ? c.pl : c.de
            if val.isEmpty || val.count > 40 { continue }
            if Normalizer.clean(val) == ref { continue }
            if out.contains(where: { Normalizer.clean($0) == Normalizer.clean(val) }) { continue }
            out.append(val)
        }
        return out
    }

    private func makePick(_ w: Word) -> SpStep {
        var opts = distractors(w, count: 3, polish: true)
        opts.append(w.pl)
        return SpStep(word: w, kind: .pick, options: opts.shuffled(), answer: w.pl)
    }

    private func makeListen(_ w: Word) -> SpStep {
        var opts = distractors(w, count: 3, polish: false)
        opts.append(w.de)
        return SpStep(word: w, kind: .listen, options: opts.shuffled(), answer: w.de)
    }

    private func makeType(_ w: Word) -> SpStep {
        SpStep(word: w, kind: .type, answer: w.de, prompt: w.pl)
    }

    private func makeCloze(_ w: Word) -> SpStep? {
        let ex = w.ex
        guard ex != w.de, ex.count > w.de.count + 6 else { return nil }
        let escaped = NSRegularExpression.escapedPattern(for: w.de)
        let pattern = "(?<![\\p{L}])" + escaped + "(?![\\p{L}])"
        guard let re = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let ns = ex as NSString
        guard let m = re.firstMatch(in: ex, options: [], range: NSRange(location: 0, length: ns.length)) else { return nil }
        let found = ns.substring(with: m.range)
        let blank = ns.replacingCharacters(in: m.range, with: "_____")
        let upper = found.first?.isUppercase ?? false
        var opts = distractors(w, count: 2, polish: false).map { item -> String in
            guard upper, let first = item.first else { return item }
            return first.uppercased() + item.dropFirst()
        }
        opts.append(found)
        return SpStep(word: w, kind: .cloze, options: opts.shuffled(), answer: found, prompt: blank, hint: w.exPl)
    }
}

// MARK: - Ekran lekcji

struct SpLessonView: View {
    @EnvironmentObject var store: LearningStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("band") private var band = "A1"
    @StateObject private var eng = SpEngine()
    @State private var feedback: SpFeedback? = nil
    @State private var chosen: String? = nil
    @State private var typed = ""
    @State private var askQuit = false
    @FocusState private var typing: Bool

    var body: some View {
        ZStack {
            NightGlow().ignoresSafeArea()
            if eng.finished {
                SpSummary(eng: eng, again: restart, close: { dismiss() })
            } else if let step = eng.current {
                VStack(spacing: 0) {
                    topBar
                    ScrollView {
                        content(step)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 24)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    bottomBar(step)
                }
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if eng.current == nil && !eng.finished {
                eng.start(store: store, level: band)
                if let s = eng.current { prepare(s) }
            }
        }
        .onChange(of: eng.current?.id) { _, _ in
            feedback = nil
            chosen = nil
            typed = ""
            if let s = eng.current { prepare(s) }
        }
        .onDisappear { Talk.stop() }
        .confirmationDialog("Przerwać lekcję?", isPresented: $askQuit, titleVisibility: .visible) {
            Button("Przerwij", role: .destructive) {
                Talk.stop()
                dismiss()
            }
            Button("Wróć", role: .cancel) {}
        } message: {
            Text("Postęp tej lekcji nie zostanie zapisany.")
        }
    }

    private func restart() {
        eng.start(store: store, level: band)
        if let s = eng.current { prepare(s) }
    }

    private func prepare(_ step: SpStep) {
        switch step.kind {
        case .intro, .pick, .listen:
            Talk.de(step.word.de)
        case .type:
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { typing = true }
        case .cloze:
            break
        }
    }

    // MARK: góra

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { askQuit = true } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.text2)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule()
                        .fill(Theme.ok)
                        .frame(width: max(12, geo.size.width * eng.progress))
                        .animation(.easeOut(duration: 0.3), value: eng.progress)
                }
            }
            .frame(height: 12)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: treść

    @ViewBuilder
    private func content(_ step: SpStep) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            tutor(step.title)
            switch step.kind {
            case .intro: introCard(step)
            case .pick: pickBody(step)
            case .listen: listenBody(step)
            case .cloze: clozeBody(step)
            case .type: typeBody(step)
            }
        }
    }

    private func tutor(_ text: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            TutorAvatar(size: 52)
            Text(text)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Theme.card2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            Spacer(minLength: 0)
        }
    }

    private func speakerButton(_ text: String, size: CGFloat) -> some View {
        Button { Talk.de(text) } label: {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: size * 0.42))
                .foregroundStyle(Theme.ok)
                .frame(width: size, height: size)
                .background(Theme.ok.opacity(0.16), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private func introCard(_ step: SpStep) -> some View {
        VStack(spacing: 14) {
            speakerButton(step.word.de, size: 68)
            Text(step.word.de)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(Theme.text)
                .multilineTextAlignment(.center)
            Text(step.word.pl)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Theme.ok)
                .multilineTextAlignment(.center)
            if step.word.ex != step.word.de {
                Divider().overlay(Theme.track)
                Button { Talk.de(step.word.ex) } label: {
                    VStack(spacing: 4) {
                        Text(step.word.ex)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.text)
                        Text(step.word.exPl)
                            .font(.system(size: 15))
                            .foregroundStyle(Theme.text2)
                    }
                    .multilineTextAlignment(.center)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func pickBody(_ step: SpStep) -> some View {
        VStack(spacing: 18) {
            HStack(spacing: 12) {
                speakerButton(step.word.de, size: 46)
                Text(step.word.de)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Theme.text)
                Spacer(minLength: 0)
            }
            options(step)
        }
    }

    private func listenBody(_ step: SpStep) -> some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                speakerButton(step.word.de, size: 84)
                Spacer()
            }
            .padding(.vertical, 8)
            options(step)
        }
    }

    private func clozeBody(_ step: SpStep) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(step.prompt)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(step.hint)
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            options(step)
        }
    }

    private func typeBody(_ step: SpStep) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(step.prompt)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Theme.text)
            TextField("Wpisz po niemiecku", text: $typed)
                .focused($typing)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit { checkTyped(step) }
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.text)
                .padding(16)
                .background(Theme.card2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .disabled(feedback != nil)
            HStack(spacing: 10) {
                ForEach(["ä", "ö", "ü", "ß"], id: \.self) { ch in
                    Button { typed += ch } label: {
                        Text(ch)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Theme.text)
                            .frame(width: 52, height: 44)
                            .background(Theme.card2, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
                Button { checkTyped(step, giveUp: true) } label: {
                    Text("Nie wiem")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text2)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                }
                .buttonStyle(.plain)
                .disabled(feedback != nil)
            }
        }
    }

    private func options(_ step: SpStep) -> some View {
        VStack(spacing: 10) {
            ForEach(step.options, id: \.self) { opt in
                Button { choose(opt, step) } label: {
                    Text(opt)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .padding(.horizontal, 14)
                        .background(fill(opt, step), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(edge(opt, step), lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
                .disabled(feedback != nil)
            }
        }
    }

    private func fill(_ opt: String, _ step: SpStep) -> Color {
        guard feedback != nil else { return Theme.card2 }
        if opt == step.answer { return Theme.ok.opacity(0.28) }
        if opt == chosen { return Theme.bad.opacity(0.28) }
        return Theme.card2.opacity(0.6)
    }

    private func edge(_ opt: String, _ step: SpStep) -> Color {
        guard feedback != nil else { return Color.white.opacity(0.10) }
        if opt == step.answer { return Theme.ok }
        if opt == chosen { return Theme.bad }
        return Color.clear
    }

    // MARK: dół

    @ViewBuilder
    private func bottomBar(_ step: SpStep) -> some View {
        if let f = feedback {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: f.ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 26))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(f.title).font(.system(size: 20, weight: .bold))
                        Text(f.detail).font(.system(size: 16, weight: .medium))
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(f.ok ? Theme.ok : Theme.bad)
                bigButton(f.ok ? "Dalej" : "Rozumiem", color: f.ok ? Theme.ok : Theme.bad) {
                    eng.advance(correct: f.ok)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .background {
                (f.ok ? Theme.ok : Theme.bad).opacity(0.14).ignoresSafeArea(edges: .bottom)
            }
        } else if step.kind == .intro {
            bigButton("Dalej") { eng.advance(correct: true) }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        } else if step.kind == .type {
            bigButton("Sprawdź", enabled: !typed.trimmingCharacters(in: .whitespaces).isEmpty) {
                checkTyped(step)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        } else {
            Color.clear.frame(height: 12)
        }
    }

    private func bigButton(_ title: String, color: Color = Theme.ok, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "10231A"))
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(color.opacity(enabled ? 1 : 0.35), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    // MARK: sprawdzanie

    private func choose(_ opt: String, _ step: SpStep) {
        guard feedback == nil else { return }
        chosen = opt
        let ok = opt == step.answer
        if ok { Haptic.good() } else { Haptic.bad() }
        let detail = step.kind == .cloze ? step.word.ex : "\(step.word.de) — \(step.word.pl)"
        feedback = SpFeedback(ok: ok, title: ok ? "Dobrze!" : "Nie tym razem", detail: detail)
        Talk.de(step.kind == .cloze ? step.word.ex : step.word.de)
    }

    private func checkTyped(_ step: SpStep, giveUp: Bool = false) {
        guard feedback == nil else { return }
        let text = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty && !giveUp { return }
        typing = false
        if giveUp {
            Haptic.bad()
            feedback = SpFeedback(ok: false, title: "Zapamiętaj to", detail: "\(step.word.de) — \(step.word.pl)")
            Talk.de(step.word.de)
            return
        }
        switch eng.judgeTyped(text, step: step) {
        case .exact:
            Haptic.good()
            feedback = SpFeedback(ok: true, title: "Świetnie!", detail: "\(step.word.de) — \(step.word.pl)")
        case .typo:
            Haptic.good()
            feedback = SpFeedback(ok: true, title: "Prawie! Literówka.", detail: "Pisze się: \(step.word.de)")
        case .wrong:
            Haptic.bad()
            feedback = SpFeedback(ok: false, title: "Nie tym razem", detail: "Poprawnie: \(step.word.de)")
        }
        Talk.de(step.word.de)
    }
}

// MARK: - Podsumowanie

struct SpSummary: View {
    @EnvironmentObject var store: LearningStore
    @ObservedObject var eng: SpEngine
    let again: () -> Void
    let close: () -> Void

    private var cleanCount: Int { eng.results.filter { $0.misses == 0 }.count }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    LessonDone(
                        title: "Lekcja zrobiona!",
                        line: "Za pierwszym razem: \(cleanCount) z \(eng.results.count) słówek. Seria: \(Theme.dni(store.streak))."
                    )
                    .padding(.top, 12)
                    ForEach(eng.results) { r in
                        row(r)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            VStack(spacing: 10) {
                Button(action: again) {
                    Text("Kolejna lekcja")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "10231A"))
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(Theme.ok, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                Button(action: close) {
                    Text("Zamknij")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text2)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
    }

    private func row(_ r: SpResult) -> some View {
        HStack(spacing: 12) {
            Image(systemName: r.misses == 0 ? "checkmark.circle.fill" : "arrow.triangle.2.circlepath")
                .font(.system(size: 22))
                .foregroundStyle(r.misses == 0 ? Theme.ok : Theme.sign)
            VStack(alignment: .leading, spacing: 2) {
                Text(r.word.de)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(r.word.pl)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.text2)
                Text(ReviewAlgo.when(store.stats[r.word.de] ?? WordStat()))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.text2)
            }
            Spacer(minLength: 0)
            Button { Talk.de(r.word.de) } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundStyle(Theme.ok)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Ekran startowy

enum SpCover: Int, Identifiable {
    case lesson, plan
    var id: Int { rawValue }
}

struct SpHome: View {
    @EnvironmentObject var store: LearningStore
    @AppStorage("spGoal") private var goal = 10
    @State private var cover: SpCover? = nil

    private var today: Int { store.reviewsToday }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                tutorCard
                startButton
                goalCard
                statsRow
                moreGrid
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .fullScreenCover(item: $cover) { item in
            switch item {
            case .lesson:
                SpLessonView().environmentObject(store)
            case .plan:
                SpPlanCover().environmentObject(store)
            }
        }
    }

    private func slowa(_ n: Int) -> String {
        if n == 1 { return "1 słówko" }
        let m10 = n % 10
        let m100 = n % 100
        if m10 >= 2 && m10 <= 4 && !(m100 >= 12 && m100 <= 14) { return "\(n) słówka" }
        return "\(n) słówek"
    }

    private var message: String {
        let due = store.dueToday
        if today >= goal { return "Cel na dziś zrobiony! Chcesz jeszcze jedną lekcję?" }
        if due > 0 { return "Czeka \(slowa(due)) do powtórki. Zróbmy krótką lekcję, 5 minut." }
        return "Zaczynamy nową porcję słówek. Gotowy?"
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hallo!")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text("5 minut dziennie wystarczy.")
                    .foregroundStyle(Theme.text2)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "flame.fill").foregroundStyle(Theme.sign)
                Text("\(store.streak)")
                    .font(.headline)
                    .foregroundStyle(Theme.text)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Theme.card2, in: Capsule())
        }
    }

    private var tutorCard: some View {
        HStack(alignment: .center, spacing: 14) {
            TutorAvatar(size: 76)
            Text(message)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.text)
                .padding(14)
                .background(Theme.card2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            Spacer(minLength: 0)
        }
    }

    private var startButton: some View {
        Button { cover = .lesson } label: {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                Text("Zacznij lekcję")
            }
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(Color(hex: "10231A"))
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Theme.ok, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var goalCard: some View {
        let ratio = min(1, Double(today) / Double(max(goal, 1)))
        return HStack(spacing: 18) {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: ratio)
                    .stroke(Theme.ok, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(min(today, goal))/\(goal)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.text)
            }
            .frame(width: 84, height: 84)
            VStack(alignment: .leading, spacing: 4) {
                Text("Dzisiejszy cel")
                    .font(.headline)
                    .foregroundStyle(Theme.text)
                Text(today >= goal ? "Zrobione. Seria żyje." : "Jedna lekcja to około 6 ćwiczeń.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.text2)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            stat("Opanowane", store.masteredCount, Theme.ok)
            stat("W nauce", store.learningCount, Theme.sign)
            stat("Do powtórki", store.dueToday, Theme.bad)
        }
    }

    private func stat(_ title: String, _ value: Int, _ tint: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.text2)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var moreGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Więcej ćwiczeń")
                .font(.headline)
                .foregroundStyle(Theme.text2)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                tile("Rozmowa z AI", "bubble.left.and.bubble.right.fill") { Go.tab(3) }
                tile("Słuchanie", "headphones") { Go.tab(2) }
                tile("Teksty i historie", "book.closed.fill") { Go.tab(12) }
                tile("Wszystkie ćwiczenia", "square.grid.2x2.fill") { Go.tab(1) }
                tile("Dawny plan dnia", "list.bullet.rectangle") { cover = .plan }
            }
        }
    }

    private func tile(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.ok)
                    .frame(width: 26)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct SpPlanCover: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            NightGlow().ignoresSafeArea()
            TodayView()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(Theme.text2)
                    .padding(16)
            }
            .buttonStyle(.plain)
        }
    }
}
