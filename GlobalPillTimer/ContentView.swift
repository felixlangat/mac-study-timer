//
//  ContentView.swift
//  GlobalPillTimer
//
//  Created by Felix on 10/12/2026.
//

import SwiftUI

struct ContentView: View {
    @Bindable var engine: TimerEngine

    @State private var isHoveringReduced = false
    @State private var minutesText: String = "25"
    @State private var secondsText: String = "00"

    var body: some View {
        Group {
            if engine.isReduced {
                reducedPillView
            } else {
                expandedCardView
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear {
            syncCustomInputFields()
        }
        .onChange(of: engine.totalDuration) {
            syncCustomInputFields()
        }
        .onChange(of: engine.isReduced) { _, reduced in
            if !reduced {
                isHoveringReduced = false
            }
        }
    }

    // MARK: - Expanded Card

    private var expandedCardView: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

        return VStack(spacing: 12) {
            headerBar

            if engine.mode == .timer {
                timerBody
            } else {
                clockBody
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            AuroraWaveBackground(
                shape: shape,
                theme: activeAuroraTheme,
                isFinishedAlert: isTimerFinished
            )
        )
        .clipShape(shape)
    }

    private var headerBar: some View {
        HStack(spacing: 6) {
            modeSwitcher

            Spacer(minLength: 4)

            Button {
                engine.soundManager.isSoundEnabled.toggle()
            } label: {
                Image(systemName: engine.soundManager.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(engine.soundManager.isSoundEnabled ? Color.primary.opacity(0.9) : Color.secondary)
                    .frame(width: 26, height: 26)
                    .background(
                        Circle()
                            .fill(engine.soundManager.isSoundEnabled ? Color.white.opacity(0.11) : Color.white.opacity(0.06))
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(engine.soundManager.isSoundEnabled ? "Sound alerts enabled" : "Sound alerts muted")

            Button {
                engine.isPinnedGlobally.toggle()
            } label: {
                Image(systemName: engine.isPinnedGlobally ? "pin.fill" : "pin.slash")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(engine.isPinnedGlobally ? Color.accentColor : Color.secondary)
                    .frame(width: 26, height: 26)
                    .background(
                        Circle()
                            .fill(engine.isPinnedGlobally ? Color.accentColor.opacity(0.20) : Color.white.opacity(0.06))
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(engine.isPinnedGlobally ? "Pinned above all spaces" : "Unpinned (normal window level)")

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    engine.isReduced = true
                }
            } label: {
                Image(systemName: "arrow.down.right.and.arrow.up.left")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color.white.opacity(0.08)))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Reduce to mini-pill")
        }
    }

    private var modeSwitcher: some View {
        HStack(spacing: 2) {
            ForEach(TimerEngine.Mode.allCases) { mode in
                let isSelected = engine.mode == mode
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        engine.mode = mode
                    }
                } label: {
                    Text(mode.rawValue)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.white : Color.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.white.opacity(0.16) : Color.clear)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(Capsule().fill(Color.white.opacity(0.07)))
    }

    private var timerBody: some View {
        VStack(spacing: 10) {
            VStack(spacing: 6) {
                Text(engine.formattedTimer)
                    .font(.system(size: 40, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(engine.isFinished ? Color.orange : Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.12))
                        Capsule()
                            .fill(engine.isFinished ? Color.orange : Color.accentColor)
                            .frame(width: max(0, proxy.size.width * engine.progress))
                            .shadow(color: (engine.isFinished ? Color.orange : Color.accentColor).opacity(0.5), radius: 4)
                    }
                }
                .frame(height: 3.5)
            }

            focusNoteField

            HStack(spacing: 6) {
                ForEach(TimerEngine.presetMinutes, id: \.self) { minutes in
                    let isActive = engine.activePresetMinutes == minutes
                    Button {
                        engine.selectPreset(minutes: minutes)
                    } label: {
                        Text("\(minutes)m")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(isActive ? Color.accentColor : Color.secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(isActive ? Color.accentColor.opacity(0.20) : Color.white.opacity(0.07))
                            )
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 4)

                customDurationControl
            }

            HStack(spacing: 8) {
                Button {
                    engine.toggleRunning()
                } label: {
                    Label(
                        engine.isRunning ? "Pause" : (engine.isFinished ? "Restart" : "Start"),
                        systemImage: engine.isRunning ? "pause.fill" : "play.fill"
                    )
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7.5)
                    .background(
                        Capsule()
                            .fill(engine.isRunning ? Color.orange : Color.accentColor)
                    )
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    engine.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7.5)
                        .background(Capsule().fill(Color.white.opacity(0.11)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var focusNoteField: some View {
        HStack(spacing: 7) {
            Image(systemName: "scope")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(engine.focusNote.isEmpty ? Color.secondary : Color.accentColor)

            TextField("Working on...", text: $engine.focusNote)
                .textFieldStyle(.plain)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)

            if !engine.focusNote.isEmpty {
                Button {
                    engine.focusNote = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Clear focus note")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.07))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var customDurationControl: some View {
        HStack(spacing: 3) {
            TextField("MM", text: $minutesText)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .monospacedDigit()
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .frame(width: 26, height: 22)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white.opacity(0.08)))
                .onSubmit { applyCustomFields() }

            Text(":")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)

            TextField("SS", text: $secondsText)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .monospacedDigit()
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .frame(width: 26, height: 22)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white.opacity(0.08)))
                .onSubmit { applyCustomFields() }

            Button {
                applyCustomFields()
            } label: {
                Text("Set")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 6)
                    .frame(height: 22)
                    .background(Capsule().fill(Color.white.opacity(0.11)))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("Apply custom minutes and seconds")
        }
    }

    private var clockBody: some View {
        VStack(spacing: 8) {
            Spacer(minLength: 0)

            Text(engine.formattedClock)
                .font(.system(size: 42, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(engine.currentDate.formatted(date: .abbreviated, time: .omitted))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)

            if !engine.focusNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Label(engine.focusNote, systemImage: "scope")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.white.opacity(0.08)))
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Reduced Mini-Pill

    private var reducedPillView: some View {
        let shape = Capsule()
        let isTimerAlert = engine.mode == .timer && engine.isFinished

        return ZStack {
            HStack(spacing: 7) {
                if engine.mode == .timer {
                    miniProgressRing
                } else {
                    Circle()
                        .fill(Color.cyan.opacity(0.9))
                        .frame(width: 6, height: 6)
                        .shadow(color: Color.cyan.opacity(0.6), radius: 3)
                }

                Text(engine.activeDisplayText)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(isTimerAlert ? Color.orange : Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .opacity(isHoveringReduced ? 0.16 : 1)

            if isHoveringReduced {
                HStack(spacing: 10) {
                    if engine.mode == .timer {
                        Button {
                            engine.toggleRunning()
                        } label: {
                            Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color.white.opacity(0.16)))
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(engine.isRunning ? "Pause" : "Resume")
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            engine.isReduced = false
                        }
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Color.white.opacity(0.16)))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("Expand pill")
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            AuroraWaveBackground(
                shape: shape,
                theme: activeAuroraTheme,
                isFinishedAlert: isTimerAlert
            )
        )
        .overlay(
            shape
                .strokeBorder(miniPillAccentColor.opacity(isTimerAlert ? 0.45 : 0.24), lineWidth: 2)
                .blur(radius: 3)
                .allowsHitTesting(false)
        )
        .clipShape(shape)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.14)) {
                isHoveringReduced = hovering
            }
        }
        .help(reducedTooltip)
    }

    private var miniProgressRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: 2.2)

            Circle()
                .trim(from: 0, to: engine.progress)
                .stroke(
                    miniPillAccentColor,
                    style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.15), value: engine.progress)

            Circle()
                .fill(statusDotColor)
                .frame(width: 4.5, height: 4.5)
        }
        .frame(width: 15, height: 15)
        .shadow(color: miniPillAccentColor.opacity(0.45), radius: 3)
    }

    private var miniPillAccentColor: Color {
        if engine.mode == .clock {
            return .cyan
        }
        if engine.isFinished {
            return .orange
        }
        return engine.isRunning ? .accentColor : .white.opacity(0.55)
    }

    private var statusDotColor: Color {
        if engine.isFinished {
            return .orange
        }
        return engine.isRunning ? .green : .white.opacity(0.55)
    }

    private var reducedTooltip: String {
        let note = engine.focusNote.trimmingCharacters(in: .whitespacesAndNewlines)
        if note.isEmpty {
            return engine.activeDisplayText
        }
        return "\(note) — \(engine.activeDisplayText)"
    }

    // MARK: - Theme & Helpers

    private var activeAuroraTheme: AuroraTheme {
        guard engine.mode == .timer else {
            return .arctic
        }
        if engine.isFinished || (engine.isRunning && engine.remainingTime <= 10) {
            return .crimsonStorm
        }
        if engine.isRunning {
            return .solar
        }
        return .arctic
    }

    private var isTimerFinished: Bool {
        engine.mode == .timer && engine.isFinished
    }

    private func syncCustomInputFields() {
        minutesText = String(engine.customMinutes)
        secondsText = String(format: "%02d", engine.customSeconds)
    }

    private func applyCustomFields() {
        let minutes = Int(minutesText.filter(\.isNumber)) ?? 0
        let seconds = Int(secondsText.filter(\.isNumber)) ?? 0
        engine.applyDuration(minutes: minutes, seconds: seconds)
        syncCustomInputFields()
    }
}

#Preview {
    ContentView(engine: TimerEngine())
        .frame(width: 320, height: 284)
}
