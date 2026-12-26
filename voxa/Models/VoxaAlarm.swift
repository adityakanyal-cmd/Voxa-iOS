import AlarmKit
import Foundation

nonisolated struct VoxaAlarmMetadata: AlarmMetadata {
    let label: String
    let wakeUpPhrase: String
}

struct VoxaAlarmItem: Identifiable, Codable, Hashable {
    let id: UUID
    var hour: Int
    var minute: Int
    var label: String
    var wakeUpPhrase: String
    var isEnabled: Bool
    var repeatWeekdays: [Int] // 1 = Sun ... 7 = Sat; empty = one-time

    var formattedTime: String {
        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        let date = Calendar.current.date(from: comps) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }

    var alarmKitWeekdays: [Locale.Weekday] {
        repeatWeekdays.compactMap { day in
            switch day {
            case 1: .sunday
            case 2: .monday
            case 3: .tuesday
            case 4: .wednesday
            case 5: .thursday
            case 6: .friday
            case 7: .saturday
            default: nil
            }
        }
    }
}