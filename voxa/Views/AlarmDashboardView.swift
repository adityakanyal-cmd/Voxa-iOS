import SwiftUI

struct AlarmDashboardView: View {
    @State private var manager = VoxaAlarmManager.shared
    @State private var showingAddSheet = false
    @State private var selectedTime = Date()
    @State private var labelText = "Morning Wake Up"
    @State private var phraseText = "I am awake and ready"

    var body: some View {
        NavigationStack {
            List {
                if let error = manager.lastError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                if manager.alarms.isEmpty {
                    ContentUnavailableView(
                        "No Alarms Yet",
                        systemImage: "alarm",
                        description: Text("Tap + to schedule a voice-locked alarm.")
                    )
                } else {
                    ForEach(manager.alarms) { alarm in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(alarm.formattedTime)
                                    .font(.title.bold().monospacedDigit())
                                Text(alarm.label)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle(
                                "",
                                isOn: Binding(
                                    get: { alarm.isEnabled },
                                    set: { newValue in
                                        Task { await manager.toggle(alarm, enabled: newValue) }
                                    }
                                )
                            )
                            .labelsHidden()
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            let item = manager.alarms[idx]
                            Task { await manager.delete(item) }
                        }
                    }
                }
            }
            .navigationTitle("Voxa")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                _ = await manager.requestPermission()
            }
            .sheet(isPresented: $showingAddSheet) {
                NavigationStack {
                    Form {
                        DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                        TextField("Label", text: $labelText)
                        TextField("Wake-Up Phrase", text: $phraseText)
                    }
                    .navigationTitle("New Alarm")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showingAddSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                let comps = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
                                Task {
                                    await manager.addAndSchedule(
                                        hour: comps.hour ?? 7,
                                        minute: comps.minute ?? 0,
                                        label: labelText,
                                        phrase: phraseText,
                                        weekdays: []
                                    )
                                    showingAddSheet = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}