import SwiftUI

struct VoiceChallengeView: View {
    let alarmID: UUID
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(Color(red: 0.784, green: 0.902, blue: 0.118))

            Text("Speak Your Wake-Up Phrase")
                .font(.title2.bold())

            Text("Speech recognition hooks in here next.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("Verify & Stop Alarm") {
                Task {
                    await VoxaAlarmManager.shared.stopRinging(id: alarmID)
                    dismiss()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.784, green: 0.902, blue: 0.118))
            .foregroundStyle(.black)
        }
        .padding(32)
    }
}