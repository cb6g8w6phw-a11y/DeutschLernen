import Testing
@testable import DeutschLernen

struct CourseRuleTests {
    @Test func recognitionDoesNotMaster() {
        #expect(CourseRule.mastered(write: false, speak: false) == false)
        #expect(CourseRule.mastered(write: true, speak: false) == false)
        #expect(CourseRule.mastered(write: false, speak: true) == false)
    }

    @Test func writeAndSpeakMaster() {
        #expect(CourseRule.mastered(write: true, speak: true))
    }

    @Test func laterLessonStaysLocked() {
        #expect(CourseRule.unlocked(index: 0, previousDone: false))
        #expect(CourseRule.unlocked(index: 1, previousDone: false) == false)
        #expect(CourseRule.unlocked(index: 1, previousDone: true))
    }

    @Test func courseHasChapters() {
        let ids = CourseBank.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(ids.count >= 35)
        #expect(CourseBank.all.contains { $0.chapter == "A1" })
        #expect(CourseBank.all.contains { $0.chapter == "A2" })
        #expect(ids.contains("jestem"))
        #expect(ids.contains("sam"))
    }

    @Test func sameMistakeSharesACause() {
        #expect(FaultScan.kind(said: "Ich komme spater weil der Bus hat Verspatung", expected: "Ich komme später, weil der Bus Verspätung hat") == "zdanie")
        #expect(FaultScan.kind(said: "Ich sehe der Schlussel", expected: "Ich sehe den Schlüssel") == "przypadek")
        #expect(FaultScan.kind(said: "Ich sehe den Schlüssel", expected: "Ich sehe den Schlüssel") == nil)
    }
}
