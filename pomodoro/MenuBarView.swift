import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var vm: PomodoroViewModel

    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(vm.phase.title).font(.headline)
                    Text("Completed: \(vm.completedPomodoros)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(.plain)
                .help("Settings")
            }

            VStack(spacing: 10) {
                ZStack {
                    ProgressRing(progress: progress)
                        .frame(width: 160, height: 160)

                    Text(format(vm.secondsLeft))
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }

                Text(vm.isRunning ? "Running" : "Paused")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            HStack(spacing: 10) {
                Button {
                    vm.isRunning ? vm.pause() : vm.start()
                } label: {
                    Label(vm.isRunning ? "Pause" : "Start",
                          systemImage: vm.isRunning ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    vm.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)

                Button {
                    vm.skip()
                } label: {
                    Label("Skip", systemImage: "forward.fill")
                }
                .buttonStyle(.bordered)
            }

            Picker("Phase", selection: Binding(
                get: { vm.phase },
                set: { vm.setPhase($0) }
            )) {
                Text("Focus").tag(PomodoroPhase.focus)
                Text("Short").tag(PomodoroPhase.shortBreak)
                Text("Long").tag(PomodoroPhase.longBreak)
            }
            .pickerStyle(.segmented)
        }
        .padding(14)
        .frame(width: 320)
        .sheet(isPresented: $showSettings) {
            PomodoroSettingsView()
        }
    }

    private var progress: Double {
        let total = max(1, vm.totalSecondsForPhase)
        return 1.0 - (Double(vm.secondsLeft) / Double(total))
    }

    private func format(_ s: Int) -> String {
        String(format: "%02d:%02d", s/60, s%60)
    }
}

struct ProgressRing: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle().stroke(.quaternary, lineWidth: 10)
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}
