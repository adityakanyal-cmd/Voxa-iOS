import SwiftUI

@main
struct VoxaApp: App {
    @State private var router = VoxaRouter.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(.dark)
                .fullScreenCover(
                    isPresented: Binding(
                        get: { router.activeRingingAlarmID != nil },
                        set: { if !$0 { router.activeRingingAlarmID = nil } }
                    )
                ) {
                    if let alarmID = router.activeRingingAlarmID {
                        VoiceChallengeView(alarmID: alarmID)
                    }
                }
        }
    }
}