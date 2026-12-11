//
//  FloatingPanelController.swift
//  GlobalPillTimer
//

import AppKit
import Observation
import QuartzCore
import SwiftUI

final class FloatingPillPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class FloatingPanelController {
    static let expandedSize = NSSize(width: 320, height: 284)
    static let reducedSize = NSSize(width: 128, height: 36)

    let engine: TimerEngine
    let panel: FloatingPillPanel

    private let hostingView: NSHostingView<AnyView>

    init(engine: TimerEngine) {
        self.engine = engine

        let initialSize = engine.isReduced ? Self.reducedSize : Self.expandedSize
        let initialRect = NSRect(origin: .zero, size: initialSize)

        let panel = FloatingPillPanel(
            contentRect: initialRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.animationBehavior = .none

        let rootView = ContentView(engine: engine)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        let hostingView = NSHostingView(rootView: AnyView(rootView))
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        hostingView.autoresizingMask = [.width, .height]

        panel.contentView = hostingView

        self.panel = panel
        self.hostingView = hostingView

        applyPinBehavior(pinned: engine.isPinnedGlobally)
        positionInitially()
        observeEngineChanges()
    }

    func show() {
        panel.orderFrontRegardless()
    }

    func centerOnActiveScreen() {
        let screenFrame = (panel.screen ?? NSScreen.main)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)
        let size = engine.isReduced ? Self.reducedSize : Self.expandedSize
        let origin = NSPoint(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.maxY - size.height - 24
        )
        panel.setFrame(clampedFrame(NSRect(origin: origin, size: size), in: screenFrame), display: true)
        panel.invalidateShadow()
        panel.orderFrontRegardless()
    }

    private func positionInitially() {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)
        let size = engine.isReduced ? Self.reducedSize : Self.expandedSize
        let origin = NSPoint(
            x: screenFrame.maxX - size.width - 24,
            y: screenFrame.maxY - size.height - 24
        )
        panel.setFrame(clampedFrame(NSRect(origin: origin, size: size), in: screenFrame), display: true)
    }

    private func observeEngineChanges() {
        withObservationTracking {
            _ = engine.isReduced
            _ = engine.isPinnedGlobally
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.syncWithEngine()
                self.observeEngineChanges()
            }
        }
    }

    private func syncWithEngine() {
        applyPinBehavior(pinned: engine.isPinnedGlobally)
        resizePanel(reduced: engine.isReduced, animated: true)
    }

    private func applyPinBehavior(pinned: Bool) {
        if pinned {
            panel.level = .floating
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        } else {
            panel.level = .normal
            panel.collectionBehavior = [.moveToActiveSpace]
        }
    }

    private func resizePanel(reduced: Bool, animated: Bool) {
        let targetSize = reduced ? Self.reducedSize : Self.expandedSize
        let currentFrame = panel.frame
        guard currentFrame.size != targetSize else { return }

        // Keep the top-center anchored so expanding/reducing feels natural.
        let rawOrigin = NSPoint(
            x: currentFrame.midX - targetSize.width / 2,
            y: currentFrame.maxY - targetSize.height
        )

        let screenFrame = (panel.screen ?? NSScreen.main)?.visibleFrame
        let targetFrame = clampedFrame(NSRect(origin: rawOrigin, size: targetSize), in: screenFrame)

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.22
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                panel.animator().setFrame(targetFrame, display: true)
            } completionHandler: { [weak self] in
                Task { @MainActor [weak self] in
                    self?.panel.invalidateShadow()
                }
            }
        } else {
            panel.setFrame(targetFrame, display: true)
            panel.invalidateShadow()
        }
    }

    private func clampedFrame(_ frame: NSRect, in visibleFrame: NSRect?) -> NSRect {
        guard let visibleFrame else { return frame }
        var clamped = frame
        clamped.origin.x = min(max(clamped.origin.x, visibleFrame.minX + 8), visibleFrame.maxX - clamped.width - 8)
        clamped.origin.y = min(max(clamped.origin.y, visibleFrame.minY + 8), visibleFrame.maxY - clamped.height - 8)
        return clamped
    }
}
