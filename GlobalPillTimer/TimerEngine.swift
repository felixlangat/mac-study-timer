//
//  TimerEngine.swift
//  GlobalPillTimer
//

import Foundation
import Observation

@MainActor
@Observable
final class TimerEngine {
    enum Mode: String, CaseIterable, Identifiable {
        case timer = "Timer"
        case clock = "Clock"

        var id: Self { self }
    }

    static let presetMinutes: [Int] = [5, 15, 25]

    var mode: Mode = .timer
    var isRunning: Bool = false
    var isReduced: Bool = false
    var isPinnedGlobally: Bool = true

    var customMinutes: Int = 25
    var customSeconds: Int = 0
    var focusNote: String = ""

    let soundManager: SoundManager

    private(set) var totalDuration: TimeInterval = 25 * 60
    private(set) var remainingTime: TimeInterval = 25 * 60
    private(set) var endDate: Date?
    private(set) var currentDate: Date = .now

    private var pausedRemainingTime: TimeInterval = 25 * 60

    @ObservationIgnored
    private var tickTimer: Timer?

    private static let clockFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    init(soundManager: SoundManager? = nil) {
        self.soundManager = soundManager ?? SoundManager()
        startTickLoop()
    }

    var activePresetMinutes: Int? {
        let totalSeconds = Int(totalDuration.rounded())
        guard totalSeconds % 60 == 0 else { return nil }
        let minutes = totalSeconds / 60
        return Self.presetMinutes.contains(minutes) ? minutes : nil
    }

    var isFinished: Bool {
        !isRunning && remainingTime <= 0
    }

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return min(1, max(0, remainingTime / totalDuration))
    }

    var formattedTimer: String {
        let displaySeconds: Int
        if remainingTime <= 0 {
            displaySeconds = 0
        } else if isRunning {
            displaySeconds = Int(ceil(remainingTime))
        } else {
            displaySeconds = Int(remainingTime.rounded())
        }

        let hours = displaySeconds / 3600
        let minutes = (displaySeconds % 3600) / 60
        let seconds = displaySeconds % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedClock: String {
        Self.clockFormatter.string(from: currentDate)
    }

    var activeDisplayText: String {
        switch mode {
        case .timer:
            formattedTimer
        case .clock:
            formattedClock
        }
    }

    func start() {
        if remainingTime <= 0 {
            pausedRemainingTime = totalDuration
            remainingTime = totalDuration
        }

        let target = Date.now.addingTimeInterval(pausedRemainingTime)
        endDate = target
        isRunning = true
        soundManager.playStart()
        tick()
    }

    func pause() {
        guard isRunning else { return }
        let left = max(0, (endDate ?? .now).timeIntervalSince(Date.now))
        pausedRemainingTime = left
        remainingTime = left
        endDate = nil
        isRunning = false
    }

    func toggleRunning() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func reset() {
        isRunning = false
        endDate = nil
        pausedRemainingTime = totalDuration
        remainingTime = totalDuration
    }

    func selectPreset(minutes: Int) {
        applyDuration(minutes: minutes, seconds: 0)
    }

    func applyCustomDuration() {
        applyDuration(minutes: customMinutes, seconds: customSeconds)
    }

    func applyDuration(minutes: Int, seconds: Int) {
        let clampedMinutes = min(max(minutes, 0), 999)
        let clampedSeconds = min(max(seconds, 0), 59)
        let totalSeconds = max(1, clampedMinutes * 60 + clampedSeconds)

        customMinutes = totalSeconds / 60
        customSeconds = totalSeconds % 60

        totalDuration = TimeInterval(totalSeconds)
        isRunning = false
        endDate = nil
        pausedRemainingTime = totalDuration
        remainingTime = totalDuration
    }

    func tick() {
        let now = Date.now
        currentDate = now

        guard isRunning, let targetEndDate = endDate else { return }

        let left = targetEndDate.timeIntervalSince(now)
        if left <= 0 {
            remainingTime = 0
            pausedRemainingTime = 0
            endDate = nil
            isRunning = false
            soundManager.playCompletion()
        } else {
            remainingTime = left
        }
    }

    private func startTickLoop() {
        tickTimer?.invalidate()
        let timer = Timer(timeInterval: 0.15, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        tickTimer = timer
    }
}
