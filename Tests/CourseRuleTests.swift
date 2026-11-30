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
}
