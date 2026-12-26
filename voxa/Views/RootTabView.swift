import SwiftUI

struct RootTabView: View {
    private let voxaAccent = Color(red: 0.784, green: 0.902, blue: 0.118)

    var body: some View {
        TabView {
            Tab("Alarm", systemImage: "alarm.fill") {
                AlarmDashboardView()
            }
            Tab("Stopwatch", systemImage: "stopwatch.fill") {
                Text("Stopwatch (Canvas Dial Next)")
                    .foregroundStyle(.secondary)
            }
            Tab("Timer", systemImage: "timer") {
                Text("Timer (AlarmKit Countdown Next)")
                    .foregroundStyle(.secondary)
            }
            Tab("Soothe", systemImage: "headphones") {
                Text("Soothe (AVAudioEngine Next)")
                    .foregroundStyle(.secondary)
            }
            Tab("Stats", systemImage: "chart.bar.fill") {
                Text("Discipline Stats Next")
                    .foregroundStyle(.secondary)
            }
        }
        .tint(voxaAccent)
    }
}