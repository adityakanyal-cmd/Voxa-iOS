import AlarmKit
import AppIntents
import Foundation
import Observation
import AlarmKit
import AppIntents
import Foundation

struct OpenVoiceChallengeIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Speak Wake-Up Phrase"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Alarm ID")
    var alarmID: String

    init() {
        self.alarmID = ""
    }

    init(alarmID: UUID) {
        self.alarmID = alarmID.uuidString
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        if let uuid = UUID(uuidString: alarmID) {
            VoxaRouter.shared.activeRingingAlarmID = uuid
        }
        return .result()
    }
}

@MainActor
@Observable
final class VoxaRouter {
    static let shared = VoxaRouter()
    var activeRingingAlarmID: UUID?
}