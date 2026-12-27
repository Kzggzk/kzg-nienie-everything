import Foundation
import Metal
import SceneKit
import SwiftUI
import UIKit

// MARK: - Responsive Viewport-Aware SCNView Subclass

@MainActor
private final class NieNieMacroSCNView: SCNView {
    var onViewportSizeChanged: (@MainActor (CGSize) -> Void)?
    private var lastReportedSize: CGSize = .zero

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = bounds.size
        guard size.width > 1.0, size.height > 1.0 else { return }
        if abs(size.width - lastReportedSize.width) > 0.5 || abs(size.height - lastReportedSize.height) > 0.5 {
            lastReportedSize = size
            onViewportSizeChanged?(size)
        }
    }
}

// MARK: - NieNieSceneView (Locked Public UIViewRepresentable Contract)

public struct NieNieSceneView: UIViewRepresentable {
    public var snapshot: NieNieSceneStateSnapshot
    public var isPaused: Bool
    public var onResetCameraReady: ((@escaping @MainActor () -> Void) -> Void)?
    public var onGestureEvent: (@MainActor (_ gesture: NieNieCanvasGesture) -> Void)?

    public init(
        snapshot: NieNieSceneStateSnapshot,
        isPaused: Bool = false,
        onResetCameraReady: ((@escaping @MainActor () -> Void) -> Void)? = nil,
        onGestureEvent: (@MainActor (_ gesture: NieNieCanvasGesture) -> Void)? = nil
    ) {
        self.snapshot = snapshot
        self.isPaused = isPaused
        self.onResetCameraReady = onResetCameraReady
        self.onGestureEvent = onGestureEvent
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(onGestureEvent: onGestureEvent)
    }

    public func makeUIView(context: Context) -> SCNView {
        let options: [String: Any]?
        if MTLCreateSystemDefaultDevice() != nil {
            options = [SCNView.Option.preferredRenderingAPI.rawValue: SCNRenderingAPI.metal.rawValue]
        } else {
            options = nil
        }

        let scnView = NieNieMacroSCNView(frame: .zero, options: options)
        scnView.autoenablesDefaultLighting = false
        scnView.allowsCameraControl = false
        scnView.rendersContinuously = false
        scnView.isJitteringEnabled = false
        scnView.isTemporalAntialiasingEnabled = false
        scnView.isMultipleTouchEnabled = true
        scnView.isOpaque = true
        scnView.backgroundColor = Self.stageBackdropColor(isDarkTheme: snapshot.isDarkTheme)

        let coordinator = context.coordinator
        let controller = coordinator.controller
        scnView.onViewportSizeChanged = { @MainActor size in
            controller.updateViewportSize(size)
        }

        coordinator.installGestures(on: scnView)
        controller.attach(to: scnView)
        controller.applyPausedState(isPaused)
        controller.apply(snapshot: snapshot)
        if scnView.bounds.size.width > 1.0, scnView.bounds.size.height > 1.0 {
            controller.updateViewportSize(scnView.bounds.size)
        }
        coordinator.lastAppliedSnapshot = snapshot
        coordinator.lastAppliedPaused = isPaused

        if let readyCallback = onResetCameraReady, coordinator.hasDeliveredResetCallback == false {
            coordinator.hasDeliveredResetCallback = true
            Task { @MainActor in
                readyCallback { @MainActor in
                    controller.resetCamera(animated: true)
                }
            }
        }

        return scnView
    }

    public func updateUIView(_ uiView: SCNView, context: Context) {
        let coordinator = context.coordinator
        coordinator.onGestureEvent = onGestureEvent

        let expectedBackdrop = Self.stageBackdropColor(isDarkTheme: snapshot.isDarkTheme)
        if uiView.backgroundColor != expectedBackdrop {
            uiView.backgroundColor = expectedBackdrop
        }

        if uiView.bounds.size.width > 1.0, uiView.bounds.size.height > 1.0 {
            coordinator.controller.updateViewportSize(uiView.bounds.size)
        }

        if coordinator.lastAppliedPaused != isPaused {
            coordinator.lastAppliedPaused = isPaused
            coordinator.controller.applyPausedState(isPaused)
        }

        if coordinator.lastAppliedSnapshot != snapshot {
            coordinator.lastAppliedSnapshot = snapshot
            coordinator.controller.apply(snapshot: snapshot)
        }

        if let readyCallback = onResetCameraReady, coordinator.hasDeliveredResetCallback == false {
            coordinator.hasDeliveredResetCallback = true
            let controller = coordinator.controller
            Task { @MainActor in
                readyCallback { @MainActor in
                    controller.resetCamera(animated: true)
                }
            }
        }
    }

    public static func dismantleUIView(_ uiView: SCNView, coordinator: Coordinator) {
        if let macroView = uiView as? NieNieMacroSCNView {
            macroView.onViewportSizeChanged = nil
        }
        coordinator.controller.applyPausedState(true)
        coordinator.controller.detach()
        uiView.scene = nil
    }

    private static func stageBackdropColor(isDarkTheme: Bool) -> UIColor {
        if isDarkTheme {
            return UIColor(red: 0.055, green: 0.051, blue: 0.063, alpha: 1.0)
        }
        return UIColor(red: 0.800, green: 0.782, blue: 0.752, alpha: 1.0)
    }

    // MARK: - Gesture & Camera Coordinator

    @MainActor
    public final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        public let controller = NieNieSceneController()
        fileprivate var onGestureEvent: (@MainActor (_ gesture: NieNieCanvasGesture) -> Void)?
        fileprivate var lastAppliedSnapshot: NieNieSceneStateSnapshot?
        fileprivate var lastAppliedPaused: Bool?
        fileprivate var hasDeliveredResetCallback: Bool = false

        private weak var singlePanRecognizer: UIPanGestureRecognizer?
        private weak var holdRecognizer: UILongPressGestureRecognizer?
        private weak var singleTapRecognizer: UITapGestureRecognizer?
        private weak var doubleTapRecognizer: UITapGestureRecognizer?
        private weak var orbitPanRecognizer: UIPanGestureRecognizer?
        private weak var pinchRecognizer: UIPinchGestureRecognizer?

        private var isPanActive: Bool = false
        private var isHoldActive: Bool = false
        private var isPinchDominating: Bool = false
        private var lastPanLocation: CGPoint = .zero
        private var lastHoldLocation: CGPoint = .zero
        private var lastOrbitLocation: CGPoint = .zero
        private var lastPinchScale: CGFloat = 1.0

        init(onGestureEvent: (@MainActor (_ gesture: NieNieCanvasGesture) -> Void)?) {
            self.onGestureEvent = onGestureEvent
            super.init()
        }

        func installGestures(on view: SCNView) {
            // 1. Direct 1-finger drag / slice / carve / roll
            let singlePan = UIPanGestureRecognizer(target: self, action: #selector(handleSingleFingerPan(_:)))
            singlePan.minimumNumberOfTouches = 1
            singlePan.maximumNumberOfTouches = 1
            singlePan.cancelsTouchesInView = false
            singlePan.delegate = self
            view.addGestureRecognizer(singlePan)
            singlePanRecognizer = singlePan

            // 2. Stationary 1-finger press & hold (pinch-crush tension buildup without dragging)
            let hold = UILongPressGestureRecognizer(target: self, action: #selector(handlePressHold(_:)))
            hold.minimumPressDuration = 0.16
            hold.numberOfTouchesRequired = 1
            hold.allowableMovement = 14.0
            hold.cancelsTouchesInView = false
            hold.delegate = self
            view.addGestureRecognizer(hold)
            holdRecognizer = hold

            // 3. Zero-latency 1-finger single tap (brass spoon tap, cell pop)
            let singleTap = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap(_:)))
            singleTap.numberOfTapsRequired = 1
            singleTap.numberOfTouchesRequired = 1
            singleTap.cancelsTouchesInView = false
            singleTap.delegate = self
            view.addGestureRecognizer(singleTap)
            singleTapRecognizer = singleTap

            // 4. Double-tap resets studio orbit camera smoothly
            let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
            doubleTap.numberOfTapsRequired = 2
            doubleTap.numberOfTouchesRequired = 1
            doubleTap.cancelsTouchesInView = false
            doubleTap.delegate = self
            view.addGestureRecognizer(doubleTap)
            doubleTapRecognizer = doubleTap

            // 5. 2-finger pan orbits studio camera cleanly within +/-45 deg yaw, 16..54 deg pitch
            let orbitPan = UIPanGestureRecognizer(target: self, action: #selector(handleTwoFingerOrbit(_:)))
            orbitPan.minimumNumberOfTouches = 2
            orbitPan.maximumNumberOfTouches = 2
            orbitPan.cancelsTouchesInView = false
            orbitPan.delegate = self
            view.addGestureRecognizer(orbitPan)
            orbitPanRecognizer = orbitPan

            // 6. 2-finger pinch drives direct tactile pinch-crush force
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
            pinch.cancelsTouchesInView = false
            pinch.delegate = self
            view.addGestureRecognizer(pinch)
            pinchRecognizer = pinch
        }

        // MARK: - UIGestureRecognizerDelegate

        public func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            // Allow 2-finger orbit and 2-finger pinch to coexist so pinch dominates seamlessly once scale diverges
            if (gestureRecognizer === orbitPanRecognizer && otherGestureRecognizer === pinchRecognizer)
                || (gestureRecognizer === pinchRecognizer && otherGestureRecognizer === orbitPanRecognizer) {
                return true
            }
            // Allow single tap to fire with zero latency while double tap still resets camera cleanly
            if (gestureRecognizer === singleTapRecognizer && otherGestureRecognizer === doubleTapRecognizer)
                || (gestureRecognizer === doubleTapRecognizer && otherGestureRecognizer === singleTapRecognizer) {
                return true
            }
            return false
        }

        // MARK: - Gesture Handlers

        @objc private func handleSingleFingerPan(_ recognizer: UIPanGestureRecognizer) {
            guard let view = recognizer.view else { return }
            let location = recognizer.location(in: view)
            let (nx, ny) = normalizedCoordinates(point: location, in: view.bounds)

            switch recognizer.state {
            case .began:
                if isHoldActive {
                    isHoldActive = false
                    emit(.ended)
                }
                isPanActive = true
                lastPanLocation = location
                emit(.began(x: nx, y: ny))

            case .changed:
                let width = max(1.0, Double(view.bounds.width))
                let height = max(1.0, Double(view.bounds.height))
                let dx = clampFinite((Double(location.x - lastPanLocation.x)) / width, min: -1.0, max: 1.0)
                let dy = clampFinite((Double(location.y - lastPanLocation.y)) / height, min: -1.0, max: 1.0)
                let vel = recognizer.velocity(in: view)
                let minDim = max(1.0, min(width, height))
                let speed = clampFinite(hypot(Double(vel.x), Double(vel.y)) / minDim, min: 0.0, max: 12.0)
                lastPanLocation = location
                emit(.moved(x: nx, y: ny, dx: dx, dy: dy, velocity: speed))

            case .ended, .cancelled, .failed:
                if isPanActive {
                    isPanActive = false
                    emit(.ended)
                }

            default:
                break
            }
        }

        @objc private func handlePressHold(_ recognizer: UILongPressGestureRecognizer) {
            guard let view = recognizer.view else { return }
            let location = recognizer.location(in: view)
            let (nx, ny) = normalizedCoordinates(point: location, in: view.bounds)

            switch recognizer.state {
            case .began:
                guard isPanActive == false else { return }
                isHoldActive = true
                lastHoldLocation = location
                emit(.began(x: nx, y: ny))

            case .changed:
                guard isHoldActive, isPanActive == false else { return }
                let width = max(1.0, Double(view.bounds.width))
                let height = max(1.0, Double(view.bounds.height))
                let dx = clampFinite((Double(location.x - lastHoldLocation.x)) / width, min: -1.0, max: 1.0)
                let dy = clampFinite((Double(location.y - lastHoldLocation.y)) / height, min: -1.0, max: 1.0)
                lastHoldLocation = location
                emit(.moved(x: nx, y: ny, dx: dx, dy: dy, velocity: 0.35))

            case .ended, .cancelled, .failed:
                if isHoldActive {
                    isHoldActive = false
                    emit(.ended)
                }

            default:
                break
            }
        }

        @objc private func handleSingleTap(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended, let view = recognizer.view else { return }
            let location = recognizer.location(in: view)
            let (nx, ny) = normalizedCoordinates(point: location, in: view.bounds)
            emit(.tap(x: nx, y: ny))
        }

        @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended else { return }
            controller.resetCamera(animated: true)
        }

        @objc private func handleTwoFingerOrbit(_ recognizer: UIPanGestureRecognizer) {
            guard let view = recognizer.view else { return }
            let location = recognizer.location(in: view)

            switch recognizer.state {
            case .began:
                lastOrbitLocation = location

            case .changed:
                guard isPinchDominating == false else {
                    lastOrbitLocation = location
                    return
                }
                let width = max(1.0, Double(view.bounds.width))
                let height = max(1.0, Double(view.bounds.height))
                let dx = Double(location.x - lastOrbitLocation.x) / width
                let dy = Double(location.y - lastOrbitLocation.y) / height
                lastOrbitLocation = location
                controller.orbitCamera(deltaYaw: -dx * 2.4, deltaPitch: dy * 1.9)

            default:
                break
            }
        }

        @objc private func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
            guard let view = recognizer.view else { return }
            let location = recognizer.location(in: view)
            let (nx, ny) = normalizedCoordinates(point: location, in: view.bounds)

            switch recognizer.state {
            case .began:
                lastPinchScale = 1.0
                isPinchDominating = false
                emit(.began(x: nx, y: ny))

            case .changed:
                let currentScale = recognizer.scale.isFinite ? recognizer.scale : 1.0
                if abs(currentScale - 1.0) > 0.04 {
                    isPinchDominating = true
                }
                let delta = clampFinite(Double(currentScale - lastPinchScale), min: -1.5, max: 1.5)
                lastPinchScale = currentScale
                if abs(delta) > 0.0001 {
                    emit(.pinch(scaleDelta: delta, x: nx, y: ny))
                }

            case .ended, .cancelled, .failed:
                isPinchDominating = false
                lastPinchScale = 1.0
                emit(.ended)

            default:
                break
            }
        }

        // MARK: - Helpers

        private func emit(_ gesture: NieNieCanvasGesture) {
            onGestureEvent?(gesture)
        }

        private func normalizedCoordinates(point: CGPoint, in bounds: CGRect) -> (Double, Double) {
            let width = Double(bounds.width)
            let height = Double(bounds.height)
            guard width > 0.5, height > 0.5 else {
                return (0.0, 0.0)
            }
            let rawX = (Double(point.x) / width) * 2.0 - 1.0
            let rawY = (Double(point.y) / height) * 2.0 - 1.0
            return (
                clampFinite(rawX, min: -1.0, max: 1.0),
                clampFinite(rawY, min: -1.0, max: 1.0)
            )
        }

        private func clampFinite(_ value: Double, min lower: Double, max upper: Double) -> Double {
            guard value.isFinite else { return 0.0 }
            return Swift.min(upper, Swift.max(lower, value))
        }
    }
}
