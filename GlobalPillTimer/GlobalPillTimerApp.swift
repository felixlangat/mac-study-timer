//
//  GlobalPillTimerApp.swift
//  GlobalPillTimer
//
//  Created by Felix on 10/12/2026.
//

import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let engine = TimerEngine()
    private(set) var panelController: FloatingPanelController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = FloatingPanelController(engine: engine)
        panelController = controller
        controller.show()
    }
}

@main
struct GlobalPillTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("GlobalPillTimer", systemImage: "timer") {
            Button("Show Floating Pill") {
                appDelegate.panelController?.show()
            }

            Button("Center Pill on Screen") {
                appDelegate.panelController?.centerOnActiveScreen()
            }

            Divider()

            Button(appDelegate.engine.isReduced ? "Expand Pill" : "Reduce to Mini-Pill") {
                appDelegate.engine.isReduced.toggle()
            }

            Button(appDelegate.engine.isPinnedGlobally ? "Unpin Floating Level" : "Pin Globally Above Windows") {
                appDelegate.engine.isPinnedGlobally.toggle()
            }

            Button(appDelegate.engine.soundManager.isSoundEnabled ? "Mute Sounds" : "Enable Sounds") {
                appDelegate.engine.soundManager.isSoundEnabled.toggle()
            }

            Divider()

            Button("Quit GlobalPillTimer") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
