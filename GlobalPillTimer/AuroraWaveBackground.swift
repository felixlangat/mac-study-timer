//
//  AuroraWaveBackground.swift
//  GlobalPillTimer
//

import Foundation
import SwiftUI

enum AuroraTheme: Equatable {
    case arctic
    case solar
    case crimsonStorm

    var speed: Double {
        switch self {
        case .arctic:
            0.42
        case .solar:
            0.90
        case .crimsonStorm:
            1.25
        }
    }

    static let midnightBase = Color(red: 5.0 / 255.0, green: 9.0 / 255.0, blue: 20.0 / 255.0)

    var meshColors: [Color] {
        switch self {
        case .arctic:
            [
                Self.midnightBase,
                Color(red: 0.04, green: 0.14, blue: 0.26),
                Color(red: 0.09, green: 0.08, blue: 0.24),

                Color(red: 0.03, green: 0.22, blue: 0.28),
                Color(red: 0.04, green: 0.34, blue: 0.36),
                Color(red: 0.16, green: 0.12, blue: 0.34),

                Self.midnightBase,
                Color(red: 0.03, green: 0.16, blue: 0.20),
                Self.midnightBase
            ]
        case .solar:
            [
                Self.midnightBase,
                Color(red: 0.05, green: 0.22, blue: 0.38),
                Color(red: 0.24, green: 0.10, blue: 0.42),

                Color(red: 0.04, green: 0.34, blue: 0.36),
                Color(red: 0.08, green: 0.40, blue: 0.46),
                Color(red: 0.34, green: 0.10, blue: 0.44),

                Color(red: 0.05, green: 0.10, blue: 0.26),
                Color(red: 0.12, green: 0.18, blue: 0.44),
                Self.midnightBase
            ]
        case .crimsonStorm:
            [
                Color(red: 0.14, green: 0.04, blue: 0.08),
                Color(red: 0.42, green: 0.14, blue: 0.10),
                Color(red: 0.34, green: 0.05, blue: 0.16),

                Color(red: 0.46, green: 0.18, blue: 0.10),
                Color(red: 0.54, green: 0.16, blue: 0.18),
                Color(red: 0.44, green: 0.06, blue: 0.20),

                Color(red: 0.10, green: 0.03, blue: 0.08),
                Color(red: 0.32, green: 0.08, blue: 0.14),
                Color(red: 0.12, green: 0.04, blue: 0.09)
            ]
        }
    }

    var primaryCurtainColors: [Color] {
        switch self {
        case .arctic:
            [
                Color(red: 0.063, green: 0.725, blue: 0.506).opacity(0.68), // #10B981
                Color(red: 0.024, green: 0.714, blue: 0.831).opacity(0.55)  // #06B6D4
            ]
        case .solar:
            [
                Color(red: 0.06, green: 0.92, blue: 0.64).opacity(0.70),
                Color(red: 0.04, green: 0.78, blue: 0.86).opacity(0.62)
            ]
        case .crimsonStorm:
            [
                Color(red: 0.96, green: 0.62, blue: 0.09).opacity(0.68),
                Color(red: 0.98, green: 0.42, blue: 0.48).opacity(0.62)
            ]
        }
    }

    var secondaryCurtainColors: [Color] {
        switch self {
        case .arctic:
            [
                Color(red: 0.024, green: 0.714, blue: 0.831).opacity(0.50), // #06B6D4
                Color(red: 0.545, green: 0.361, blue: 0.965).opacity(0.55)  // #8B5CF6
            ]
        case .solar:
            [
                Color(red: 0.85, green: 0.27, blue: 0.94).opacity(0.58),
                Color(red: 0.31, green: 0.27, blue: 0.90).opacity(0.60)
            ]
        case .crimsonStorm:
            [
                Color(red: 0.98, green: 0.45, blue: 0.16).opacity(0.58),
                Color(red: 0.88, green: 0.11, blue: 0.32).opacity(0.66)
            ]
        }
    }

    var shimmerRibbonColors: [Color] {
        switch self {
        case .arctic:
            [
                Color(red: 0.063, green: 0.725, blue: 0.506).opacity(0.45),
                Color(red: 0.545, green: 0.361, blue: 0.965).opacity(0.42)
            ]
        case .solar:
            [
                Color(red: 0.06, green: 0.96, blue: 0.72).opacity(0.48),
                Color(red: 0.85, green: 0.27, blue: 0.94).opacity(0.46)
            ]
        case .crimsonStorm:
            [
                Color(red: 0.99, green: 0.72, blue: 0.20).opacity(0.50),
                Color(red: 0.82, green: 0.08, blue: 0.28).opacity(0.52)
            ]
        }
    }

    var alertGlowColor: Color {
        Color(red: 0.98, green: 0.44, blue: 0.34)
    }
}

struct AuroraWaveBackground<S: InsettableShape>: View {
    let shape: S
    let theme: AuroraTheme
    var isFinishedAlert: Bool = false

    @State private var isPulsingGlow = false

    var body: some View {
        ZStack {
            TimelineView(.animation) { context in
                AuroraMotionCanvas(date: context.date, theme: theme)
            }
            .clipShape(shape)

            shape.fill(.ultraThinMaterial).opacity(0.45)

            shape.fill(Color.black.opacity(0.25))

            shape.fill(
                RadialGradient(
                    colors: [Color.clear, Color.black.opacity(0.24)],
                    center: .center,
                    startRadius: 24,
                    endRadius: 210
                )
            )

            shape.strokeBorder(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.36),
                        Color.white.opacity(0.14),
                        Color.white.opacity(0.05)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 1
            )

            if isFinishedAlert {
                shape
                    .strokeBorder(
                        theme.alertGlowColor.opacity(isPulsingGlow ? 0.50 : 0.14),
                        lineWidth: 3.5
                    )
                    .blur(radius: 3)

                shape
                    .strokeBorder(
                        theme.alertGlowColor.opacity(isPulsingGlow ? 0.95 : 0.28),
                        lineWidth: 1.5
                    )
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            updatePulse(active: isFinishedAlert)
        }
        .onChange(of: isFinishedAlert) { _, active in
            updatePulse(active: active)
        }
    }

    private func updatePulse(active: Bool) {
        if active {
            isPulsingGlow = false
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) {
                isPulsingGlow = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.2)) {
                isPulsingGlow = false
            }
        }
    }
}

private struct AuroraMotionCanvas: View {
    let date: Date
    let theme: AuroraTheme

    @State private var phase: Double = 0
    @State private var lastDate: Date?

    var body: some View {
        ZStack {
            AuroraTheme.midnightBase

            MeshGradient(
                width: 3,
                height: 3,
                points: meshPoints(for: phase),
                colors: theme.meshColors,
                smoothsColors: true
            )

            GeometryReader { proxy in
                let width = max(proxy.size.width, 1)
                let height = max(proxy.size.height, 1)

                ZStack {
                    AuroraCurtainShape(phase: phase, frequency: 1.8, amplitude: 0.26)
                        .fill(
                            LinearGradient(
                                colors: theme.primaryCurtainColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: width * 1.45, height: height * 0.58)
                        .rotationEffect(.degrees(-14 + 5 * sin(phase * 0.7)))
                        .offset(
                            x: width * 0.14 * sin(phase * 0.85),
                            y: -height * 0.12 + height * 0.10 * cos(phase * 0.65)
                        )
                        .blur(radius: 18)
                        .blendMode(.screen)

                    AuroraCurtainShape(phase: phase * 1.15 + 1.4, frequency: 2.2, amplitude: 0.24)
                        .fill(
                            LinearGradient(
                                colors: theme.secondaryCurtainColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: width * 1.35, height: height * 0.52)
                        .rotationEffect(.degrees(15 + 4 * cos(phase * 0.6)))
                        .offset(
                            x: width * 0.16 * cos(phase * 0.75 + 0.8),
                            y: height * 0.14 + height * 0.10 * sin(phase * 0.8)
                        )
                        .blur(radius: 18)
                        .blendMode(.plusLighter)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: theme.shimmerRibbonColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: width * 0.92, height: max(18, height * 0.30))
                        .rotationEffect(.degrees(-7 + 6 * sin(phase * 0.95 + 2.0)))
                        .offset(
                            x: width * 0.22 * sin(phase * 0.6 + 1.5),
                            y: height * 0.04 * cos(phase * 1.1)
                        )
                        .blur(radius: 18)
                        .blendMode(.screen)
                }
                .frame(width: width, height: height)
            }
        }
        .drawingGroup()
        .animation(.easeInOut(duration: 0.65), value: theme)
        .onChange(of: date) { _, newDate in
            let delta = min(0.05, max(0, newDate.timeIntervalSince(lastDate ?? newDate)))
            lastDate = newDate
            phase += delta * theme.speed
        }
    }

    private func meshPoints(for phase: Double) -> [SIMD2<Float>] {
        let topX = Float(0.5 + 0.22 * sin(phase * 0.95) + 0.06 * cos(phase * 1.85))
        let bottomX = Float(0.5 + 0.22 * cos(phase * 0.80 + 1.7) + 0.06 * sin(phase * 1.65))
        let leftY = Float(0.5 + 0.20 * sin(phase * 0.90 + 0.6) + 0.06 * cos(phase * 1.75))
        let rightY = Float(0.5 + 0.20 * cos(phase * 1.05 + 1.1) + 0.06 * sin(phase * 1.95))
        let centerX = Float(0.5 + 0.24 * sin(phase * 1.15 + 0.4) + 0.08 * cos(phase * 2.15))
        let centerY = Float(0.5 + 0.24 * cos(phase * 1.05 + 0.9) + 0.08 * sin(phase * 2.05))

        return [
            SIMD2<Float>(0.0, 0.0),
            SIMD2<Float>(clamped(topX), 0.0),
            SIMD2<Float>(1.0, 0.0),

            SIMD2<Float>(0.0, clamped(leftY)),
            SIMD2<Float>(clamped(centerX), clamped(centerY)),
            SIMD2<Float>(1.0, clamped(rightY)),

            SIMD2<Float>(0.0, 1.0),
            SIMD2<Float>(clamped(bottomX), 1.0),
            SIMD2<Float>(1.0, 1.0)
        ]
    }

    private func clamped(_ value: Float) -> Float {
        min(max(value, 0.14), 0.86)
    }
}

private struct AuroraCurtainShape: Shape {
    var phase: Double
    var frequency: Double
    var amplitude: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let steps = 28
        let midY = rect.midY
        let ribbonHalfHeight = rect.height * 0.28

        var upperPoints: [CGPoint] = []
        var lowerPoints: [CGPoint] = []
        upperPoints.reserveCapacity(steps + 1)
        lowerPoints.reserveCapacity(steps + 1)

        for i in 0...steps {
            let progress = Double(i) / Double(steps)
            let x = rect.minX + rect.width * progress
            let primaryWave = sin(progress * .pi * frequency + phase)
            let secondaryWave = 0.45 * cos(progress * .pi * (frequency * 1.6) - phase * 0.85)
            let waveOffset = (primaryWave + secondaryWave) * rect.height * amplitude * 0.5
            let thicknessScale = 0.72 + 0.28 * sin(progress * .pi)

            upperPoints.append(CGPoint(x: x, y: midY + waveOffset - ribbonHalfHeight * thicknessScale))
            lowerPoints.append(CGPoint(x: x, y: midY + waveOffset + ribbonHalfHeight * thicknessScale))
        }

        guard let first = upperPoints.first else { return path }
        path.move(to: first)
        for point in upperPoints.dropFirst() {
            path.addLine(to: point)
        }
        for point in lowerPoints.reversed() {
            path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }
}
