@preconcurrency import AlarmKit
import SwiftUI

@MainActor
@Observable
final class VoxaAlarmManager {
    static let shared = VoxaAlarmManager()

    private let systemManager = AlarmManager.shared
    private let storageKey = "voxa_saved_alarms_v1"

    var alarms: [VoxaAlarmItem] = []
    var systemAlarmIDs: Set<UUID> = []
    var authState: AlarmManager.AuthorizationState = .notDetermined
    var lastError: String?

    private init() {
        loadSavedAlarms()
        authState = systemManager.authorizationState
        observeSystemUpdates()
    }

    func requestPermission() async -> Bool {
        authState = systemManager.authorizationState
        switch authState {
        case .authorized:
            return true
        case .notDetermined:
            do {
                authState = try await systemManager.requestAuthorization()
                return authState == .authorized
            } catch {
                lastError = error.localizedDescription
                return false
            }
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    func addAndSchedule(hour: Int, minute: Int, label: String, phrase: String, weekdays: [Int]) async {
        let item = VoxaAlarmItem(
            id: UUID(),
            hour: hour,
            minute: minute,
            label: label.isEmpty ? "Wake Up" : label,
            wakeUpPhrase: phrase.isEmpty ? "I am awake" : phrase,
            isEnabled: true,
            repeatWeekdays: weekdays
        )
        alarms.append(item)
        saveAlarms()
        await scheduleWithAlarmKit(item)
    }

    func toggle(_ item: VoxaAlarmItem, enabled: Bool) async {
        guard let idx = alarms.firstIndex(where: { $0.id == item.id }) else { return }
        alarms[idx].isEnabled = enabled
        saveAlarms()

        if enabled {
            await scheduleWithAlarmKit(alarms[idx])
        } else {
            await cancel(id: item.id)
        }
    }

    func delete(_ item: VoxaAlarmItem) async {
        await cancel(id: item.id)
        alarms.removeAll { $0.id == item.id }
        saveAlarms()
    }

    func stopRinging(id: UUID) async {
        do {
            try systemManager.stop(id: id)
        } catch {
            try? systemManager.cancel(id: id)
        }
    }

    private func scheduleWithAlarmKit(_ item: VoxaAlarmItem) async {
        guard await requestPermission() else {
            lastError = "Alarm permission is disabled in Settings."
            return
        }

        let time = Alarm.Schedule.Relative.Time(hour: item.hour, minute: item.minute)
        let recurrence: Alarm.Schedule.Relative.Recurrence =
            item.alarmKitWeekdays.isEmpty ? .never : .weekly(item.alarmKitWeekdays)
        let schedule = Alarm.Schedule.relative(.init(time: time, repeats: recurrence))

        let lime = Color(red: 0.784, green: 0.902, blue: 0.118) // #C8E61E

        let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: item.label),
            stopButton: AlarmButton(
                text: "Dismiss",
                textColor: .black,
                systemImageName: "xmark"
            ),
            secondaryButton: AlarmButton(
                text: "Speak Phrase",
                textColor: .black,
                systemImageName: "mic.fill"
            ),
            secondaryButtonBehavior: .custom
        )

        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: VoxaAlarmMetadata(label: item.label, wakeUpPhrase: item.wakeUpPhrase),
            tintColor: lime
        )

        let config = AlarmManager.AlarmConfiguration.alarm(
            schedule: schedule,
            attributes: attributes,
            secondaryIntent: OpenVoiceChallengeIntent(alarmID: item.id),
            sound: .default
        )

        do {
            _ = try await systemManager.schedule(id: item.id, configuration: config)
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func cancel(id: UUID) async {
        do {
            try systemManager.cancel(id: id)
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func observeSystemUpdates() {
        Task {
            for await activeAlarms in systemManager.alarmUpdates {
                systemAlarmIDs = Set(activeAlarms.map(\.id))
            }
        }
    }

    private func saveAlarms() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadSavedAlarms() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([VoxaAlarmItem].self, from: data) else {
            return
        }
        alarms = decoded
    }
}