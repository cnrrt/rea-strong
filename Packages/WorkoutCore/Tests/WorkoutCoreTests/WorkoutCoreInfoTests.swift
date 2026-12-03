import Testing
import WorkoutCore

@Test func versionHasMajorMinorPatch() {
    let parts = WorkoutCoreInfo.version.split(separator: ".")
    #expect(parts.count == 3)
    #expect(parts.allSatisfy { Int($0) != nil })
}
