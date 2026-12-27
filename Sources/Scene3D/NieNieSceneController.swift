import CoreGraphics
import Foundation
import Metal
import QuartzCore
import SceneKit
import UIKit
import simd

// MARK: - Locked Public Gesture & Scene Snapshot Contract

public enum NieNieCanvasGesture: Equatable, Sendable {
    case began(x: Double, y: Double)
    case moved(x: Double, y: Double, dx: Double, dy: Double, velocity: Double)
    case tap(x: Double, y: Double)
    case pinch(scaleDelta: Double, x: Double, y: Double)
    case ended
}

public struct NieNieSceneStateSnapshot: Equatable, Sendable {
    public var specimen: ASMRSpecimen
    public var activeTool: TactileTool
    public var studio: StudioEnvironment
    public var qualityTier: GraphicsQualityTier
    public var isDarkTheme: Bool
    public var stressFraction: Double
    public var fractureProgress: Double
    public var crackCount: Int
    public var slicesCompleted: Int
    public var shavingsCurled: Int
    public var cellsPopped: Int
    public var totalCells: Int
    public var poppedMask: [Bool]
    public var isDestroyed: Bool
    public var fingerX: Double
    public var fingerY: Double
    public var isInteracting: Bool
    public var slowMoFactor: Double
    public var burstCounter: Int
    public var lastImpulseKindRaw: String
    public var lastImpulseIntensity: Double
    public var completedJarCount: Int
    public var jarSpecimenHexes: [UInt32]

    public init(
        specimen: ASMRSpecimen,
        activeTool: TactileTool,
        studio: StudioEnvironment,
        qualityTier: GraphicsQualityTier,
        isDarkTheme: Bool,
        stressFraction: Double,
        fractureProgress: Double,
        crackCount: Int,
        slicesCompleted: Int,
        shavingsCurled: Int,
        cellsPopped: Int,
        totalCells: Int,
        poppedMask: [Bool],
        isDestroyed: Bool,
        fingerX: Double,
        fingerY: Double,
        isInteracting: Bool,
        slowMoFactor: Double,
        burstCounter: Int,
        lastImpulseKindRaw: String,
        lastImpulseIntensity: Double,
        completedJarCount: Int,
        jarSpecimenHexes: [UInt32]
    ) {
        self.specimen = specimen
        self.activeTool = activeTool
        self.studio = studio
        self.qualityTier = qualityTier
        self.isDarkTheme = isDarkTheme
        self.stressFraction = stressFraction
        self.fractureProgress = fractureProgress
        self.crackCount = crackCount
        self.slicesCompleted = slicesCompleted
        self.shavingsCurled = shavingsCurled
        self.cellsPopped = cellsPopped
        self.totalCells = totalCells
        self.poppedMask = poppedMask
        self.isDestroyed = isDestroyed
        self.fingerX = fingerX
        self.fingerY = fingerY
        self.isInteracting = isInteracting
        self.slowMoFactor = slowMoFactor
        self.burstCounter = burstCounter
        self.lastImpulseKindRaw = lastImpulseKindRaw
        self.lastImpulseIntensity = lastImpulseIntensity
        self.completedJarCount = completedJarCount
        self.jarSpecimenHexes = jarSpecimenHexes
    }
}

// MARK: - Deterministic Scene PRNG

private struct ScenePRNG {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    mutating func nextFloat() -> Float {
        let bits = nextUInt64() >> 40
        return Float(bits) / Float(1 << 24)
    }

    mutating func range(_ lower: Float, _ upper: Float) -> Float {
        lower + (upper - lower) * nextFloat()
    }
}

// MARK: - Rigid-Body Debris Element

private struct DebrisPiece {
    let node: SCNNode
    var position: SIMD3<Float>
    var velocity: SIMD3<Float>
    var eulerAngles: SIMD3<Float>
    var angularVelocity: SIMD3<Float>
    var halfHeight: Float
    var restitution: Float
    var friction: Float
    var age: Float
    var maxLifetime: Float
    var isSettled: Bool
}

// MARK: - Weak DisplayLink Proxy (Swift 6 Strict Concurrency Safe)

@MainActor
private final class SceneDisplayLinkProxy: NSObject {
    weak var owner: NieNieSceneController?

    init(owner: NieNieSceneController) {
        self.owner = owner
        super.init()
    }

    @objc func handleDisplayLink(_ link: CADisplayLink) {
        guard let owner else {
            link.invalidate()
            return
        }
        owner.handleDisplayLinkTick(timestamp: link.timestamp)
    }
}

// MARK: - Procedural Studio Atmosphere Cache (Tiny IBL, Backdrop & Particle Maps)

@MainActor
private enum StudioAtmosphereCache {
    private struct Key: Hashable {
        let studio: StudioEnvironment
        let isDark: Bool
    }

    private static var iblCache: [Key: UIImage] = [:]
    private static var backdropCache: [Key: UIImage] = [:]
    private static var particleDiscImage: UIImage?

    static func environmentMap(for studio: StudioEnvironment, isDark: Bool) -> UIImage {
        let key = Key(studio: studio, isDark: isDark)
        if let existing = iblCache[key] {
            return existing
        }
        let img = renderEquirectangularIBL(for: studio, isDark: isDark)
        iblCache[key] = img
        return img
    }

    static func backdropImage(for studio: StudioEnvironment, isDark: Bool) -> UIImage {
        let key = Key(studio: studio, isDark: isDark)
        if let existing = backdropCache[key] {
            return existing
        }
        let img = renderBackdropGradient(for: studio, isDark: isDark)
        backdropCache[key] = img
        return img
    }

    static func softParticleImage() -> UIImage {
        if let existing = particleDiscImage {
            return existing
        }
        let size = CGSize(width: 32, height: 32)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let center = CGPoint(x: 16, y: 16)
            let colors = [
                UIColor(white: 1.0, alpha: 0.95).cgColor,
                UIColor(white: 0.95, alpha: 0.55).cgColor,
                UIColor(white: 0.90, alpha: 0.0).cgColor
            ] as CFArray
            let locations: [CGFloat] = [0.0, 0.45, 1.0]
            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors,
                locations: locations
            ) {
                cg.drawRadialGradient(
                    gradient,
                    startCenter: center,
                    startRadius: 0.5,
                    endCenter: center,
                    endRadius: 15.0,
                    options: []
                )
            }
        }
        particleDiscImage = image
        return image
    }

    private static func renderEquirectangularIBL(for studio: StudioEnvironment, isDark: Bool) -> UIImage {
        let width: CGFloat = 256
        let height: CGFloat = 128
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let topColor: UIColor
            let midColor: UIColor
            let bottomColor: UIColor
            let softboxTint: UIColor

            switch studio {
            case .midnightSlate:
                topColor = isDark ? UIColor(red: 0.24, green: 0.28, blue: 0.34, alpha: 1.0)
                                  : UIColor(red: 0.52, green: 0.56, blue: 0.62, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1.0)
                                  : UIColor(red: 0.28, green: 0.28, blue: 0.31, alpha: 1.0)
                bottomColor = UIColor(red: 0.05, green: 0.05, blue: 0.06, alpha: 1.0)
                softboxTint = UIColor(red: 0.88, green: 0.94, blue: 1.0, alpha: isDark ? 0.55 : 0.65)
            case .kyotoHinoki:
                topColor = isDark ? UIColor(red: 0.38, green: 0.30, blue: 0.22, alpha: 1.0)
                                  : UIColor(red: 0.72, green: 0.64, blue: 0.52, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.16, green: 0.12, blue: 0.09, alpha: 1.0)
                                  : UIColor(red: 0.44, green: 0.37, blue: 0.29, alpha: 1.0)
                bottomColor = UIColor(red: 0.09, green: 0.06, blue: 0.04, alpha: 1.0)
                softboxTint = UIColor(red: 1.0, green: 0.92, blue: 0.78, alpha: isDark ? 0.52 : 0.62)
            case .patisserieMarble:
                topColor = isDark ? UIColor(red: 0.34, green: 0.33, blue: 0.32, alpha: 1.0)
                                  : UIColor(red: 0.74, green: 0.73, blue: 0.70, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.16, green: 0.15, blue: 0.15, alpha: 1.0)
                                  : UIColor(red: 0.50, green: 0.49, blue: 0.47, alpha: 1.0)
                bottomColor = UIColor(red: 0.12, green: 0.11, blue: 0.10, alpha: 1.0)
                softboxTint = UIColor(red: 0.98, green: 0.97, blue: 0.95, alpha: isDark ? 0.54 : 0.68)
            case .velvetBooth:
                topColor = isDark ? UIColor(red: 0.30, green: 0.21, blue: 0.24, alpha: 1.0)
                                  : UIColor(red: 0.52, green: 0.42, blue: 0.45, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.12, green: 0.08, blue: 0.12, alpha: 1.0)
                                  : UIColor(red: 0.30, green: 0.24, blue: 0.28, alpha: 1.0)
                bottomColor = UIColor(red: 0.06, green: 0.04, blue: 0.06, alpha: 1.0)
                softboxTint = UIColor(red: 1.0, green: 0.85, blue: 0.66, alpha: isDark ? 0.48 : 0.56)
            }

            let colors = [topColor.cgColor, midColor.cgColor, bottomColor.cgColor] as CFArray
            let locs: [CGFloat] = [0.0, 0.52, 1.0]
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: locs) {
                cg.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 0, y: 0),
                    end: CGPoint(x: 0, y: height),
                    options: []
                )
            }

            // Crisp softbox strip reflection (key) & cool rim strip for realistic ice/sugar speculars
            cg.setFillColor(softboxTint.cgColor)
            let keyStrip = UIBezierPath(roundedRect: CGRect(x: 28, y: 12, width: 78, height: 22), cornerRadius: 9)
            cg.addPath(keyStrip.cgPath)
            cg.fillPath()

            let rimStrip = UIBezierPath(roundedRect: CGRect(x: 162, y: 16, width: 64, height: 14), cornerRadius: 7)
            cg.setFillColor(UIColor(red: 0.80, green: 0.92, blue: 0.98, alpha: isDark ? 0.38 : 0.46).cgColor)
            cg.addPath(rimStrip.cgPath)
            cg.fillPath()
        }
    }

    private static func renderBackdropGradient(for studio: StudioEnvironment, isDark: Bool) -> UIImage {
        let size = CGSize(width: 256, height: 256)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let inner: UIColor
            let outer: UIColor

            if isDark {
                switch studio {
                case .midnightSlate:
                    inner = UIColor(red: 0.115, green: 0.118, blue: 0.145, alpha: 1.0)
                    outer = UIColor(red: 0.055, green: 0.051, blue: 0.063, alpha: 1.0)
                case .kyotoHinoki:
                    inner = UIColor(red: 0.195, green: 0.155, blue: 0.120, alpha: 1.0)
                    outer = UIColor(red: 0.095, green: 0.074, blue: 0.058, alpha: 1.0)
                case .patisserieMarble:
                    inner = UIColor(red: 0.215, green: 0.205, blue: 0.195, alpha: 1.0)
                    outer = UIColor(red: 0.110, green: 0.104, blue: 0.098, alpha: 1.0)
                case .velvetBooth:
                    inner = UIColor(red: 0.155, green: 0.105, blue: 0.165, alpha: 1.0)
                    outer = UIColor(red: 0.068, green: 0.048, blue: 0.076, alpha: 1.0)
                }
            } else {
                switch studio {
                case .midnightSlate:
                    inner = UIColor(red: 0.285, green: 0.282, blue: 0.305, alpha: 1.0)
                    outer = UIColor(red: 0.165, green: 0.162, blue: 0.180, alpha: 1.0)
                case .kyotoHinoki:
                    inner = UIColor(red: 0.895, green: 0.858, blue: 0.800, alpha: 1.0)
                    outer = UIColor(red: 0.740, green: 0.688, blue: 0.618, alpha: 1.0)
                case .patisserieMarble:
                    inner = UIColor(red: 0.925, green: 0.912, blue: 0.888, alpha: 1.0)
                    outer = UIColor(red: 0.785, green: 0.768, blue: 0.738, alpha: 1.0)
                case .velvetBooth:
                    inner = UIColor(red: 0.340, green: 0.275, blue: 0.325, alpha: 1.0)
                    outer = UIColor(red: 0.195, green: 0.150, blue: 0.190, alpha: 1.0)
                }
            }

            let center = CGPoint(x: 128, y: 112)
            let colors = [inner.cgColor, outer.cgColor] as CFArray
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
                cg.drawRadialGradient(
                    grad,
                    startCenter: center,
                    startRadius: 12,
                    endCenter: center,
                    endRadius: 215,
                    options: [.drawsAfterEndLocation]
                )
            }
        }
    }
}

// MARK: - NieNie 3D SceneKit Real-Time Fracture, Slicing, Carving & Studio Controller

@MainActor
public final class NieNieSceneController: NSObject {

    // MARK: - Public Properties

    public let scene: SCNScene
    public private(set) var currentSnapshot: NieNieSceneStateSnapshot?
    public private(set) var isPaused: Bool = false

    public var activeDebrisCount: Int {
        debrisPieces.count
    }

    // MARK: - Camera Orbit Constants

    private static let defaultYaw: Double = 0.14
    private static let defaultPitch: Double = 0.54
    private static let defaultDistance: Double = 4.65
    private static let minYaw: Double = -0.7854   // -45 deg
    private static let maxYaw: Double = 0.7854    // +45 deg
    private static let minPitch: Double = 0.2793  // 16 deg
    private static let maxPitch: Double = 0.9425  // 54 deg
    private static let cameraTarget = SIMD3<Float>(0.0, 0.42, 0.04)

    // MARK: - Core Scene Nodes

    private weak var attachedView: SCNView?
    private var displayLink: CADisplayLink?
    private var displayLinkProxy: SceneDisplayLinkProxy?
    private var lastTickTimestamp: CFTimeInterval = 0.0

    private let cameraPivotNode = SCNNode()
    private let cameraNode = SCNNode()
    private let lightingRoot = SCNNode()
    private let ambientLightNode = SCNNode()
    private let keyLightNode = SCNNode()
    private let fillLightNode = SCNNode()
    private let rimLightNode = SCNNode()

    private let stageRoot = SCNNode()
    private let jarRoot = SCNNode()
    private let jarFillContainer = SCNNode()
    private let specimenRoot = SCNNode()
    private let specimenScaleNode = SCNNode()
    private let specimenRemnantNode = SCNNode()
    private let debrisRoot = SCNNode()
    private let toolRigRoot = SCNNode()

    // MARK: - Active Dynamic Rig State

    private var activeSpecimenID: String = ""
    private var activeCrackBucket: Int = -1
    private var activeStudio: StudioEnvironment?
    private var activeQualityTier: GraphicsQualityTier?
    private var activeDarkTheme: Bool?
    private var activeToolKind: TactileTool?
    private var activeJarHexes: [UInt32] = []
    private var activeJarCount: Int = -1

    private var heroPrimaryMaterial: SCNMaterial?
    private var heroInnerMaterial: SCNMaterial?
    private var heroCarveGrooveNode: SCNNode?
    private var heroMeshBoundsSize = SIMD3<Float>(1.4, 0.9, 1.2)
    private var cellNodes: [SCNNode] = []
    private var cellRestPositions: [SIMD3<Float>] = []
    private var cellRestScales: [SIMD3<Float>] = []
    private var lastPoppedMask: [Bool] = []

    private var lastSlicesCompleted: Int = 0
    private var lastShavingsCurled: Int = 0
    private var lastBurstCounter: Int = 0
    private var lastDestroyedState: Bool = false

    private var activeToolNode: SCNNode?
    private var toolMotionPhase: Float = 0.0
    private var toolStrikeImpulse: Float = 0.0
    private var smoothedFingerX: Float = 0.0
    private var smoothedFingerY: Float = 0.0

    // MARK: - Camera Smoothing State

    private var currentYaw: Double = defaultYaw
    private var currentPitch: Double = defaultPitch
    private var currentDistance: Double = defaultDistance
    private var targetYaw: Double = defaultYaw
    private var targetPitch: Double = defaultPitch
    private var targetDistance: Double = defaultDistance

    // MARK: - Physics Debris Pool & Time

    private var debrisPieces: [DebrisPiece] = []
    private var prng = ScenePRNG(seed: 0x4E69_654E_6965_3236)
    private var simClock: Float = 0.0
    private var spawnDropOffset: Float = 0.0

    // MARK: - Init

    public override init() {
        self.scene = SCNScene()
        super.init()
        setupCoreHierarchy()
        setupCamera()
        setupLights()
        buildSatisfactionJar()
        updateCameraTransformImmediate()
    }

    // MARK: - View Lifecycle & DisplayLink Governance

    public func attach(to view: SCNView) {
        attachedView = view
        view.scene = scene
        view.pointOfView = cameraNode
        if let snapshot = currentSnapshot {
            applyQualityTier(snapshot.qualityTier, to: view)
        }
        startDisplayLinkIfNeeded()
        applyPausedState(isPaused)
    }

    public func detach() {
        stopDisplayLink()
        attachedView = nil
    }

    public func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
        displayLinkProxy = nil
        lastTickTimestamp = 0.0
    }

    public func applyPausedState(_ paused: Bool) {
        isPaused = paused
        displayLink?.isPaused = paused
        scene.isPaused = paused
        if let view = attachedView {
            view.isPlaying = paused == false
        }
        if paused {
            lastTickTimestamp = 0.0
        }
    }

    private func startDisplayLinkIfNeeded() {
        guard displayLink == nil else { return }
        let proxy = SceneDisplayLinkProxy(owner: self)
        let link = CADisplayLink(target: proxy, selector: #selector(SceneDisplayLinkProxy.handleDisplayLink(_:)))
        let fps = currentSnapshot?.qualityTier.preferredFramesPerSecond ?? 60
        link.preferredFrameRateRange = CAFrameRateRange(
            minimum: Float(max(24, min(fps, 30))),
            maximum: Float(fps),
            preferred: Float(fps)
        )
        link.isPaused = isPaused
        link.add(to: .main, forMode: .common)
        displayLinkProxy = proxy
        displayLink = link
    }

    fileprivate func handleDisplayLinkTick(timestamp: CFTimeInterval) {
        guard isPaused == false else { return }
        if lastTickTimestamp <= 0.0 {
            lastTickTimestamp = timestamp
            return
        }
        let rawDT = timestamp - lastTickTimestamp
        lastTickTimestamp = timestamp
        let clampedDT = min(0.05, max(0.001, rawDT))
        stepSimulation(dt: clampedDT)
    }

    // MARK: - Camera Orbit & Reset

    public func orbitCamera(deltaYaw: Double, deltaPitch: Double) {
        guard deltaYaw.isFinite, deltaPitch.isFinite else { return }
        targetYaw = min(Self.maxYaw, max(Self.minYaw, targetYaw + deltaYaw))
        targetPitch = min(Self.maxPitch, max(Self.minPitch, targetPitch + deltaPitch))
    }

    public func resetCamera(animated: Bool = true) {
        targetYaw = Self.defaultYaw
        targetPitch = Self.defaultPitch
        targetDistance = Self.defaultDistance
        if animated == false {
            currentYaw = targetYaw
            currentPitch = targetPitch
            currentDistance = targetDistance
            updateCameraTransformImmediate()
        }
    }

    private func updateCameraTransformImmediate() {
        let yaw = Float(currentYaw)
        let pitch = Float(currentPitch)
        let dist = Float(currentDistance)

        let horizontal = cos(pitch) * dist
        let camX = Self.cameraTarget.x + sin(yaw) * horizontal
        let camY = Self.cameraTarget.y + sin(pitch) * dist
        let camZ = Self.cameraTarget.z + cos(yaw) * horizontal

        cameraNode.simdPosition = SIMD3<Float>(camX, camY, camZ)
        cameraNode.simdLook(at: Self.cameraTarget)
    }

    // MARK: - Master Snapshot Application

    public func apply(snapshot: NieNieSceneStateSnapshot) {
        let previousSnapshot = currentSnapshot
        let isInitialSnapshot = previousSnapshot == nil
        currentSnapshot = snapshot

        let quality = snapshot.qualityTier
        let qualityChanged = activeQualityTier != quality
        let studioChanged = activeStudio != snapshot.studio
        let themeChanged = activeDarkTheme != snapshot.isDarkTheme

        if qualityChanged {
            activeQualityTier = quality
            if let view = attachedView {
                applyQualityTier(quality, to: view)
            }
            if let link = displayLink {
                let fps = Float(quality.preferredFramesPerSecond)
                link.preferredFrameRateRange = CAFrameRateRange(
                    minimum: min(fps, 30.0),
                    maximum: fps,
                    preferred: fps
                )
            }
        }

        if studioChanged || themeChanged || qualityChanged {
            activeStudio = snapshot.studio
            activeDarkTheme = snapshot.isDarkTheme
            configureStudioLightingAndAtmosphere(
                studio: snapshot.studio,
                isDark: snapshot.isDarkTheme,
                quality: quality
            )
            rebuildStudioStage(
                studio: snapshot.studio,
                isDark: snapshot.isDarkTheme,
                quality: quality
            )
        }

        if activeJarCount != snapshot.completedJarCount || activeJarHexes != snapshot.jarSpecimenHexes {
            activeJarCount = snapshot.completedJarCount
            activeJarHexes = snapshot.jarSpecimenHexes
            updateSatisfactionJarContents(
                completedCount: snapshot.completedJarCount,
                hexes: snapshot.jarSpecimenHexes
            )
        }

        let specimenChanged = activeSpecimenID != snapshot.specimen.id
        let respawned = (specimenChanged == false) && lastDestroyedState && (snapshot.isDestroyed == false)
        let resetProgress = (specimenChanged == false)
            && (snapshot.slicesCompleted < lastSlicesCompleted || snapshot.shavingsCurled < lastShavingsCurled)

        if specimenChanged || respawned || resetProgress || qualityChanged {
            rebuildHeroSpecimen(
                specimen: snapshot.specimen,
                quality: quality,
                preserveDebris: qualityChanged && specimenChanged == false && respawned == false && resetProgress == false
            )
            if specimenChanged || respawned || resetProgress {
                lastSlicesCompleted = 0
                lastShavingsCurled = 0
                lastBurstCounter = snapshot.burstCounter
                lastDestroyedState = false
                spawnDropOffset = isInitialSnapshot ? 0.0 : 0.14
            }
        }

        if activeToolKind != snapshot.activeTool || qualityChanged {
            activeToolKind = snapshot.activeTool
            rebuildActiveToolRig(tool: snapshot.activeTool, quality: quality)
        }

        // Update progressive crack texture bucket in-place
        let effectiveCrack = max(
            finiteClamped(snapshot.stressFraction, 0.0, 1.0),
            finiteClamped(snapshot.fractureProgress, 0.0, 1.0)
        )
        let targetBucket = snapshot.isDestroyed ? 4 : ProceduralASMRTextures.crackBucket(for: effectiveCrack)
        if targetBucket != activeCrackBucket, let mat = heroPrimaryMaterial {
            activeCrackBucket = targetBucket
            ProceduralASMRTextures.configureSpecimenMaterial(
                mat,
                for: snapshot.specimen,
                crackIntensity: effectiveCrack,
                quality: quality.qualityIndex
            )
        }

        // Handle multi-cell pop state transitions
        syncPoppedCells(
            mask: snapshot.poppedMask,
            specimen: snapshot.specimen,
            immediate: isInitialSnapshot
        )

        // Handle newly completed slices (or pre-settled slices on initial mid-progress launch)
        if snapshot.slicesCompleted > lastSlicesCompleted {
            let delta = min(12, snapshot.slicesCompleted - lastSlicesCompleted)
            for idx in 0..<delta {
                let sliceNum = lastSlicesCompleted + idx + 1
                spawnSlicedSlab(
                    specimen: snapshot.specimen,
                    sliceIndex: sliceNum,
                    preSettled: isInitialSnapshot
                )
            }
            lastSlicesCompleted = snapshot.slicesCompleted
            toolStrikeImpulse = isInitialSnapshot ? 0.25 : 1.0
        }

        // Handle newly carved ribbons (or pre-settled curls on initial mid-progress launch)
        if snapshot.shavingsCurled > lastShavingsCurled {
            let delta = min(14, snapshot.shavingsCurled - lastShavingsCurled)
            for idx in 0..<delta {
                let curlNum = lastShavingsCurled + idx + 1
                spawnCarvedRibbonCurl(
                    specimen: snapshot.specimen,
                    curlIndex: curlNum,
                    preSettled: isInitialSnapshot
                )
            }
            lastShavingsCurled = snapshot.shavingsCurled
            toolStrikeImpulse = isInitialSnapshot ? 0.30 : 0.85
        }

        // Seed subtle realistic tabletop micro-shards if launching directly into mid-progress crack state
        if isInitialSnapshot && snapshot.isDestroyed == false && snapshot.crackCount > 0 && debrisPieces.isEmpty {
            let previewChips = min(7, max(3, snapshot.crackCount * 2))
            spawnSettledMicroShards(specimen: snapshot.specimen, count: previewChips)
        }

        // Handle impulse bursts during live play
        if isInitialSnapshot == false && snapshot.burstCounter != lastBurstCounter {
            lastBurstCounter = snapshot.burstCounter
            let kind = TactileImpulseEvent.Kind(rawValue: snapshot.lastImpulseKindRaw) ?? .microCrack
            let intensity = finiteClamped(snapshot.lastImpulseIntensity, 0.1, 1.0)
            handleImpulseBurst(kind: kind, intensity: intensity, snapshot: snapshot)
        }

        // Handle catastrophic destruction transition
        if snapshot.isDestroyed && lastDestroyedState == false {
            lastDestroyedState = true
            triggerHeroDestruction(specimen: snapshot.specimen, preSettled: isInitialSnapshot)
        } else if snapshot.isDestroyed == false {
            lastDestroyedState = false
        }

        // Apply immediate deformation, slicing compression, and tool pose so first rendered frame is exact
        SCNTransaction.begin()
        SCNTransaction.disableActions = true
        applyHeroDeformation(snapshot: snapshot)
        if isInitialSnapshot {
            smoothedFingerX = Float(finiteClamped(snapshot.fingerX, -1.0, 1.0))
            smoothedFingerY = Float(finiteClamped(snapshot.fingerY, -1.0, 1.0))
        }
        updateToolRigPose(snapshot: snapshot, dt: 0.016)
        SCNTransaction.commit()
    }

    // MARK: - Per-Frame Simulation Step (60fps / 30fps, Slow-Mo Scaled)

    public func stepSimulation(dt: Double) {
        guard dt.isFinite, dt > 0.0 else { return }
        let clampedDT = Float(min(0.05, max(0.001, dt)))
        simClock += clampedDT

        let slowMo: Float
        if let snap = currentSnapshot, snap.slowMoFactor.isFinite {
            slowMo = Float(min(1.0, max(0.15, snap.slowMoFactor)))
        } else {
            slowMo = 1.0
        }
        let physicsDT = clampedDT * slowMo

        SCNTransaction.begin()
        SCNTransaction.disableActions = true

        // 1. Smoothly damp camera orbit & slow-mo subtle macro push-in
        let slowMoZoomOffset: Double = (slowMo < 0.75) ? -0.34 : 0.0
        let desiredDist = targetDistance + slowMoZoomOffset
        let camLerp = 1.0 - exp(-Double(clampedDT) * 11.5)
        currentYaw += (targetYaw - currentYaw) * camLerp
        currentPitch += (targetPitch - currentPitch) * camLerp
        currentDistance += (desiredDist - currentDistance) * camLerp
        updateCameraTransformImmediate()

        // 2. Settle respawn drop smoothly
        if spawnDropOffset > 0.0005 {
            spawnDropOffset *= exp(-clampedDT * 14.0)
            if spawnDropOffset < 0.0005 {
                spawnDropOffset = 0.0
            }
        }

        // 3. Decay tool strike impulse & update hero + tool animation
        if toolStrikeImpulse > 0.001 {
            toolStrikeImpulse = max(0.0, toolStrikeImpulse - clampedDT * 4.2)
        }
        if let snap = currentSnapshot {
            applyHeroDeformation(snapshot: snap)
            updateToolRigPose(snapshot: snap, dt: clampedDT)
        }

        // 4. Advance gravity-driven tumbling 3D debris pieces with tray bounce
        stepDebrisPhysics(dt: physicsDT)

        // 5. Sync active particle systems' speedFactor with slowMo
        if let particleSystems = debrisRoot.particleSystems {
            for ps in particleSystems {
                ps.speedFactor = CGFloat(slowMo)
            }
        }

        SCNTransaction.commit()
    }

    private func stepDebrisPhysics(dt: Float) {
        guard debrisPieces.isEmpty == false else { return }
        let gravity: Float = -9.6
        var i = debrisPieces.count - 1

        while i >= 0 {
            var piece = debrisPieces[i]
            piece.age += dt

            if piece.age >= piece.maxLifetime {
                piece.node.removeFromParentNode()
                debrisPieces.remove(at: i)
                i -= 1
                continue
            }

            if piece.isSettled == false {
                piece.velocity.y += gravity * dt
                piece.position += piece.velocity * dt
                piece.eulerAngles += piece.angularVelocity * dt

                // Floor collision with studio tray (y = 0.0)
                if piece.position.y < piece.halfHeight {
                    piece.position.y = piece.halfHeight
                    if abs(piece.velocity.y) > 0.35 {
                        piece.velocity.y = -piece.velocity.y * piece.restitution
                    } else {
                        piece.velocity.y = 0.0
                    }
                    piece.velocity.x *= piece.friction
                    piece.velocity.z *= piece.friction
                    piece.angularVelocity *= (piece.friction * 0.88)

                    let linearSpeed = simd_length(piece.velocity)
                    let angSpeed = simd_length(piece.angularVelocity)
                    if linearSpeed < 0.06 && angSpeed < 0.14 && abs(piece.velocity.y) < 0.02 {
                        piece.velocity = .zero
                        piece.angularVelocity = .zero
                        piece.isSettled = true
                    }
                }

                // Keep stray shards cleanly on the studio stage table
                let radialDist = hypot(piece.position.x, piece.position.z)
                if radialDist > 2.45 {
                    let scaleBack = 2.45 / radialDist
                    piece.position.x *= scaleBack
                    piece.position.z *= scaleBack
                    piece.velocity.x *= -0.32
                    piece.velocity.z *= -0.32
                }

                piece.node.simdPosition = piece.position
                piece.node.simdEulerAngles = piece.eulerAngles
            }

            // Gentle fade-out only during final 1.2s of debris lifetime
            let remaining = piece.maxLifetime - piece.age
            if remaining < 1.2 {
                piece.node.opacity = CGFloat(max(0.0, remaining / 1.2))
            }

            debrisPieces[i] = piece
            i -= 1
        }
    }

    // MARK: - Core Setup (Hierarchy, Filmic HDR Camera, Studio Lights)

    private func setupCoreHierarchy() {
        scene.rootNode.addChildNode(cameraPivotNode)
        cameraPivotNode.addChildNode(cameraNode)
        scene.rootNode.addChildNode(lightingRoot)
        scene.rootNode.addChildNode(stageRoot)
        scene.rootNode.addChildNode(jarRoot)
        scene.rootNode.addChildNode(specimenRoot)
        specimenRoot.addChildNode(specimenRemnantNode)
        specimenRoot.addChildNode(specimenScaleNode)
        scene.rootNode.addChildNode(debrisRoot)
        scene.rootNode.addChildNode(toolRigRoot)
    }

    private func setupCamera() {
        let camera = SCNCamera()
        camera.fieldOfView = 38.0
        camera.zNear = 0.08
        camera.zFar = 45.0
        camera.wantsHDR = true
        camera.wantsExposureAdaptation = false
        camera.exposureOffset = -0.30
        camera.bloomIntensity = 0.08
        camera.bloomThreshold = 1.28
        camera.bloomBlurRadius = 5.0
        camera.minimumExposure = -1.0
        camera.maximumExposure = 1.0
        camera.contrast = 0.06
        camera.saturation = 1.04
        cameraNode.camera = camera
    }

    private func setupLights() {
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 95.0
        ambientLightNode.light = ambient
        lightingRoot.addChildNode(ambientLightNode)

        let key = SCNLight()
        key.type = .spot
        key.intensity = 720.0
        key.spotInnerAngle = 28.0
        key.spotOuterAngle = 62.0
        key.castsShadow = true
        key.shadowMode = .deferred
        key.shadowRadius = 4.2
        key.shadowSampleCount = 8
        key.shadowMapSize = CGSize(width: 2048, height: 2048)
        key.shadowBias = 1.5
        key.zNear = 1.0
        key.zFar = 16.0
        keyLightNode.light = key
        keyLightNode.simdPosition = SIMD3<Float>(-2.6, 4.7, 3.1)
        keyLightNode.simdLook(at: SIMD3<Float>(0.0, 0.35, 0.0))
        lightingRoot.addChildNode(keyLightNode)

        let fill = SCNLight()
        fill.type = .omni
        fill.intensity = 185.0
        fill.attenuationStartDistance = 2.0
        fill.attenuationEndDistance = 12.0
        fillLightNode.light = fill
        fillLightNode.simdPosition = SIMD3<Float>(3.3, 2.4, 2.3)
        lightingRoot.addChildNode(fillLightNode)

        let rim = SCNLight()
        rim.type = .spot
        rim.intensity = 340.0
        rim.spotInnerAngle = 24.0
        rim.spotOuterAngle = 66.0
        rim.castsShadow = false
        rimLightNode.light = rim
        rimLightNode.simdPosition = SIMD3<Float>(-1.4, 3.3, -3.7)
        rimLightNode.simdLook(at: SIMD3<Float>(0.0, 0.42, 0.0))
        lightingRoot.addChildNode(rimLightNode)
    }

    private func applyQualityTier(_ tier: GraphicsQualityTier, to view: SCNView) {
        view.preferredFramesPerSecond = tier.preferredFramesPerSecond
        switch tier {
        case .eco30:
            view.antialiasingMode = .none
        case .balanced60:
            view.antialiasingMode = .multisampling2X
        case .studioAA:
            view.antialiasingMode = .multisampling4X
        }
        if let keyLight = keyLightNode.light {
            keyLight.shadowSampleCount = tier == .eco30 ? 4 : (tier == .balanced60 ? 8 : 12)
            keyLight.shadowMapSize = tier == .eco30
                ? CGSize(width: 1024, height: 1024)
                : CGSize(width: 2048, height: 2048)
        }
    }

    private func configureStudioLightingAndAtmosphere(
        studio: StudioEnvironment,
        isDark: Bool,
        quality: GraphicsQualityTier
    ) {
        // Strict Filmic HDR calibration (ZERO overexposure!)
        if let camera = cameraNode.camera {
            camera.wantsHDR = true
            camera.wantsExposureAdaptation = false
            camera.exposureOffset = isDark ? -0.30 : -0.14
            camera.bloomIntensity = 0.08
            camera.bloomThreshold = 1.28
        }

        scene.lightingEnvironment.contents = StudioAtmosphereCache.environmentMap(for: studio, isDark: isDark)
        scene.lightingEnvironment.intensity = isDark ? 0.34 : 0.46
        scene.background.contents = StudioAtmosphereCache.backdropImage(for: studio, isDark: isDark)

        // Calibrated studio lumens strictly within bounds:
        // ambient: 85-135, key: 640-840, fill: 160-225, rim: 300-380
        let ambientLumens: CGFloat
        let keyLumens: CGFloat
        let fillLumens: CGFloat
        let rimLumens: CGFloat
        let ambientTint: UIColor
        let keyTint: UIColor
        let fillTint: UIColor
        let rimTint: UIColor

        switch studio {
        case .midnightSlate:
            ambientLumens = isDark ? 92.0 : 118.0
            keyLumens = isDark ? 720.0 : 790.0
            fillLumens = isDark ? 172.0 : 205.0
            rimLumens = isDark ? 360.0 : 340.0
            ambientTint = UIColor(red: 0.78, green: 0.84, blue: 0.92, alpha: 1.0)
            keyTint = UIColor(red: 0.99, green: 0.95, blue: 0.90, alpha: 1.0)
            fillTint = UIColor(red: 0.74, green: 0.86, blue: 0.96, alpha: 1.0)
            rimTint = UIColor(red: 0.82, green: 0.94, blue: 1.0, alpha: 1.0)
        case .kyotoHinoki:
            ambientLumens = isDark ? 104.0 : 128.0
            keyLumens = isDark ? 730.0 : 810.0
            fillLumens = isDark ? 180.0 : 215.0
            rimLumens = isDark ? 330.0 : 315.0
            ambientTint = UIColor(red: 0.95, green: 0.88, blue: 0.78, alpha: 1.0)
            keyTint = UIColor(red: 1.0, green: 0.91, blue: 0.78, alpha: 1.0)
            fillTint = UIColor(red: 0.94, green: 0.86, blue: 0.76, alpha: 1.0)
            rimTint = UIColor(red: 1.0, green: 0.93, blue: 0.82, alpha: 1.0)
        case .patisserieMarble:
            ambientLumens = isDark ? 110.0 : 134.0
            keyLumens = isDark ? 750.0 : 835.0
            fillLumens = isDark ? 190.0 : 222.0
            rimLumens = isDark ? 345.0 : 325.0
            ambientTint = UIColor(red: 0.94, green: 0.93, blue: 0.91, alpha: 1.0)
            keyTint = UIColor(red: 1.0, green: 0.98, blue: 0.95, alpha: 1.0)
            fillTint = UIColor(red: 0.89, green: 0.92, blue: 0.96, alpha: 1.0)
            rimTint = UIColor(red: 0.95, green: 0.98, blue: 1.0, alpha: 1.0)
        case .velvetBooth:
            ambientLumens = isDark ? 88.0 : 112.0
            keyLumens = isDark ? 660.0 : 740.0
            fillLumens = isDark ? 165.0 : 196.0
            rimLumens = isDark ? 350.0 : 320.0
            ambientTint = UIColor(red: 0.88, green: 0.76, blue: 0.82, alpha: 1.0)
            keyTint = UIColor(red: 1.0, green: 0.87, blue: 0.72, alpha: 1.0)
            fillTint = UIColor(red: 0.85, green: 0.72, blue: 0.80, alpha: 1.0)
            rimTint = UIColor(red: 0.98, green: 0.84, blue: 0.66, alpha: 1.0)
        }

        ambientLightNode.light?.intensity = ambientLumens
        ambientLightNode.light?.color = ambientTint
        keyLightNode.light?.intensity = keyLumens
        keyLightNode.light?.color = keyTint
        keyLightNode.light?.shadowColor = UIColor(white: 0.0, alpha: isDark ? 0.56 : 0.34)
        keyLightNode.light?.shadowSampleCount = quality == .eco30 ? 4 : 8
        fillLightNode.light?.intensity = fillLumens
        fillLightNode.light?.color = fillTint
        rimLightNode.light?.intensity = rimLumens
        rimLightNode.light?.color = rimTint
    }

    // MARK: - 4 Tactile Acoustic Studio Stages

    private func rebuildStudioStage(
        studio: StudioEnvironment,
        isDark: Bool,
        quality: GraphicsQualityTier
    ) {
        clearChildren(of: stageRoot)
        let q = quality.qualityIndex

        let surfaceMat = ProceduralASMRTextures.makeStudioSurfaceMaterial(for: studio, quality: q)
        let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)
        let walnutMat = ProceduralASMRTextures.makePBRMaterial(preset: .oiledWalnut, quality: q)

        switch studio {
        case .midnightSlate:
            // Deep matte obsidian counter below plinth
            let benchGeo = SCNBox(width: 14.0, height: 0.32, length: 11.0, chamferRadius: 0.02)
            let benchMat = makeSolidPBRMaterial(hex: isDark ? 0x111116 : 0x202026, roughness: 0.76, metalness: 0.04)
            benchGeo.materials = [benchMat]
            let benchNode = SCNNode(geometry: benchGeo)
            benchNode.simdPosition = SIMD3<Float>(0.0, -0.26, 0.0)
            stageRoot.addChildNode(benchNode)

            // Honed obsidian slate specimen plinth (top at y = 0.0)
            let trayGeo = SCNBox(width: 4.8, height: 0.10, length: 3.6, chamferRadius: 0.025)
            trayGeo.materials = [surfaceMat]
            let trayNode = SCNNode(geometry: trayGeo)
            trayNode.simdPosition = SIMD3<Float>(0.0, -0.05, 0.0)
            stageRoot.addChildNode(trayNode)

            // Subtle antique brass inlay border flush on the slate tray
            addBrassInlayFrame(
                width: 4.46,
                depth: 3.26,
                barThickness: 0.018,
                y: 0.001,
                material: brassMat,
                parent: stageRoot
            )

            // Acoustic dark vertical ribbed wall behind studio table
            let wallBackGeo = SCNBox(width: 14.0, height: 6.5, length: 0.14, chamferRadius: 0.0)
            wallBackGeo.materials = [makeSolidPBRMaterial(hex: isDark ? 0x121218 : 0x24252C, roughness: 0.85, metalness: 0.02)]
            let wallBack = SCNNode(geometry: wallBackGeo)
            wallBack.simdPosition = SIMD3<Float>(0.0, 2.6, -3.75)
            stageRoot.addChildNode(wallBack)

            let slatMat = makeSolidPBRMaterial(hex: isDark ? 0x1A1B22 : 0x2F313B, roughness: 0.68, metalness: 0.06)
            for idx in -9...9 {
                let slatGeo = SCNBox(width: 0.18, height: 6.0, length: 0.09, chamferRadius: 0.015)
                slatGeo.materials = [slatMat]
                let slat = SCNNode(geometry: slatGeo)
                slat.simdPosition = SIMD3<Float>(Float(idx) * 0.44, 2.5, -3.62)
                stageRoot.addChildNode(slat)
            }

        case .kyotoHinoki:
            // Oiled walnut kitchen atelier bench
            let counterGeo = SCNBox(width: 14.0, height: 0.34, length: 11.0, chamferRadius: 0.02)
            counterGeo.materials = [walnutMat]
            let counterNode = SCNNode(geometry: counterGeo)
            counterNode.simdPosition = SIMD3<Float>(0.0, -0.29, 0.0)
            stageRoot.addChildNode(counterNode)

            // Hand-planed Japanese Hinoki cypress cutting board (top at y = 0.0)
            let boardGeo = SCNBox(width: 4.5, height: 0.12, length: 3.3, chamferRadius: 0.03)
            boardGeo.materials = [surfaceMat]
            let boardNode = SCNNode(geometry: boardGeo)
            boardNode.simdPosition = SIMD3<Float>(0.0, -0.06, 0.0)
            stageRoot.addChildNode(boardNode)

            // Subtle side walnut mortise strips capping the Hinoki board
            for side in [-1.0 as Float, 1.0 as Float] {
                let endCapGeo = SCNBox(width: 0.10, height: 0.122, length: 3.26, chamferRadius: 0.016)
                endCapGeo.materials = [walnutMat]
                let endCap = SCNNode(geometry: endCapGeo)
                endCap.simdPosition = SIMD3<Float>(side * 2.25, -0.06, 0.0)
                stageRoot.addChildNode(endCap)
            }

            // Soft sunlit Kyoto shoji screen silhouette in the background
            let shojiPaperGeo = SCNPlane(width: 11.5, height: 6.2)
            let shojiPaperMat = makeSolidPBRMaterial(
                hex: isDark ? 0x2B241C : 0xD8CEBC,
                roughness: 0.92,
                metalness: 0.0
            )
            shojiPaperMat.emission.contents = uiColor(hex: isDark ? 0x3D2E1E : 0xEFE2CA)
            shojiPaperMat.emission.intensity = isDark ? 0.12 : 0.18
            shojiPaperGeo.materials = [shojiPaperMat]
            let shojiPaper = SCNNode(geometry: shojiPaperGeo)
            shojiPaper.simdPosition = SIMD3<Float>(0.0, 2.55, -4.15)
            stageRoot.addChildNode(shojiPaper)

            let cedarMat = makeSolidPBRMaterial(hex: isDark ? 0x2A1D13 : 0x6A4E36, roughness: 0.72, metalness: 0.02)
            for col in -5...5 {
                let vBar = SCNNode(geometry: SCNBox(width: 0.055, height: 6.2, length: 0.06, chamferRadius: 0.005))
                vBar.geometry?.materials = [cedarMat]
                vBar.simdPosition = SIMD3<Float>(Float(col) * 0.92, 2.55, -4.08)
                stageRoot.addChildNode(vBar)
            }
            for row in 0...4 {
                let hBar = SCNNode(geometry: SCNBox(width: 11.5, height: 0.05, length: 0.06, chamferRadius: 0.005))
                hBar.geometry?.materials = [cedarMat]
                hBar.simdPosition = SIMD3<Float>(0.0, 0.35 + Float(row) * 0.98, -4.08)
                stageRoot.addChildNode(hBar)
            }

            // Gentle sunlit golden dust motes floating lazily above the Kyoto cypress board
            if quality != .eco30 {
                let motes = makeAmbientDustMotesSystem()
                let moteHost = SCNNode()
                moteHost.simdPosition = SIMD3<Float>(0.0, 1.35, -0.4)
                moteHost.addParticleSystem(motes)
                stageRoot.addChildNode(moteHost)
            }

        case .patisserieMarble:
            // Honed travertine under-counter
            let subCounterGeo = SCNBox(width: 14.0, height: 0.34, length: 11.0, chamferRadius: 0.02)
            subCounterGeo.materials = [makeSolidPBRMaterial(hex: isDark ? 0x22201E : 0xCCC5BA, roughness: 0.74, metalness: 0.02)]
            let subCounter = SCNNode(geometry: subCounterGeo)
            subCounter.simdPosition = SIMD3<Float>(0.0, -0.29, 0.0)
            stageRoot.addChildNode(subCounter)

            // Veined Carrara marble pastry slab (top at y = 0.0)
            let slabGeo = SCNBox(width: 5.2, height: 0.12, length: 3.8, chamferRadius: 0.022)
            slabGeo.materials = [surfaceMat]
            let slabNode = SCNNode(geometry: slabGeo)
            slabNode.simdPosition = SIMD3<Float>(0.0, -0.06, 0.0)
            stageRoot.addChildNode(slabNode)

            // Subtle antique brass perimeter edge inlay
            addBrassInlayFrame(
                width: 4.92,
                depth: 3.52,
                barThickness: 0.016,
                y: 0.001,
                material: brassMat,
                parent: stageRoot
            )

            // Classic French patisserie antique brass gallery rail along rear edge
            let railBarGeo = SCNCylinder(radius: 0.024, height: 4.70)
            railBarGeo.materials = [brassMat]
            let railBar = SCNNode(geometry: railBarGeo)
            railBar.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            railBar.simdPosition = SIMD3<Float>(0.0, 0.17, -1.78)
            stageRoot.addChildNode(railBar)

            for xPos in [-2.22 as Float, 0.0 as Float, 2.22 as Float] {
                let postGeo = SCNCylinder(radius: 0.032, height: 0.18)
                postGeo.materials = [brassMat]
                let post = SCNNode(geometry: postGeo)
                post.simdPosition = SIMD3<Float>(xPos, 0.09, -1.78)
                stageRoot.addChildNode(post)

                let finialGeo = SCNSphere(radius: 0.042)
                finialGeo.materials = [brassMat]
                let finial = SCNNode(geometry: finialGeo)
                finial.simdPosition = SIMD3<Float>(xPos, 0.19, -1.78)
                stageRoot.addChildNode(finial)
            }

            // Soft gallery plaster wall with architectural moulding line
            let plasterMat = makeSolidPBRMaterial(hex: isDark ? 0x242220 : 0xD6D0C7, roughness: 0.86, metalness: 0.0)
            let backWall = SCNNode(geometry: SCNBox(width: 14.0, height: 6.4, length: 0.14, chamferRadius: 0.0))
            backWall.geometry?.materials = [plasterMat]
            backWall.simdPosition = SIMD3<Float>(0.0, 2.5, -3.95)
            stageRoot.addChildNode(backWall)

            let dadoRail = SCNNode(geometry: SCNBox(width: 14.0, height: 0.08, length: 0.08, chamferRadius: 0.015))
            dadoRail.geometry?.materials = [makeSolidPBRMaterial(hex: isDark ? 0x2E2B28 : 0xC4BDB3, roughness: 0.65, metalness: 0.02)]
            dadoRail.simdPosition = SIMD3<Float>(0.0, 1.35, -3.86)
            stageRoot.addChildNode(dadoRail)

        case .velvetBooth:
            // Dark acoustic walnut desk foundation
            let deskGeo = SCNBox(width: 14.0, height: 0.34, length: 11.0, chamferRadius: 0.02)
            deskGeo.materials = [walnutMat]
            let deskNode = SCNNode(geometry: deskGeo)
            deskNode.simdPosition = SIMD3<Float>(0.0, -0.27, 0.0)
            stageRoot.addChildNode(deskNode)

            // Plush acoustic velvet mat (top at y = 0.0)
            let padGeo = SCNBox(width: 4.85, height: 0.10, length: 3.65, chamferRadius: 0.04)
            padGeo.materials = [surfaceMat]
            let padNode = SCNNode(geometry: padGeo)
            padNode.simdPosition = SIMD3<Float>(0.0, -0.05, 0.0)
            stageRoot.addChildNode(padNode)

            // Charcoal acoustic pyramid foam wall tiles behind the booth
            let foamMat = makeSolidPBRMaterial(hex: isDark ? 0x17141B : 0x2C2632, roughness: 0.94, metalness: 0.0)
            let backing = SCNNode(geometry: SCNBox(width: 14.0, height: 6.2, length: 0.14, chamferRadius: 0.0))
            backing.geometry?.materials = [foamMat]
            backing.simdPosition = SIMD3<Float>(0.0, 2.5, -3.60)
            stageRoot.addChildNode(backing)

            let baffleMat = makeSolidPBRMaterial(hex: isDark ? 0x1F1B24 : 0x352E3C, roughness: 0.92, metalness: 0.0)
            for row in 0..<5 {
                for col in -6...6 {
                    let wedge = SCNNode(geometry: SCNPyramid(width: 0.56, height: 0.24, length: 0.56))
                    wedge.geometry?.materials = [baffleMat]
                    wedge.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.0, 0.0)
                    wedge.simdPosition = SIMD3<Float>(Float(col) * 0.64, 0.35 + Float(row) * 0.64, -3.52)
                    stageRoot.addChildNode(wedge)
                }
            }

            // Glowing amber studio condenser microphone subtly framing the rear-right corner!
            let micAssembly = buildCondenserMicrophoneSilhouette(brassMat: brassMat, isDark: isDark)
            micAssembly.simdPosition = SIMD3<Float>(2.32, 0.0, -2.26)
            micAssembly.simdEulerAngles = SIMD3<Float>(0.0, -0.58, 0.0)
            stageRoot.addChildNode(micAssembly)
        }
    }

    private func addBrassInlayFrame(
        width: Float,
        depth: Float,
        barThickness: Float,
        y: Float,
        material: SCNMaterial,
        parent: SCNNode
    ) {
        let halfW = width * 0.5
        let halfD = depth * 0.5
        let h: Float = 0.004

        let frontBack = SCNBox(width: CGFloat(width), height: CGFloat(h), length: CGFloat(barThickness), chamferRadius: 0.001)
        frontBack.materials = [material]
        for zSide in [-1.0 as Float, 1.0 as Float] {
            let bar = SCNNode(geometry: frontBack)
            bar.simdPosition = SIMD3<Float>(0.0, y, zSide * halfD)
            parent.addChildNode(bar)
        }

        let leftRight = SCNBox(width: CGFloat(barThickness), height: CGFloat(h), length: CGFloat(depth), chamferRadius: 0.001)
        leftRight.materials = [material]
        for xSide in [-1.0 as Float, 1.0 as Float] {
            let bar = SCNNode(geometry: leftRight)
            bar.simdPosition = SIMD3<Float>(xSide * halfW, y, 0.0)
            parent.addChildNode(bar)
        }
    }

    private func buildCondenserMicrophoneSilhouette(brassMat: SCNMaterial, isDark: Bool) -> SCNNode {
        let root = SCNNode()
        let gunmetalMat = makeSolidPBRMaterial(hex: isDark ? 0x1E1D22 : 0x302E36, roughness: 0.38, metalness: 0.78)
        let meshMat = makeSolidPBRMaterial(hex: 0x36323A, roughness: 0.44, metalness: 0.84)

        // Heavy weighted desk base
        let base = SCNNode(geometry: SCNCylinder(radius: 0.24, height: 0.055))
        base.geometry?.materials = [gunmetalMat]
        base.simdPosition = SIMD3<Float>(0.0, 0.028, 0.0)
        root.addChildNode(base)

        // Slender vertical studio stand column
        let pole = SCNNode(geometry: SCNCylinder(radius: 0.026, height: 1.55))
        pole.geometry?.materials = [gunmetalMat]
        pole.simdPosition = SIMD3<Float>(0.0, 0.80, 0.0)
        root.addChildNode(pole)

        // Shockmount cradle + angled condenser body
        let headPivot = SCNNode()
        headPivot.simdPosition = SIMD3<Float>(-0.14, 1.48, 0.16)
        headPivot.simdEulerAngles = SIMD3<Float>(0.42, 0.0, 0.28)

        let body = SCNNode(geometry: SCNCylinder(radius: 0.105, height: 0.44))
        body.geometry?.materials = [gunmetalMat]
        headPivot.addChildNode(body)

        // Brass shockmount collar ring
        let collar = SCNNode(geometry: SCNTorus(ringRadius: 0.15, pipeRadius: 0.014))
        collar.geometry?.materials = [brassMat]
        collar.simdPosition = SIMD3<Float>(0.0, -0.04, 0.0)
        headPivot.addChildNode(collar)

        // Acoustic wire-mesh condenser grille dome
        let grille = SCNNode(geometry: SCNCapsule(capRadius: 0.108, height: 0.34))
        grille.geometry?.materials = [meshMat]
        grille.simdPosition = SIMD3<Float>(0.0, 0.28, 0.0)
        headPivot.addChildNode(grille)

        // Subtle warm amber tube-preamp status ring glowing softly inside the grille
        let glowMat = SCNMaterial()
        glowMat.lightingModel = .physicallyBased
        glowMat.diffuse.contents = uiColor(hex: 0xE59A3C)
        glowMat.emission.contents = uiColor(hex: 0xF0A646)
        glowMat.emission.intensity = isDark ? 0.95 : 0.65
        let amberCore = SCNNode(geometry: SCNCylinder(radius: 0.058, height: 0.045))
        amberCore.geometry?.materials = [glowMat]
        amberCore.simdPosition = SIMD3<Float>(0.0, 0.22, 0.0)
        headPivot.addChildNode(amberCore)

        // Subtle warm amber status LED dot on mic body
        let led = SCNNode(geometry: SCNSphere(radius: 0.016))
        led.geometry?.materials = [glowMat]
        led.simdPosition = SIMD3<Float>(0.0, 0.02, 0.105)
        headPivot.addChildNode(led)

        root.addChildNode(headPivot)
        return root
    }

    private func makeAmbientDustMotesSystem() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.particleImage = StudioAtmosphereCache.softParticleImage()
        ps.birthRate = 5.0
        ps.particleLifeSpan = 6.5
        ps.particleLifeSpanVariation = 2.0
        ps.particleSize = 0.018
        ps.particleSizeVariation = 0.010
        ps.particleColor = UIColor(red: 0.96, green: 0.87, blue: 0.68, alpha: 0.34)
        ps.emitterShape = SCNBox(width: 4.2, height: 1.8, length: 2.6, chamferRadius: 0.0)
        ps.birthLocation = .volume
        ps.particleVelocity = 0.04
        ps.particleVelocityVariation = 0.03
        ps.spreadingAngle = 180.0
        ps.acceleration = SCNVector3(0.015, 0.012, 0.0)
        ps.blendMode = .additive
        ps.isAffectedByGravity = false
        ps.isLightingEnabled = false
        return ps
    }

    // MARK: - Rear-Right Borosilicate Specimen Satisfaction Jar

    private func buildSatisfactionJar() {
        clearChildren(of: jarRoot)
        jarRoot.simdPosition = SIMD3<Float>(1.66, 0.0, -1.48)

        let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: 1)

        // Grounded glass base foot disc
        let baseDiscMat = makeGlassMaterial(tintHex: 0xD8E8EE, transparency: 0.42, roughness: 0.08)
        let baseDisc = SCNNode(geometry: SCNCylinder(radius: 0.38, height: 0.045))
        baseDisc.geometry?.materials = [baseDiscMat]
        baseDisc.simdPosition = SIMD3<Float>(0.0, 0.0225, 0.0)
        jarRoot.addChildNode(baseDisc)

        // Fill container sits inside glass walls (renders first before outer transparent wall)
        jarFillContainer.simdPosition = SIMD3<Float>(0.0, 0.048, 0.0)
        jarRoot.addChildNode(jarFillContainer)

        // Translucent borosilicate cylindrical wall (writesToDepthBuffer = false for crystal clarity)
        let wallGeo = SCNTube(innerRadius: 0.355, outerRadius: 0.382, height: 1.04)
        wallGeo.radialSegmentCount = 36
        let wallMat = makeGlassMaterial(tintHex: 0xE6F2F6, transparency: 0.24, roughness: 0.05)
        wallMat.writesToDepthBuffer = false
        wallGeo.materials = [wallMat]
        let wallNode = SCNNode(geometry: wallGeo)
        wallNode.renderingOrder = 10
        wallNode.simdPosition = SIMD3<Float>(0.0, 0.565, 0.0)
        jarRoot.addChildNode(wallNode)

        // Brushed antique brass apothecary neck collar + lid ring
        let neckCollar = SCNNode(geometry: SCNTorus(ringRadius: 0.372, pipeRadius: 0.022))
        neckCollar.geometry?.materials = [brassMat]
        neckCollar.simdPosition = SIMD3<Float>(0.0, 1.09, 0.0)
        jarRoot.addChildNode(neckCollar)

        let lidDisc = SCNNode(geometry: SCNCylinder(radius: 0.355, height: 0.042))
        lidDisc.geometry?.materials = [brassMat]
        lidDisc.simdPosition = SIMD3<Float>(0.0, 1.125, 0.0)
        jarRoot.addChildNode(lidDisc)

        let lidKnob = SCNNode(geometry: SCNSphere(radius: 0.068))
        lidKnob.geometry?.materials = [brassMat]
        lidKnob.simdPosition = SIMD3<Float>(0.0, 1.185, 0.0)
        jarRoot.addChildNode(lidKnob)
    }

    private func updateSatisfactionJarContents(completedCount: Int, hexes: [UInt32]) {
        clearChildren(of: jarFillContainer)
        let effectiveCount = max(completedCount, hexes.count)
        guard effectiveCount > 0 else { return }

        let fallbackHexes: [UInt32] = [0x5C9E62, 0xB8E2F2, 0xD4922A, 0x9B84B8, 0xCFA48B, 0xB82D2B]
        let displayHexes: [UInt32]
        if hexes.isEmpty {
            displayHexes = (0..<min(12, effectiveCount)).map { fallbackHexes[$0 % fallbackHexes.count] }
        } else {
            displayHexes = Array(hexes.suffix(12))
        }

        let maxFillHeight: Float = 0.88
        let layerCount = displayHexes.count
        let layerHeight = min(0.11, maxFillHeight / Float(max(4, layerCount)))
        var localRng = ScenePRNG(seed: UInt64(layerCount) &* 7919 &+ 31337)

        for (index, hex) in displayHexes.enumerated() {
            let yBase = Float(index) * layerHeight
            let mat = makeSolidPBRMaterial(hex: hex, roughness: 0.36, metalness: 0.05)

            // Compacted colorful crystal crumb stratum disc
            let stratumGeo = SCNCylinder(radius: 0.338, height: CGFloat(layerHeight * 0.94))
            stratumGeo.radialSegmentCount = 24
            stratumGeo.materials = [mat]
            let stratum = SCNNode(geometry: stratumGeo)
            stratum.simdPosition = SIMD3<Float>(0.0, yBase + layerHeight * 0.48, 0.0)
            jarFillContainer.addChildNode(stratum)

            // Delicate faceted crystal nuggets peeking along the top rim of the stratum
            let nuggetCount = index == layerCount - 1 ? 6 : 2
            for _ in 0..<nuggetCount {
                let angle = localRng.range(0.0, Float.pi * 2.0)
                let radius = localRng.range(0.06, 0.24)
                let size = localRng.range(0.045, 0.082)
                let chipGeo = SCNBox(
                    width: CGFloat(size),
                    height: CGFloat(size * 0.72),
                    length: CGFloat(size * 0.88),
                    chamferRadius: CGFloat(size * 0.16)
                )
                chipGeo.materials = [mat]
                let chip = SCNNode(geometry: chipGeo)
                chip.simdPosition = SIMD3<Float>(
                    cos(angle) * radius,
                    yBase + layerHeight + size * 0.25,
                    sin(angle) * radius
                )
                chip.simdEulerAngles = SIMD3<Float>(
                    localRng.range(0, 3.14),
                    localRng.range(0, 3.14),
                    localRng.range(0, 3.14)
                )
                jarFillContainer.addChildNode(chip)
            }
        }
    }

    // MARK: - Bespoke 3D Hero Meshes for All 34 SpecimenGeometryKinds

    private func rebuildHeroSpecimen(
        specimen: ASMRSpecimen,
        quality: GraphicsQualityTier,
        preserveDebris: Bool
    ) {
        activeSpecimenID = specimen.id
        activeCrackBucket = 0
        clearChildren(of: specimenScaleNode)
        clearChildren(of: specimenRemnantNode)
        cellNodes.removeAll(keepingCapacity: true)
        cellRestPositions.removeAll(keepingCapacity: true)
        cellRestScales.removeAll(keepingCapacity: true)
        lastPoppedMask = Array(repeating: false, count: max(1, specimen.popCellCount))
        heroCarveGrooveNode = nil

        if preserveDebris == false {
            clearAllDebris()
        }

        let q = quality.qualityIndex
        let primaryMat = ProceduralASMRTextures.makeSpecimenMaterial(for: specimen, crackIntensity: 0.0, quality: q)
        let innerMat = makeSolidPBRMaterial(
            hex: specimen.innerHex,
            roughness: CGFloat(max(0.14, 0.62 - specimen.wetness * 0.42)),
            metalness: 0.02
        )
        heroPrimaryMaterial = primaryMat
        heroInnerMaterial = innerMat

        specimenScaleNode.isHidden = false
        specimenScaleNode.opacity = 1.0
        specimenScaleNode.simdScale = SIMD3<Float>(repeating: 1.0)
        specimenScaleNode.simdPosition = .zero
        specimenScaleNode.simdEulerAngles = .zero

        let root = specimenScaleNode
        var localRng = ScenePRNG(seed: UInt64(abs(specimen.id.hashValue)) ^ 0xA5A5_1357)

        switch specimen.geometryKind {
        case .frostedGrape:
            heroMeshBoundsSize = SIMD3<Float>(1.56, 1.04, 1.38)
            let frostCoatMat = makeGlassMaterial(tintHex: specimen.particleHex, transparency: 0.26, roughness: 0.34)
            frostCoatMat.writesToDepthBuffer = false

            // Hero plump emerald oval grape + 2 nestled frosted companion berries
            let berrySpecs: [(pos: SIMD3<Float>, scale: SIMD3<Float>, rot: SIMD3<Float>)] = [
                (SIMD3<Float>(0.0, 0.48, 0.05), SIMD3<Float>(0.76, 0.56, 0.62), SIMD3<Float>(0.08, 0.22, -0.10)),
                (SIMD3<Float>(-0.54, 0.36, -0.22), SIMD3<Float>(0.50, 0.40, 0.44), SIMD3<Float>(-0.12, -0.45, 0.14)),
                (SIMD3<Float>(0.52, 0.34, -0.20), SIMD3<Float>(0.48, 0.38, 0.42), SIMD3<Float>(0.10, 0.52, -0.18))
            ]
            for spec in berrySpecs {
                let berry = SCNNode(geometry: SCNSphere(radius: 1.0))
                (berry.geometry as? SCNSphere)?.segmentCount = 40
                berry.geometry?.materials = [primaryMat]
                berry.simdScale = spec.scale
                berry.simdPosition = spec.pos
                berry.simdEulerAngles = spec.rot
                root.addChildNode(berry)

                // Shimmering crystalline frost-rime outer film
                let frostShell = SCNNode(geometry: SCNSphere(radius: 1.018))
                (frostShell.geometry as? SCNSphere)?.segmentCount = 28
                frostShell.geometry?.materials = [frostCoatMat]
                frostShell.renderingOrder = 3
                frostShell.simdScale = spec.scale
                frostShell.simdPosition = spec.pos
                frostShell.simdEulerAngles = spec.rot
                root.addChildNode(frostShell)
            }

            // Sculpted woody grapevine stem + curled tendril
            let stemMat = makeSolidPBRMaterial(hex: 0x4E3A28, roughness: 0.78, metalness: 0.02)
            let mainStem = SCNNode(geometry: SCNCylinder(radius: 0.042, height: 0.56))
            mainStem.geometry?.materials = [stemMat]
            mainStem.simdPosition = SIMD3<Float>(-0.08, 0.96, -0.18)
            mainStem.simdEulerAngles = SIMD3<Float>(-0.34, 0.15, 0.32)
            root.addChildNode(mainStem)

            let capDisc = SCNNode(geometry: SCNCylinder(radius: 0.085, height: 0.04))
            capDisc.geometry?.materials = [stemMat]
            capDisc.simdPosition = SIMD3<Float>(0.0, 0.80, -0.02)
            root.addChildNode(capDisc)

            // Sparkling frost crystal flecks nestled on the grape crown
            let sparkleMat = makeSolidPBRMaterial(hex: specimen.particleHex, roughness: 0.16, metalness: 0.06)
            for _ in 0..<18 {
                let theta = localRng.range(0.0, Float.pi * 2.0)
                let phi = localRng.range(0.15, 1.05)
                let rX: Float = 0.77 * sin(phi) * cos(theta)
                let rY: Float = 0.48 + 0.57 * cos(phi)
                let rZ: Float = 0.05 + 0.63 * sin(phi) * sin(theta)
                let speck = SCNNode(geometry: SCNBox(width: 0.032, height: 0.032, length: 0.032, chamferRadius: 0.006))
                speck.geometry?.materials = [sparkleMat]
                speck.simdPosition = SIMD3<Float>(rX, rY, rZ)
                speck.simdEulerAngles = SIMD3<Float>(localRng.range(0, 3), localRng.range(0, 3), localRng.range(0, 3))
                root.addChildNode(speck)
            }

        case .crystalCube:
            heroMeshBoundsSize = SIMD3<Float>(1.24, 1.24, 1.24)
            // 16 suspended internal micro air-bubbles rendered BEFORE translucent outer ice block
            let bubbleMat = makeSolidPBRMaterial(hex: 0xEEF9FF, roughness: 0.08, metalness: 0.04)
            bubbleMat.transparency = 0.85
            for _ in 0..<16 {
                let rad = localRng.range(0.018, 0.048)
                let b = SCNNode(geometry: SCNSphere(radius: CGFloat(rad)))
                b.geometry?.materials = [bubbleMat]
                b.renderingOrder = 0
                b.simdPosition = SIMD3<Float>(
                    localRng.range(-0.34, 0.34),
                    localRng.range(0.24, 0.96),
                    localRng.range(-0.34, 0.34)
                )
                root.addChildNode(b)
            }

            // Refractive inner glacial core
            let coreGeo = SCNBox(width: 0.76, height: 0.76, length: 0.76, chamferRadius: 0.14)
            let coreMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.34, roughness: 0.14)
            coreMat.writesToDepthBuffer = false
            coreGeo.materials = [coreMat]
            let coreNode = SCNNode(geometry: coreGeo)
            coreNode.renderingOrder = 1
            coreNode.simdPosition = SIMD3<Float>(0.0, 0.60, 0.0)
            coreNode.simdEulerAngles = SIMD3<Float>(0.12, 0.36, -0.08)
            root.addChildNode(coreNode)

            // Outer hand-carved chamfered crystal ice cube rendered cleanly over bubbles & core
            let cubeGeo = SCNBox(width: 1.20, height: 1.20, length: 1.20, chamferRadius: 0.095)
            cubeGeo.chamferSegmentCount = 6
            cubeGeo.materials = [primaryMat]
            let cubeNode = SCNNode(geometry: cubeGeo)
            cubeNode.renderingOrder = 3
            cubeNode.simdPosition = SIMD3<Float>(0.0, 0.60, 0.0)
            cubeNode.simdEulerAngles = SIMD3<Float>(0.0, 0.24, 0.0)
            root.addChildNode(cubeNode)

        case .hawthornSkewer:
            heroMeshBoundsSize = SIMD3<Float>(2.10, 0.86, 0.86)
            let bambooMat = makeSolidPBRMaterial(hex: 0xC6A26B, roughness: 0.64, metalness: 0.02)
            let sugarShellMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.32, roughness: 0.04)
            sugarShellMat.writesToDepthBuffer = false
            sugarShellMat.clearCoat.contents = NSNumber(value: 1.0)
            sugarShellMat.clearCoat.intensity = 1.0

            // Slender bamboo skewer laid gracefully across the stage
            let skewer = SCNNode(geometry: SCNCylinder(radius: 0.024, height: 2.38))
            skewer.geometry?.materials = [bambooMat]
            skewer.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            skewer.simdPosition = SIMD3<Float>(-0.08, 0.36, 0.0)
            root.addChildNode(skewer)

            // 3 plump ruby-crimson candied hawthorn berries with glossy amber sugar-glass coats
            for xOff in [-0.62 as Float, 0.0 as Float, 0.62 as Float] {
                let berry = SCNNode(geometry: SCNSphere(radius: 0.33))
                (berry.geometry as? SCNSphere)?.segmentCount = 34
                berry.geometry?.materials = [primaryMat]
                berry.renderingOrder = 0
                berry.simdScale = SIMD3<Float>(0.94, 1.0, 1.0)
                berry.simdPosition = SIMD3<Float>(xOff, 0.36, 0.0)
                root.addChildNode(berry)

                let glaze = SCNNode(geometry: SCNSphere(radius: 0.355))
                (glaze.geometry as? SCNSphere)?.segmentCount = 30
                glaze.geometry?.materials = [sugarShellMat]
                glaze.renderingOrder = 3
                glaze.simdScale = SIMD3<Float>(0.96, 1.01, 1.01)
                glaze.simdPosition = SIMD3<Float>(xOff, 0.36, 0.0)
                root.addChildNode(glaze)
            }

            // Delicate spun-sugar amber drip base fillet under the berries
            let drip = SCNNode(geometry: SCNCylinder(radius: 0.16, height: 0.028))
            drip.geometry?.materials = [sugarShellMat]
            drip.simdPosition = SIMD3<Float>(0.0, 0.015, 0.16)
            root.addChildNode(drip)

        case .honeycombHex:
            heroMeshBoundsSize = SIMD3<Float>(1.90, 0.64, 1.70)
            // Foundation beeswax base slab
            let baseSlabGeo = SCNCylinder(radius: 0.96, height: 0.24)
            baseSlabGeo.radialSegmentCount = 6
            baseSlabGeo.materials = [primaryMat]
            let baseSlab = SCNNode(geometry: baseSlabGeo)
            baseSlab.simdPosition = SIMD3<Float>(0.0, 0.12, 0.0)
            root.addChildNode(baseSlab)

            // 19 individual hexagonal honey-filled cells (1 center + 6 inner + 12 outer ring)
            let hexOffsets = buildHexLattice19(spacing: 0.345)
            let honeyMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.78, roughness: 0.06)
            honeyMat.clearCoat.contents = NSNumber(value: 1.0)
            honeyMat.clearCoat.intensity = 1.0

            let targetCount = max(1, min(hexOffsets.count, specimen.popCellCount))
            for i in 0..<targetCount {
                let offset = hexOffsets[i]
                let cellGroup = SCNNode()
                cellGroup.simdPosition = SIMD3<Float>(offset.x, 0.24, offset.y)

                // Hexagonal beeswax rim wall
                let hexRimGeo = SCNCylinder(radius: 0.185, height: 0.28)
                hexRimGeo.radialSegmentCount = 6
                hexRimGeo.materials = [primaryMat]
                let hexRim = SCNNode(geometry: hexRimGeo)
                hexRim.simdPosition = SIMD3<Float>(0.0, 0.14, 0.0)
                cellGroup.addChildNode(hexRim)

                // Glossy golden honey meniscus cap
                let capGeo = SCNCylinder(radius: 0.155, height: 0.055)
                capGeo.radialSegmentCount = 6
                capGeo.materials = [honeyMat]
                let cap = SCNNode(geometry: capGeo)
                cap.simdPosition = SIMD3<Float>(0.0, 0.285, 0.0)
                cellGroup.addChildNode(cap)

                root.addChildNode(cellGroup)
                registerPopCellNode(cellGroup)
            }

            // Glossy honey puddle glaze hugging the comb corner
            let puddle = SCNNode(geometry: SCNCylinder(radius: 0.34, height: 0.022))
            puddle.geometry?.materials = [honeyMat]
            puddle.simdPosition = SIMD3<Float>(0.76, 0.012, 0.56)
            root.addChildNode(puddle)

        case .chocolateDome:
            heroMeshBoundsSize = SIMD3<Float>(1.48, 0.86, 1.48)
            // Dark cacao sable base biscuit
            let baseMat = makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.68, metalness: 0.02)
            let biscuit = SCNNode(geometry: SCNCylinder(radius: 0.74, height: 0.12))
            biscuit.geometry?.materials = [baseMat]
            biscuit.simdPosition = SIMD3<Float>(0.0, 0.06, 0.0)
            root.addChildNode(biscuit)

            // Tempered matcha couverture dome
            let dome = SCNNode(geometry: SCNSphere(radius: 0.70))
            (dome.geometry as? SCNSphere)?.segmentCount = 44
            dome.geometry?.materials = [primaryMat]
            dome.simdScale = SIMD3<Float>(1.0, 0.78, 1.0)
            dome.simdPosition = SIMD3<Float>(0.0, 0.38, 0.0)
            root.addChildNode(dome)

            // Delicate edible gold-leaf ribbon resting across the crown
            let goldLeafMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)
            let leafRibbon = SCNNode(geometry: SCNBox(width: 0.26, height: 0.012, length: 0.09, chamferRadius: 0.004))
            leafRibbon.geometry?.materials = [goldLeafMat]
            leafRibbon.simdPosition = SIMD3<Float>(0.04, 0.925, 0.02)
            leafRibbon.simdEulerAngles = SIMD3<Float>(0.06, 0.42, -0.05)
            root.addChildNode(leafRibbon)

        case .powderCompact:
            heroMeshBoundsSize = SIMD3<Float>(1.56, 0.44, 1.56)
            let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)

            // Persistent luxury antique brass compact pan (remains on tray even after powder shatters!)
            let panBase = SCNNode(geometry: SCNCylinder(radius: 0.80, height: 0.16))
            panBase.geometry?.materials = [brassMat]
            panBase.simdPosition = SIMD3<Float>(0.0, 0.08, 0.0)
            specimenRemnantNode.addChildNode(panBase)

            let panRim = SCNNode(geometry: SCNTorus(ringRadius: 0.78, pipeRadius: 0.042))
            panRim.geometry?.materials = [brassMat]
            panRim.simdPosition = SIMD3<Float>(0.0, 0.17, 0.0)
            specimenRemnantNode.addChildNode(panRim)

            // Velvety baked mineral powder dome inside the pan
            let cake = SCNNode(geometry: SCNSphere(radius: 0.73))
            (cake.geometry as? SCNSphere)?.segmentCount = 42
            cake.geometry?.materials = [primaryMat]
            cake.simdScale = SIMD3<Float>(1.0, 0.34, 1.0)
            cake.simdPosition = SIMD3<Float>(0.0, 0.17, 0.0)
            root.addChildNode(cake)

            // Subtle embossed concentric ripple ring on baked powder
            let embossRing = SCNNode(geometry: SCNTorus(ringRadius: 0.44, pipeRadius: 0.018))
            embossRing.geometry?.materials = [primaryMat]
            embossRing.simdPosition = SIMD3<Float>(0.0, 0.37, 0.0)
            root.addChildNode(embossRing)

        case .cremeBruleeDish:
            heroMeshBoundsSize = SIMD3<Float>(1.68, 0.62, 1.68)
            let porcelainMat = makeSolidPBRMaterial(hex: 0xEAE4D8, roughness: 0.18, metalness: 0.02)

            // Persistent fluted ceramic ramekin stays on tray while caramel crust shatters!
            let dishWall = SCNNode(geometry: SCNTube(innerRadius: 0.72, outerRadius: 0.83, height: 0.56))
            (dishWall.geometry as? SCNTube)?.radialSegmentCount = 36
            dishWall.geometry?.materials = [porcelainMat]
            dishWall.simdPosition = SIMD3<Float>(0.0, 0.28, 0.0)
            specimenRemnantNode.addChildNode(dishWall)

            let dishBottom = SCNNode(geometry: SCNCylinder(radius: 0.80, height: 0.08))
            dishBottom.geometry?.materials = [porcelainMat]
            dishBottom.simdPosition = SIMD3<Float>(0.0, 0.04, 0.0)
            specimenRemnantNode.addChildNode(dishBottom)

            // Exterior vertical porcelain flutes
            for idx in 0..<24 {
                let angle = (Float(idx) / 24.0) * Float.pi * 2.0
                let rib = SCNNode(geometry: SCNCylinder(radius: 0.024, height: 0.48))
                rib.geometry?.materials = [porcelainMat]
                rib.simdPosition = SIMD3<Float>(cos(angle) * 0.825, 0.27, sin(angle) * 0.825)
                specimenRemnantNode.addChildNode(rib)
            }

            // Silky vanilla bean custard bed inside the ramekin
            let custard = SCNNode(geometry: SCNCylinder(radius: 0.72, height: 0.38))
            custard.geometry?.materials = [innerMat]
            custard.simdPosition = SIMD3<Float>(0.0, 0.26, 0.0)
            specimenRemnantNode.addChildNode(custard)

            // Mirror-hard torched amber caramel crust disc (this shatters!)
            let crust = SCNNode(geometry: SCNCylinder(radius: 0.715, height: 0.075))
            (crust.geometry as? SCNCylinder)?.radialSegmentCount = 40
            crust.geometry?.materials = [primaryMat]
            crust.simdPosition = SIMD3<Float>(0.0, 0.495, 0.0)
            root.addChildNode(crust)

            // Subtle torched sugar blisters on caramel crust
            let blisterMat = makeSolidPBRMaterial(hex: 0x6B3210, roughness: 0.14, metalness: 0.02)
            for _ in 0..<10 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.08, 0.56)
                let b = SCNNode(geometry: SCNSphere(radius: CGFloat(localRng.range(0.025, 0.048))))
                b.geometry?.materials = [blisterMat]
                b.simdScale = SIMD3<Float>(1.0, 0.35, 1.0)
                b.simdPosition = SIMD3<Float>(cos(a) * r, 0.532, sin(a) * r)
                root.addChildNode(b)
            }

        case .baguetteLoaf:
            heroMeshBoundsSize = SIMD3<Float>(2.12, 0.58, 0.72)
            // Classic elongated hearth sourdough baguette along X
            let loaf = SCNNode(geometry: SCNCapsule(capRadius: 0.33, height: 2.12))
            (loaf.geometry as? SCNCapsule)?.radialSegmentCount = 32
            loaf.geometry?.materials = [primaryMat]
            loaf.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            loaf.simdScale = SIMD3<Float>(0.84, 1.0, 1.08)
            loaf.simdPosition = SIMD3<Float>(0.0, 0.28, 0.0)
            root.addChildNode(loaf)

            // 4 diagonal blistered baker's slashes ("grignes") along the crust
            for i in 0..<4 {
                let xPos = -0.62 + Float(i) * 0.41
                let slash = SCNNode(geometry: SCNCapsule(capRadius: 0.055, height: 0.38))
                slash.geometry?.materials = [innerMat]
                slash.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.48, 0.0)
                slash.simdScale = SIMD3<Float>(1.0, 0.42, 1.0)
                slash.simdPosition = SIMD3<Float>(xPos, 0.54, 0.0)
                root.addChildNode(slash)
            }

        case .saltBlock:
            heroMeshBoundsSize = SIMD3<Float>(1.64, 0.92, 1.24)
            // Compacted mineral sea-salt plinth base
            let base = SCNNode(geometry: SCNBox(width: 1.56, height: 0.46, length: 1.16, chamferRadius: 0.04))
            base.geometry?.materials = [primaryMat]
            base.simdPosition = SIMD3<Float>(0.0, 0.23, 0.0)
            root.addChildNode(base)

            // 9 stepped Maldon crystal salt pyramids crowning the block
            let crystalMat = makeGlassMaterial(tintHex: specimen.particleHex, transparency: 0.84, roughness: 0.14)
            for i in 0..<9 {
                let col = Float(i % 3) - 1.0
                let row = Float(i / 3) - 1.0
                let w = localRng.range(0.32, 0.46)
                let h = localRng.range(0.26, 0.46)
                let pyr = SCNNode(geometry: SCNPyramid(width: CGFloat(w), height: CGFloat(h), length: CGFloat(w)))
                pyr.geometry?.materials = [crystalMat]
                pyr.simdPosition = SIMD3<Float>(
                    col * 0.44 + localRng.range(-0.05, 0.05),
                    0.45,
                    row * 0.32 + localRng.range(-0.04, 0.04)
                )
                pyr.simdEulerAngles = SIMD3<Float>(
                    localRng.range(-0.10, 0.10),
                    localRng.range(0.0, 0.78),
                    localRng.range(-0.10, 0.10)
                )
                root.addChildNode(pyr)
            }

        case .mapleLeaf:
            heroMeshBoundsSize = SIMD3<Float>(1.82, 0.34, 1.72)
            // Sculpted 5-lobed Kyoto autumn maple leaf via clean beveled SCNShape
            let leafShape = makeMapleLeafShape()
            leafShape.materials = [primaryMat]
            let leafNode = SCNNode(geometry: leafShape)
            leafNode.simdEulerAngles = SIMD3<Float>(-Float.pi * 0.5 + 0.12, 0.18, 0.05)
            leafNode.simdPosition = SIMD3<Float>(0.0, 0.15, 0.08)
            root.addChildNode(leafNode)

            // Delicate woody petiole stem & radiating dry leaf veins
            let veinMat = makeSolidPBRMaterial(hex: 0x6E2418, roughness: 0.80, metalness: 0.0)
            let petiole = SCNNode(geometry: SCNCylinder(radius: 0.022, height: 0.52))
            petiole.geometry?.materials = [veinMat]
            petiole.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5 - 0.12, 0.18, 0.0)
            petiole.simdPosition = SIMD3<Float>(-0.06, 0.07, 0.72)
            root.addChildNode(petiole)

            for angle in [-1.05 as Float, -0.52, 0.0, 0.52, 1.05] {
                let vein = SCNNode(geometry: SCNCylinder(radius: 0.012, height: 0.68))
                vein.geometry?.materials = [veinMat]
                vein.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, angle + 0.18, 0.0)
                vein.simdPosition = SIMD3<Float>(sin(angle) * 0.28, 0.17, 0.06 - cos(angle) * 0.28)
                root.addChildNode(vein)
            }

        case .bubbleSheet:
            heroMeshBoundsSize = SIMD3<Float>(1.96, 0.34, 1.96)
            // Translucent polymer backing sheet resting flush on the studio tray
            let sheetMat = makeGlassMaterial(tintHex: specimen.primaryHex, transparency: 0.42, roughness: 0.16)
            let sheet = SCNNode(geometry: SCNBox(width: 1.96, height: 0.036, length: 1.96, chamferRadius: 0.012))
            sheet.geometry?.materials = [sheetMat]
            sheet.simdPosition = SIMD3<Float>(0.0, 0.018, 0.0)
            root.addChildNode(sheet)

            // 5x5 matrix of 25 individual indexed glossy translucent air bubbles
            let count = max(1, min(25, specimen.popCellCount))
            let cols = 5
            let spacing: Float = 0.355
            for idx in 0..<count {
                let row = idx / cols
                let col = idx % cols
                let x = (Float(col) - 2.0) * spacing
                let z = (Float(row) - 2.0) * spacing

                let dome = SCNNode(geometry: SCNSphere(radius: 0.145))
                (dome.geometry as? SCNSphere)?.segmentCount = 24
                let cellMat = primaryMat.copy() as? SCNMaterial ?? primaryMat
                cellMat.transparency = 0.72
                cellMat.clearCoat.contents = NSNumber(value: 0.9)
                cellMat.clearCoat.intensity = 1.0
                dome.geometry?.materials = [cellMat]
                dome.simdScale = SIMD3<Float>(1.0, 0.72, 1.0)
                dome.simdPosition = SIMD3<Float>(x, 0.04, z)
                root.addChildNode(dome)
                registerPopCellNode(dome)
            }

        case .sandBrick:
            heroMeshBoundsSize = SIMD3<Float>(1.86, 0.88, 1.16)
            let brick = SCNNode(geometry: SCNBox(width: 1.84, height: 0.86, length: 1.14, chamferRadius: 0.036))
            brick.geometry?.materials = [primaryMat]
            brick.simdPosition = SIMD3<Float>(0.0, 0.43, 0.0)
            root.addChildNode(brick)

            // Subtle stepped sand apron resting around base perimeter
            let apron = SCNNode(geometry: SCNBox(width: 1.92, height: 0.045, length: 1.22, chamferRadius: 0.02))
            apron.geometry?.materials = [innerMat]
            apron.simdPosition = SIMD3<Float>(0.0, 0.022, 0.0)
            root.addChildNode(apron)

        case .strawberry:
            heroMeshBoundsSize = SIMD3<Float>(1.18, 1.16, 1.18)
            // Tapered frosted ruby strawberry body (blended lower cone + upper shoulder sphere)
            let bodyUpper = SCNNode(geometry: SCNSphere(radius: 0.56))
            (bodyUpper.geometry as? SCNSphere)?.segmentCount = 38
            bodyUpper.geometry?.materials = [primaryMat]
            bodyUpper.simdScale = SIMD3<Float>(1.0, 0.88, 1.0)
            bodyUpper.simdPosition = SIMD3<Float>(0.0, 0.52, 0.0)
            root.addChildNode(bodyUpper)

            let bodyTip = SCNNode(geometry: SCNCone(topRadius: 0.06, bottomRadius: 0.52, height: 0.78))
            (bodyTip.geometry as? SCNCone)?.radialSegmentCount = 36
            bodyTip.geometry?.materials = [primaryMat]
            bodyTip.simdPosition = SIMD3<Float>(0.0, 0.72, 0.0)
            root.addChildNode(bodyTip)

            // Recessed golden micro-seeds (achenes)
            let seedMat = makeSolidPBRMaterial(hex: 0xDFC47C, roughness: 0.45, metalness: 0.04)
            for idx in 0..<24 {
                let row = Float(idx / 8)
                let angle = (Float(idx % 8) / 8.0) * Float.pi * 2.0 + row * 0.35
                let y = 0.28 + row * 0.24
                let rad = 0.54 - row * 0.13
                let seed = SCNNode(geometry: SCNSphere(radius: 0.022))
                seed.geometry?.materials = [seedMat]
                seed.simdPosition = SIMD3<Float>(cos(angle) * rad, y, sin(angle) * rad)
                root.addChildNode(seed)
            }

            // Fresh green 6-leaf calyx crown at the base shoulder
            let calyxMat = makeSolidPBRMaterial(hex: 0x3D7A42, roughness: 0.62, metalness: 0.02)
            for i in 0..<6 {
                let angle = (Float(i) / 6.0) * Float.pi * 2.0
                let leaf = SCNNode(geometry: SCNPyramid(width: 0.22, height: 0.40, length: 0.05))
                leaf.geometry?.materials = [calyxMat]
                leaf.simdEulerAngles = SIMD3<Float>(1.32, angle, 0.0)
                leaf.simdPosition = SIMD3<Float>(cos(angle) * 0.30, 0.14, sin(angle) * 0.30)
                root.addChildNode(leaf)
            }

        case .berryCluster:
            heroMeshBoundsSize = SIMD3<Float>(1.66, 0.62, 1.66)
            let calyxMat = makeSolidPBRMaterial(hex: 0x242A48, roughness: 0.72, metalness: 0.02)
            let count = max(1, min(16, specimen.popCellCount))
            let cols = 4
            let spacing: Float = 0.38
            for idx in 0..<count {
                let row = idx / cols
                let col = idx % cols
                let jitterX = localRng.range(-0.035, 0.035)
                let jitterZ = localRng.range(-0.035, 0.035)
                let x = (Float(col) - 1.5) * spacing + jitterX
                let z = (Float(row) - 1.5) * spacing + jitterZ
                let isCenter = (row == 1 || row == 2) && (col == 1 || col == 2)
                let y: Float = isCenter ? 0.26 : 0.20

                let berryGroup = SCNNode()
                berryGroup.simdPosition = SIMD3<Float>(x, y, z)

                let sphere = SCNNode(geometry: SCNSphere(radius: 0.185))
                (sphere.geometry as? SCNSphere)?.segmentCount = 24
                sphere.geometry?.materials = [primaryMat]
                sphere.simdScale = SIMD3<Float>(1.04, 0.88, 1.04)
                berryGroup.addChildNode(sphere)

                let crown = SCNNode(geometry: SCNTorus(ringRadius: 0.048, pipeRadius: 0.014))
                crown.geometry?.materials = [calyxMat]
                crown.simdPosition = SIMD3<Float>(0.0, 0.155, 0.0)
                berryGroup.addChildNode(crown)

                root.addChildNode(berryGroup)
                registerPopCellNode(berryGroup)
            }

        case .passionfruit:
            heroMeshBoundsSize = SIMD3<Float>(1.38, 0.66, 1.38)
            // Deep plum-burgundy outer shell bowl
            let shell = SCNNode(geometry: SCNSphere(radius: 0.68))
            (shell.geometry as? SCNSphere)?.segmentCount = 38
            shell.geometry?.materials = [primaryMat]
            shell.simdScale = SIMD3<Float>(1.0, 0.56, 1.0)
            shell.simdPosition = SIMD3<Float>(0.0, 0.34, 0.0)
            root.addChildNode(shell)

            // Pale botanical pith ring
            let pithMat = makeSolidPBRMaterial(hex: 0xEADCC8, roughness: 0.72, metalness: 0.0)
            let pith = SCNNode(geometry: SCNTorus(ringRadius: 0.60, pipeRadius: 0.055))
            pith.geometry?.materials = [pithMat]
            pith.simdPosition = SIMD3<Float>(0.0, 0.54, 0.0)
            root.addChildNode(pith)

            // Frozen golden sorbet pool
            let sorbetMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.88, roughness: 0.14)
            let sorbet = SCNNode(geometry: SCNCylinder(radius: 0.57, height: 0.12))
            sorbet.geometry?.materials = [sorbetMat]
            sorbet.simdPosition = SIMD3<Float>(0.0, 0.52, 0.0)
            root.addChildNode(sorbet)

            // 14 glossy crunchy dark passionfruit seeds suspended in sorbet
            let seedMat = makeSolidPBRMaterial(hex: 0x261B16, roughness: 0.20, metalness: 0.05)
            for _ in 0..<14 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.06, 0.44)
                let seed = SCNNode(geometry: SCNSphere(radius: 0.042))
                seed.geometry?.materials = [seedMat]
                seed.simdScale = SIMD3<Float>(1.3, 0.55, 0.85)
                seed.simdPosition = SIMD3<Float>(cos(a) * r, 0.582, sin(a) * r)
                seed.simdEulerAngles = SIMD3<Float>(0.0, localRng.range(0, 3.14), 0.0)
                root.addChildNode(seed)
            }

        case .iciclePrism:
            heroMeshBoundsSize = SIMD3<Float>(1.95, 0.92, 0.86)
            // Dramatic angled hexagonal glacial crystal spire + 2 companion prisms
            let mainPrism = SCNNode(geometry: SCNCylinder(radius: 0.24, height: 1.72))
            (mainPrism.geometry as? SCNCylinder)?.radialSegmentCount = 6
            mainPrism.geometry?.materials = [primaryMat]
            mainPrism.simdEulerAngles = SIMD3<Float>(0.0, 0.12, Float.pi * 0.5 - 0.18)
            mainPrism.simdPosition = SIMD3<Float>(-0.06, 0.40, 0.0)
            root.addChildNode(mainPrism)

            let spireTip = SCNNode(geometry: SCNCone(topRadius: 0.015, bottomRadius: 0.24, height: 0.52))
            (spireTip.geometry as? SCNCone)?.radialSegmentCount = 6
            spireTip.geometry?.materials = [primaryMat]
            spireTip.simdEulerAngles = SIMD3<Float>(0.0, 0.12, -Float.pi * 0.5 - 0.18)
            spireTip.simdPosition = SIMD3<Float>(1.04, 0.60, -0.02)
            root.addChildNode(spireTip)

            let sidePrism = SCNNode(geometry: SCNCylinder(radius: 0.14, height: 0.96))
            (sidePrism.geometry as? SCNCylinder)?.radialSegmentCount = 6
            sidePrism.geometry?.materials = [primaryMat]
            sidePrism.simdEulerAngles = SIMD3<Float>(0.18, -0.28, Float.pi * 0.5 - 0.28)
            sidePrism.simdPosition = SIMD3<Float>(-0.24, 0.24, 0.26)
            root.addChildNode(sidePrism)

        case .honeyJelly:
            heroMeshBoundsSize = SIMD3<Float>(1.14, 1.18, 1.14)
            let jellyMat = primaryMat
            jellyMat.transparency = 0.78
            jellyMat.clearCoat.contents = NSNumber(value: 1.0)
            jellyMat.clearCoat.intensity = 1.0

            // Suspended golden honey air beads rendered BEFORE translucent outer amber column
            let bubbleMat = makeSolidPBRMaterial(hex: specimen.particleHex, roughness: 0.10, metalness: 0.0)
            bubbleMat.transparency = 0.84
            for _ in 0..<12 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.05, 0.36)
                let b = SCNNode(geometry: SCNSphere(radius: CGFloat(localRng.range(0.022, 0.052))))
                b.geometry?.materials = [bubbleMat]
                b.renderingOrder = 0
                b.simdPosition = SIMD3<Float>(cos(a) * r, localRng.range(0.18, 0.92), sin(a) * r)
                root.addChildNode(b)
            }

            let col = SCNNode(geometry: SCNCylinder(radius: 0.54, height: 1.02))
            (col.geometry as? SCNCylinder)?.radialSegmentCount = 36
            col.geometry?.materials = [jellyMat]
            col.renderingOrder = 3
            col.simdPosition = SIMD3<Float>(0.0, 0.51, 0.0)
            root.addChildNode(col)

            let meniscus = SCNNode(geometry: SCNSphere(radius: 0.54))
            meniscus.geometry?.materials = [jellyMat]
            meniscus.renderingOrder = 3
            meniscus.simdScale = SIMD3<Float>(1.0, 0.26, 1.0)
            meniscus.simdPosition = SIMD3<Float>(0.0, 1.00, 0.0)
            root.addChildNode(meniscus)

        case .kohakutouJewel:
            heroMeshBoundsSize = SIMD3<Float>(1.72, 0.94, 1.38)
            // 5 hand-cut Japanese crystal candy gem prisms
            let gemSpecs: [(pos: SIMD3<Float>, size: SIMD3<Float>, rot: SIMD3<Float>, sides: Int)] = [
                (SIMD3<Float>(0.0, 0.44, 0.0), SIMD3<Float>(0.42, 0.88, 0.42), SIMD3<Float>(0.10, 0.25, -0.14), 6),
                (SIMD3<Float>(-0.52, 0.34, 0.16), SIMD3<Float>(0.34, 0.68, 0.34), SIMD3<Float>(-0.18, 0.72, 0.28), 5),
                (SIMD3<Float>(0.54, 0.32, -0.12), SIMD3<Float>(0.32, 0.66, 0.32), SIMD3<Float>(0.22, -0.45, -0.32), 6),
                (SIMD3<Float>(-0.14, 0.26, -0.44), SIMD3<Float>(0.28, 0.54, 0.28), SIMD3<Float>(-0.30, 0.12, 0.10), 5),
                (SIMD3<Float>(0.24, 0.22, 0.42), SIMD3<Float>(0.26, 0.46, 0.26), SIMD3<Float>(0.26, 0.90, 0.18), 6)
            ]
            for g in gemSpecs {
                let cyl = SCNCylinder(radius: CGFloat(g.size.x), height: CGFloat(g.size.y))
                cyl.radialSegmentCount = g.sides
                cyl.materials = [primaryMat]
                let node = SCNNode(geometry: cyl)
                node.simdPosition = g.pos
                node.simdEulerAngles = g.rot
                root.addChildNode(node)
            }

        case .macaron:
            heroMeshBoundsSize = SIMD3<Float>(1.42, 0.78, 1.42)
            // Lower meringue shell + lacy foot collar ("pied")
            let bottomShell = SCNNode(geometry: SCNSphere(radius: 0.68))
            bottomShell.geometry?.materials = [primaryMat]
            bottomShell.simdScale = SIMD3<Float>(1.0, 0.34, 1.0)
            bottomShell.simdPosition = SIMD3<Float>(0.0, 0.18, 0.0)
            root.addChildNode(bottomShell)

            let bottomFoot = SCNNode(geometry: SCNTorus(ringRadius: 0.63, pipeRadius: 0.055))
            bottomFoot.geometry?.materials = [primaryMat]
            bottomFoot.simdPosition = SIMD3<Float>(0.0, 0.26, 0.0)
            root.addChildNode(bottomFoot)

            // Lush salted-caramel buttercream filling
            let filling = SCNNode(geometry: SCNCylinder(radius: 0.64, height: 0.19))
            filling.geometry?.materials = [innerMat]
            filling.simdPosition = SIMD3<Float>(0.0, 0.38, 0.0)
            root.addChildNode(filling)

            // Upper lacy foot collar + smooth glossy meringue dome
            let topFoot = SCNNode(geometry: SCNTorus(ringRadius: 0.63, pipeRadius: 0.055))
            topFoot.geometry?.materials = [primaryMat]
            topFoot.simdPosition = SIMD3<Float>(0.0, 0.49, 0.0)
            root.addChildNode(topFoot)

            let topShell = SCNNode(geometry: SCNSphere(radius: 0.68))
            (topShell.geometry as? SCNSphere)?.segmentCount = 42
            topShell.geometry?.materials = [primaryMat]
            topShell.simdScale = SIMD3<Float>(1.0, 0.38, 1.0)
            topShell.simdPosition = SIMD3<Float>(0.0, 0.54, 0.0)
            root.addChildNode(topShell)

        case .croissant:
            heroMeshBoundsSize = SIMD3<Float>(2.04, 0.68, 1.18)
            // 7 progressively overlapping laminated butter pastry crescent segments
            let radii: [Float] = [0.16, 0.24, 0.32, 0.37, 0.32, 0.24, 0.16]
            for (idx, r) in radii.enumerated() {
                let t = (Float(idx) / 6.0) * 2.0 - 1.0  // -1...1
                let x = t * 0.86
                let z = (t * t) * 0.38 - 0.14
                let seg = SCNNode(geometry: SCNSphere(radius: CGFloat(r)))
                (seg.geometry as? SCNSphere)?.segmentCount = 28
                seg.geometry?.materials = [primaryMat]
                seg.simdScale = SIMD3<Float>(0.92, 0.86, 1.18)
                seg.simdPosition = SIMD3<Float>(x, r * 0.84, z)
                seg.simdEulerAngles = SIMD3<Float>(0.0, -t * 0.65, 0.0)
                root.addChildNode(seg)
            }

        case .cacaoBar:
            heroMeshBoundsSize = SIMD3<Float>(1.94, 0.36, 1.20)
            // Solid dark chocolate base tablet
            let slab = SCNNode(geometry: SCNBox(width: 1.92, height: 0.20, length: 1.18, chamferRadius: 0.025))
            slab.geometry?.materials = [primaryMat]
            slab.simdPosition = SIMD3<Float>(0.0, 0.10, 0.0)
            root.addChildNode(slab)

            // 3x2 embossed beveled snap squares
            for row in 0..<2 {
                for col in 0..<3 {
                    let x = (Float(col) - 1.0) * 0.60
                    let z = (Float(row) - 0.5) * 0.54
                    let square = SCNNode(geometry: SCNBox(width: 0.52, height: 0.14, length: 0.46, chamferRadius: 0.032))
                    square.geometry?.materials = [primaryMat]
                    square.simdPosition = SIMD3<Float>(x, 0.24, z)
                    root.addChildNode(square)
                }
            }

        case .mangoSlices:
            heroMeshBoundsSize = SIMD3<Float>(1.88, 0.54, 1.36)
            // Fan of 5 crisp porous freeze-dried golden mango wedges
            for i in 0..<5 {
                let t = Float(i) - 2.0
                let wedge = SCNNode(geometry: SCNBox(width: 0.92, height: 0.11, length: 0.46, chamferRadius: 0.045))
                wedge.geometry?.materials = [primaryMat]
                wedge.simdPosition = SIMD3<Float>(t * 0.26, 0.14 + abs(t) * 0.03, t * 0.10)
                wedge.simdEulerAngles = SIMD3<Float>(0.10, t * 0.24, -0.18 + t * 0.06)
                root.addChildNode(wedge)
            }

        case .chalkBlock:
            heroMeshBoundsSize = SIMD3<Float>(1.28, 1.18, 1.28)
            let chalk = SCNNode(geometry: SCNBox(width: 1.24, height: 1.16, length: 1.24, chamferRadius: 0.032))
            chalk.geometry?.materials = [primaryMat]
            chalk.simdPosition = SIMD3<Float>(0.0, 0.58, 0.0)
            root.addChildNode(chalk)

            // Subtle matte chalk dust ring around base
            let dustMat = makeSolidPBRMaterial(hex: specimen.particleHex, roughness: 0.98, metalness: 0.0)
            dustMat.transparency = 0.55
            let halo = SCNNode(geometry: SCNCylinder(radius: 0.84, height: 0.014))
            halo.geometry?.materials = [dustMat]
            halo.simdPosition = SIMD3<Float>(0.0, 0.008, 0.0)
            root.addChildNode(halo)

        case .porcelainBowl:
            heroMeshBoundsSize = SIMD3<Float>(1.64, 0.78, 1.64)
            // Authentic open hollow thin-walled eggshell porcelain teabowl (layered flared frustum rings)
            let footRing = SCNNode(geometry: SCNTube(innerRadius: 0.34, outerRadius: 0.42, height: 0.08))
            (footRing.geometry as? SCNTube)?.radialSegmentCount = 40
            footRing.geometry?.materials = [makeSolidPBRMaterial(hex: 0xD4CEC2, roughness: 0.82, metalness: 0.0)]
            footRing.simdPosition = SIMD3<Float>(0.0, 0.04, 0.0)
            root.addChildNode(footRing)

            let floorDisc = SCNNode(geometry: SCNCylinder(radius: 0.40, height: 0.045))
            floorDisc.geometry?.materials = [primaryMat]
            floorDisc.simdPosition = SIMD3<Float>(0.0, 0.09, 0.0)
            root.addChildNode(floorDisc)

            // 7 thin stepped flared hollow wall tiers forming a continuous silky open ceramic bowl
            let tiers: [(rIn: CGFloat, rOut: CGFloat, y: Float, h: CGFloat)] = [
                (0.40, 0.445, 0.14, 0.11),
                (0.47, 0.515, 0.23, 0.11),
                (0.55, 0.592, 0.33, 0.11),
                (0.62, 0.660, 0.43, 0.11),
                (0.68, 0.718, 0.53, 0.11),
                (0.73, 0.766, 0.63, 0.11),
                (0.76, 0.794, 0.72, 0.09)
            ]
            for tier in tiers {
                let wall = SCNNode(geometry: SCNTube(innerRadius: tier.rIn, outerRadius: tier.rOut, height: tier.h))
                (wall.geometry as? SCNTube)?.radialSegmentCount = 44
                wall.geometry?.materials = [primaryMat]
                wall.simdPosition = SIMD3<Float>(0.0, tier.y, 0.0)
                root.addChildNode(wall)
            }

            // Delicate translucent celadon-tinted glazed rim lip
            let rim = SCNNode(geometry: SCNTorus(ringRadius: 0.777, pipeRadius: 0.020))
            rim.geometry?.materials = [innerMat]
            rim.simdPosition = SIMD3<Float>(0.0, 0.768, 0.0)
            root.addChildNode(rim)

        case .quartzGeode:
            heroMeshBoundsSize = SIMD3<Float>(1.68, 1.06, 1.48)
            // Rough dark volcanic basalt outer geode rind cradle
            let rockMat = makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.88, metalness: 0.04)
            let rind = SCNNode(geometry: SCNSphere(radius: 0.82))
            (rind.geometry as? SCNSphere)?.segmentCount = 24
            rind.geometry?.materials = [rockMat]
            rind.simdScale = SIMD3<Float>(1.04, 0.54, 0.92)
            rind.simdPosition = SIMD3<Float>(0.0, 0.38, 0.0)
            root.addChildNode(rind)

            // 13 glistening rose-quartz crystal spires bristling out of the open geode heart
            let quartzMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.84, roughness: 0.10)
            quartzMat.clearCoat.contents = NSNumber(value: 0.85)
            quartzMat.clearCoat.intensity = 1.0

            for i in 0..<13 {
                let angle = (Float(i) / 13.0) * Float.pi * 2.0
                let ringRad: Float = i == 0 ? 0.0 : localRng.range(0.14, 0.48)
                let spireH = i == 0 ? Float(0.68) : localRng.range(0.32, 0.62)
                let spireR = i == 0 ? Float(0.14) : localRng.range(0.07, 0.12)

                let crystal = SCNNode(geometry: SCNCylinder(radius: CGFloat(spireR), height: CGFloat(spireH)))
                (crystal.geometry as? SCNCylinder)?.radialSegmentCount = 6
                crystal.geometry?.materials = [quartzMat]
                crystal.simdPosition = SIMD3<Float>(
                    cos(angle) * ringRad,
                    0.50 + spireH * 0.34,
                    sin(angle) * ringRad * 0.86
                )
                crystal.simdEulerAngles = SIMD3<Float>(
                    sin(angle) * 0.32,
                    angle,
                    -cos(angle) * 0.32
                )
                root.addChildNode(crystal)
            }

        case .wetClayBrick:
            heroMeshBoundsSize = SIMD3<Float>(1.80, 0.88, 1.10)
            let clay = SCNNode(geometry: SCNBox(width: 1.78, height: 0.86, length: 1.08, chamferRadius: 0.07))
            clay.geometry?.materials = [primaryMat]
            clay.simdPosition = SIMD3<Float>(0.0, 0.43, 0.0)
            root.addChildNode(clay)

            // Subtle sculptor's wire-cut top striations
            for i in -3...3 {
                let rib = SCNNode(geometry: SCNCylinder(radius: 0.014, height: 1.02))
                rib.geometry?.materials = [innerMat]
                rib.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.0, 0.0)
                rib.simdPosition = SIMD3<Float>(Float(i) * 0.22, 0.862, 0.0)
                root.addChildNode(rib)
            }

        case .soapBar:
            heroMeshBoundsSize = SIMD3<Float>(1.88, 0.68, 1.14)
            let bar = SCNNode(geometry: SCNBox(width: 1.86, height: 0.66, length: 1.12, chamferRadius: 0.065))
            bar.geometry?.materials = [primaryMat]
            bar.simdPosition = SIMD3<Float>(0.0, 0.33, 0.0)
            root.addChildNode(bar)

            // Embossed Provence atelier border panel on soap top
            let topPad = SCNNode(geometry: SCNBox(width: 1.48, height: 0.036, length: 0.78, chamferRadius: 0.015))
            topPad.geometry?.materials = [primaryMat]
            topPad.simdPosition = SIMD3<Float>(0.0, 0.668, 0.0)
            root.addChildNode(topPad)

            // Dynamic carving trough revealed smoothly as shavingsCurled rises
            let groove = SCNNode(geometry: SCNBox(width: 1.56, height: 0.04, length: 0.34, chamferRadius: 0.015))
            groove.geometry?.materials = [innerMat]
            groove.simdPosition = SIMD3<Float>(0.0, 0.675, 0.0)
            groove.opacity = 0.0
            root.addChildNode(groove)
            heroCarveGrooveNode = groove

        case .cucumber:
            heroMeshBoundsSize = SIMD3<Float>(2.16, 0.58, 0.58)
            let cyl = SCNNode(geometry: SCNCapsule(capRadius: 0.28, height: 2.16))
            (cyl.geometry as? SCNCapsule)?.radialSegmentCount = 32
            cyl.geometry?.materials = [primaryMat]
            cyl.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            cyl.simdPosition = SIMD3<Float>(0.0, 0.28, 0.0)
            root.addChildNode(cyl)

            // 8 longitudinal botanical ridges + fresh pale cut end face
            let ridgeMat = makeSolidPBRMaterial(hex: 0x2F6636, roughness: 0.42, metalness: 0.0)
            for i in 0..<8 {
                let a = (Float(i) / 8.0) * Float.pi * 2.0
                let ridge = SCNNode(geometry: SCNCylinder(radius: 0.022, height: 1.72))
                ridge.geometry?.materials = [ridgeMat]
                ridge.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                ridge.simdPosition = SIMD3<Float>(0.0, 0.28 + cos(a) * 0.275, sin(a) * 0.275)
                root.addChildNode(ridge)
            }

            let endCut = SCNNode(geometry: SCNCylinder(radius: 0.24, height: 0.02))
            endCut.geometry?.materials = [innerMat]
            endCut.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            endCut.simdPosition = SIMD3<Float>(1.06, 0.28, 0.0)
            root.addChildNode(endCut)

        case .apple:
            heroMeshBoundsSize = SIMD3<Float>(1.32, 1.24, 1.32)
            // Classic orchard Honeycrisp silhouette using twin subtly sculpted lobes
            for side in [-1.0 as Float, 1.0 as Float] {
                let cheek = SCNNode(geometry: SCNSphere(radius: 0.58))
                (cheek.geometry as? SCNSphere)?.segmentCount = 36
                cheek.geometry?.materials = [primaryMat]
                cheek.simdScale = SIMD3<Float>(0.96, 1.02, 1.04)
                cheek.simdPosition = SIMD3<Float>(side * 0.11, 0.58, 0.0)
                root.addChildNode(cheek)
            }

            // Woody stem + crisp orchard leaf
            let stemMat = makeSolidPBRMaterial(hex: 0x523926, roughness: 0.80, metalness: 0.0)
            let stem = SCNNode(geometry: SCNCylinder(radius: 0.032, height: 0.34))
            stem.geometry?.materials = [stemMat]
            stem.simdPosition = SIMD3<Float>(0.02, 1.18, 0.0)
            stem.simdEulerAngles = SIMD3<Float>(0.0, 0.0, -0.18)
            root.addChildNode(stem)

            let leafMat = makeSolidPBRMaterial(hex: 0x4E8547, roughness: 0.56, metalness: 0.0)
            let leaf = SCNNode(geometry: SCNSphere(radius: 0.18))
            leaf.geometry?.materials = [leafMat]
            leaf.simdScale = SIMD3<Float>(1.45, 0.18, 0.68)
            leaf.simdPosition = SIMD3<Float>(0.24, 1.24, 0.06)
            leaf.simdEulerAngles = SIMD3<Float>(0.22, 0.30, 0.24)
            root.addChildNode(leaf)

        case .lotusPod:
            heroMeshBoundsSize = SIMD3<Float>(1.56, 0.86, 1.56)
            // Sun-dried woody inverted-cone lotus receptacle tilted gently toward camera
            let podBody = SCNNode(geometry: SCNCone(topRadius: 0.78, bottomRadius: 0.26, height: 0.72))
            (podBody.geometry as? SCNCone)?.radialSegmentCount = 28
            podBody.geometry?.materials = [primaryMat]
            podBody.simdPosition = SIMD3<Float>(0.0, 0.36, 0.0)
            root.addChildNode(podBody)

            // 12 recessed dark sockets + 12 individually poppable plump lotus seeds
            let socketMat = makeSolidPBRMaterial(hex: 0x362418, roughness: 0.92, metalness: 0.0)
            let seedMat = makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.42, metalness: 0.02)
            let count = max(1, min(12, specimen.popCellCount))
            for idx in 0..<count {
                let x: Float
                let z: Float
                if idx < 3 {
                    let a = (Float(idx) / 3.0) * Float.pi * 2.0
                    x = cos(a) * 0.22
                    z = sin(a) * 0.22
                } else {
                    let a = (Float(idx - 3) / 9.0) * Float.pi * 2.0 + 0.18
                    x = cos(a) * 0.53
                    z = sin(a) * 0.53
                }

                let socket = SCNNode(geometry: SCNCylinder(radius: 0.115, height: 0.04))
                socket.geometry?.materials = [socketMat]
                socket.simdPosition = SIMD3<Float>(x, 0.715, z)
                root.addChildNode(socket)

                let seed = SCNNode(geometry: SCNSphere(radius: 0.095))
                seed.geometry?.materials = [seedMat]
                seed.simdScale = SIMD3<Float>(0.96, 1.24, 0.96)
                seed.simdPosition = SIMD3<Float>(x, 0.755, z)
                root.addChildNode(seed)
                registerPopCellNode(seed)
            }

        case .macadamiaNut:
            heroMeshBoundsSize = SIMD3<Float>(1.14, 1.08, 1.14)
            // Dense roasted mahogany macadamia shell sphere
            let nut = SCNNode(geometry: SCNSphere(radius: 0.54))
            (nut.geometry as? SCNSphere)?.segmentCount = 40
            nut.geometry?.materials = [primaryMat]
            nut.simdPosition = SIMD3<Float>(0.0, 0.54, 0.0)
            root.addChildNode(nut)

            // Iconic crisp equatorial laser-cut seam revealing creamy kernel line
            let seam = SCNNode(geometry: SCNTorus(ringRadius: 0.535, pipeRadius: 0.022))
            seam.geometry?.materials = [innerMat]
            seam.simdPosition = SIMD3<Float>(0.0, 0.54, 0.0)
            seam.simdEulerAngles = SIMD3<Float>(0.24, 0.0, 0.14)
            root.addChildNode(seam)

        case .waxSeal:
            heroMeshBoundsSize = SIMD3<Float>(1.52, 0.32, 1.52)
            // Molten pooled burgundy sealing wax medallion
            let pool = SCNNode(geometry: SCNCylinder(radius: 0.70, height: 0.18))
            (pool.geometry as? SCNCylinder)?.radialSegmentCount = 36
            pool.geometry?.materials = [primaryMat]
            pool.simdPosition = SIMD3<Float>(0.0, 0.09, 0.0)
            root.addChildNode(pool)

            // Organic raised molten wax rim lip
            let rim = SCNNode(geometry: SCNTorus(ringRadius: 0.64, pipeRadius: 0.095))
            rim.geometry?.materials = [primaryMat]
            rim.simdScale = SIMD3<Float>(1.04, 0.72, 0.97)
            rim.simdPosition = SIMD3<Float>(0.0, 0.19, 0.0)
            root.addChildNode(rim)

            // Crisp embossed geometric atelier seal emblem inside recessed well
            let emblemRing = SCNNode(geometry: SCNTorus(ringRadius: 0.36, pipeRadius: 0.022))
            emblemRing.geometry?.materials = [innerMat]
            emblemRing.simdPosition = SIMD3<Float>(0.0, 0.188, 0.0)
            root.addChildNode(emblemRing)

            let emblemDiamond = SCNNode(geometry: SCNBox(width: 0.34, height: 0.036, length: 0.34, chamferRadius: 0.008))
            emblemDiamond.geometry?.materials = [innerMat]
            emblemDiamond.simdEulerAngles = SIMD3<Float>(0.0, Float.pi * 0.25, 0.0)
            emblemDiamond.simdPosition = SIMD3<Float>(0.0, 0.195, 0.0)
            root.addChildNode(emblemDiamond)

        case .floamSlime:
            heroMeshBoundsSize = SIMD3<Float>(1.66, 0.74, 1.66)
            // Glossy translucent pearl-blue slime cushion
            let slimeMat = primaryMat
            slimeMat.transparency = 0.80
            slimeMat.clearCoat.contents = NSNumber(value: 1.0)
            slimeMat.clearCoat.intensity = 1.0

            let mound = SCNNode(geometry: SCNSphere(radius: 0.82))
            (mound.geometry as? SCNSphere)?.segmentCount = 38
            mound.geometry?.materials = [slimeMat]
            mound.simdScale = SIMD3<Float>(1.0, 0.48, 1.0)
            mound.simdPosition = SIMD3<Float>(0.0, 0.34, 0.0)
            root.addChildNode(mound)

            // 20 individual indexed glossy pearlescent micro-beads embedded over the dome
            let beadMat = makeSolidPBRMaterial(hex: specimen.particleHex, roughness: 0.16, metalness: 0.08)
            let count = max(1, min(20, specimen.popCellCount))
            for idx in 0..<count {
                let goldenAngle: Float = 2.399_963
                let frac = (Float(idx) + 0.5) / Float(count)
                let rad = sqrt(frac) * 0.66
                let theta = Float(idx) * goldenAngle
                let domeH = sqrt(max(0.05, 1.0 - (rad / 0.82) * (rad / 0.82))) * 0.38

                let bead = SCNNode(geometry: SCNSphere(radius: 0.085))
                bead.geometry?.materials = [beadMat]
                bead.simdPosition = SIMD3<Float>(cos(theta) * rad, 0.34 + domeH, sin(theta) * rad)
                root.addChildNode(bead)
                registerPopCellNode(bead)
            }

        case .floralFoam:
            heroMeshBoundsSize = SIMD3<Float>(1.84, 0.94, 1.14)
            // Crisp architectural matte emerald Oasis dry floral foam brick
            let foam = SCNNode(geometry: SCNBox(width: 1.82, height: 0.92, length: 1.12, chamferRadius: 0.015))
            foam.geometry?.materials = [primaryMat]
            foam.simdPosition = SIMD3<Float>(0.0, 0.46, 0.0)
            root.addChildNode(foam)

            // Subtle debossed Oasis floral grid score grooves on top
            let grooveMat = makeSolidPBRMaterial(hex: 0x355C40, roughness: 0.96, metalness: 0.0)
            for i in -2...2 {
                let line = SCNNode(geometry: SCNBox(width: 0.012, height: 0.012, length: 1.06, chamferRadius: 0.0))
                line.geometry?.materials = [grooveMat]
                line.simdPosition = SIMD3<Float>(Float(i) * 0.34, 0.922, 0.0)
                root.addChildNode(line)
            }
        }
    }

    private func registerPopCellNode(_ node: SCNNode) {
        cellNodes.append(node)
        cellRestPositions.append(node.simdPosition)
        cellRestScales.append(node.simdScale)
    }

    private func buildHexLattice19(spacing: Float) -> [SIMD2<Float>] {
        var coords: [SIMD2<Float>] = [SIMD2<Float>(0.0, 0.0)]
        let qDir = SIMD2<Float>(spacing, 0.0)
        let rDir = SIMD2<Float>(spacing * 0.5, spacing * 0.866_025_4)
        for radius in 1...2 {
            for q in -radius...radius {
                for r in -radius...radius {
                    let s = -q - r
                    if max(abs(q), max(abs(r), abs(s))) == radius {
                        coords.append(Float(q) * qDir + Float(r) * rDir)
                    }
                }
            }
        }
        return coords
    }

    private func makeMapleLeafShape() -> SCNShape {
        let path = UIBezierPath()
        // Crisp 5-lobed Japanese maple palm silhouette centered around origin
        let pts: [CGPoint] = [
            CGPoint(x: 0.0, y: -0.58),
            CGPoint(x: -0.24, y: -0.36),
            CGPoint(x: -0.78, y: -0.30),
            CGPoint(x: -0.44, y: -0.06),
            CGPoint(x: -0.84, y: 0.34),
            CGPoint(x: -0.34, y: 0.32),
            CGPoint(x: 0.0, y: 0.86),
            CGPoint(x: 0.34, y: 0.32),
            CGPoint(x: 0.84, y: 0.34),
            CGPoint(x: 0.44, y: -0.06),
            CGPoint(x: 0.78, y: -0.30),
            CGPoint(x: 0.24, y: -0.36)
        ]
        if let first = pts.first {
            path.move(to: first)
            for p in pts.dropFirst() {
                path.addLine(to: p)
            }
            path.close()
        }
        let shape = SCNShape(path: path, extrusionDepth: 0.052)
        shape.chamferRadius = 0.016
        return shape
    }

    // MARK: - Multi-Cell Pop Synchronization

    private func syncPoppedCells(
        mask: [Bool],
        specimen: ASMRSpecimen,
        immediate: Bool
    ) {
        guard cellNodes.isEmpty == false else { return }
        let count = min(cellNodes.count, mask.count)

        if lastPoppedMask.count < count {
            lastPoppedMask.append(contentsOf: repeatElement(false, count: count - lastPoppedMask.count))
        }

        for idx in 0..<count {
            let isPopped = mask[idx]
            let wasPopped = lastPoppedMask[idx]
            let node = cellNodes[idx]
            let restPos = cellRestPositions[idx]
            let restScale = cellRestScales[idx]

            if isPopped {
                switch specimen.geometryKind {
                case .bubbleSheet:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.09, restScale.y * 0.18, restScale.z * 1.09)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y - 0.018, restPos.z)
                    node.opacity = 0.44
                case .honeycombHex:
                    node.simdScale = SIMD3<Float>(restScale.x * 0.98, restScale.y * 0.46, restScale.z * 0.98)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y - 0.02, restPos.z)
                case .berryCluster:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.18, restScale.y * 0.32, restScale.z * 1.18)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y * 0.48, restPos.z)
                case .lotusPod:
                    node.isHidden = true
                case .floamSlime:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.14, restScale.y * 0.28, restScale.z * 1.14)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y - 0.032, restPos.z)
                default:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.06, restScale.y * 0.35, restScale.z * 1.06)
                }

                if wasPopped == false && immediate == false {
                    let worldPos = node.simdConvertPosition(.zero, to: debrisRoot)
                    spawnPopCellBurst(at: worldPos, specimen: specimen)
                }
            } else if wasPopped {
                node.isHidden = false
                node.opacity = 1.0
                node.simdPosition = restPos
                node.simdScale = restScale
            }

            lastPoppedMask[idx] = isPopped
        }
    }

    // MARK: - Progressive Deformation, Slicing Reduction & Tremor

    private func applyHeroDeformation(snapshot: NieNieSceneStateSnapshot) {
        guard snapshot.isDestroyed == false else {
            specimenScaleNode.isHidden = true
            return
        }
        specimenScaleNode.isHidden = false

        let stress = Float(finiteClamped(snapshot.stressFraction, 0.0, 1.0))
        let hardness = Float(snapshot.specimen.hardness)
        let targetSlices = max(4, snapshot.specimen.defaultSliceCount)
        let sliceProgress = min(0.84, Float(max(0, snapshot.slicesCompleted)) / Float(targetSlices) * 0.84)
        let targetCurls = max(6, snapshot.specimen.targetCarvingCurls)
        let carveProgress = min(0.24, Float(max(0, snapshot.shavingsCurled)) / Float(targetCurls) * 0.24)

        // Elastic compression & radial Poisson bulge under finger pressure
        let verticalCompression = stress * (0.16 - hardness * 0.075)
        let horizontalBulge = stress * (0.07 - hardness * 0.028)

        let scaleX = max(0.18, (1.0 - sliceProgress) * (1.0 + horizontalBulge))
        let scaleY = max(0.68, (1.0 - verticalCompression) * (1.0 - carveProgress))
        let scaleZ = 1.0 + horizontalBulge

        // High-frequency tension tremor right before fracture when actively squeezing/rolling
        var jitterX: Float = 0.0
        var jitterZ: Float = 0.0
        if snapshot.isInteracting && stress > 0.20 {
            let amp = (stress - 0.20) * 0.022
            jitterX = sin(simClock * 68.0) * amp
            jitterZ = cos(simClock * 79.0) * amp
        }

        // Shift remaining loaf gently left as right-hand slices fall away
        let sliceShiftX = -sliceProgress * (heroMeshBoundsSize.x * 0.38)
        specimenScaleNode.simdScale = SIMD3<Float>(scaleX, scaleY, scaleZ)
        specimenScaleNode.simdPosition = SIMD3<Float>(sliceShiftX + jitterX, spawnDropOffset, jitterZ)

        // Reveal satin carved groove on soap/wax/clay bars as shavingsCurled progresses
        if let groove = heroCarveGrooveNode {
            let grooveAlpha = min(0.92, Float(max(0, snapshot.shavingsCurled)) / Float(targetCurls) * 1.15)
            groove.opacity = CGFloat(grooveAlpha)
        }
    }

    // MARK: - Spawning Real 3D Slices, Curled Shavings, Shards & Particles

    private func maxDebrisBudget() -> Int {
        let tier = currentSnapshot?.qualityTier ?? .balanced60
        let base: Int
        switch tier {
        case .eco30: base = 48
        case .balanced60: base = 96
        case .studioAA: base = 160
        }
        let thermalState = ProcessInfo.processInfo.thermalState
        if ProcessInfo.processInfo.isLowPowerModeEnabled || thermalState == .serious || thermalState == .critical {
            return max(24, base / 2)
        }
        return base
    }

    private func trimDebrisPoolIfNeeded(incoming: Int) {
        let budget = maxDebrisBudget()
        while debrisPieces.count + incoming > budget, debrisPieces.isEmpty == false {
            let oldest = debrisPieces.removeFirst()
            oldest.node.removeFromParentNode()
        }
    }

    private func spawnSlicedSlab(
        specimen: ASMRSpecimen,
        sliceIndex: Int,
        preSettled: Bool
    ) {
        trimDebrisPoolIfNeeded(incoming: 1)

        let primaryMat = heroPrimaryMaterial ?? makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.45, metalness: 0.02)
        let cutFaceMat = heroInnerMaterial ?? makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.35, metalness: 0.02)

        let sliceNode: SCNNode
        let halfH: Float

        switch specimen.geometryKind {
        case .cucumber, .frostedGrape, .strawberry, .apple, .honeyJelly, .hawthornSkewer:
            let radius: CGFloat = specimen.geometryKind == .cucumber ? 0.27 : 0.42
            let disc = SCNCylinder(radius: radius, height: 0.11)
            disc.radialSegmentCount = 26
            disc.materials = [primaryMat, cutFaceMat, cutFaceMat]
            sliceNode = SCNNode(geometry: disc)
            halfH = 0.058
        case .honeycombHex:
            let hex = SCNCylinder(radius: 0.38, height: 0.16)
            hex.radialSegmentCount = 6
            hex.materials = [primaryMat, cutFaceMat, cutFaceMat]
            sliceNode = SCNNode(geometry: hex)
            halfH = 0.082
        default:
            let h = min(0.76, max(0.28, heroMeshBoundsSize.y * 0.80))
            let d = min(1.06, max(0.56, heroMeshBoundsSize.z * 0.88))
            let slab = SCNBox(width: 0.14, height: CGFloat(h), length: CGFloat(d), chamferRadius: 0.018)
            slab.materials = [cutFaceMat, primaryMat, cutFaceMat, primaryMat, primaryMat, primaryMat]
            sliceNode = SCNNode(geometry: slab)
            halfH = 0.074
        }

        let fanX = 0.56 + Float(sliceIndex) * 0.145
        let fanZ = Float((sliceIndex % 3) - 1) * 0.12 + prng.range(-0.04, 0.04)

        if preSettled {
            let pos = SIMD3<Float>(min(1.62, fanX), halfH, fanZ)
            let rot = SIMD3<Float>(
                prng.range(-0.08, 0.08),
                prng.range(-0.22, 0.26),
                specimen.geometryKind == .cucumber ? 0.0 : Float.pi * 0.5 - 0.14
            )
            sliceNode.simdPosition = pos
            sliceNode.simdEulerAngles = rot
            debrisRoot.addChildNode(sliceNode)
            debrisPieces.append(
                DebrisPiece(
                    node: sliceNode,
                    position: pos,
                    velocity: .zero,
                    eulerAngles: rot,
                    angularVelocity: .zero,
                    halfHeight: halfH,
                    restitution: 0.14,
                    friction: 0.72,
                    age: 0.0,
                    maxLifetime: 42.0,
                    isSettled: true
                )
            )
        } else {
            let startPos = SIMD3<Float>(0.36 + Float(sliceIndex % 3) * 0.06, max(0.32, heroMeshBoundsSize.y * 0.45), prng.range(-0.06, 0.06))
            let startRot = SIMD3<Float>(0.0, prng.range(-0.12, 0.12), -0.18)
            sliceNode.simdPosition = startPos
            sliceNode.simdEulerAngles = startRot
            debrisRoot.addChildNode(sliceNode)
            debrisPieces.append(
                DebrisPiece(
                    node: sliceNode,
                    position: startPos,
                    velocity: SIMD3<Float>(prng.range(0.95, 1.55), prng.range(0.55, 1.15), prng.range(-0.45, 0.45)),
                    eulerAngles: startRot,
                    angularVelocity: SIMD3<Float>(prng.range(-1.4, 1.4), prng.range(-1.6, 1.6), prng.range(-4.2, -2.2)),
                    halfHeight: halfH,
                    restitution: 0.18,
                    friction: 0.70,
                    age: 0.0,
                    maxLifetime: 24.0,
                    isSettled: false
                )
            )
        }
    }

    private func spawnCarvedRibbonCurl(
        specimen: ASMRSpecimen,
        curlIndex: Int,
        preSettled: Bool
    ) {
        trimDebrisPoolIfNeeded(incoming: 1)

        // Delicate spiral curled shaving ribbon built from curved nested arc plates
        let curlNode = SCNNode()
        let curlMat = makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.28, metalness: 0.02)
        curlMat.transparency = 0.88
        curlMat.isDoubleSided = true

        let segCount = 6
        for s in 0..<segCount {
            let frac = Float(s) / Float(segCount - 1)
            let theta = frac * Float.pi * 1.65
            let spiralR: Float = 0.115 - frac * 0.048
            let seg = SCNNode(geometry: SCNBox(width: 0.075, height: 0.014, length: 0.20, chamferRadius: 0.004))
            seg.geometry?.materials = [curlMat]
            seg.simdPosition = SIMD3<Float>(cos(theta) * spiralR, sin(theta) * spiralR, 0.0)
            seg.simdEulerAngles = SIMD3<Float>(0.0, 0.0, theta + Float.pi * 0.5)
            curlNode.addChildNode(seg)
        }

        let halfH: Float = 0.095
        if preSettled {
            let angle = Float(curlIndex) * 0.92 + 0.3
            let radius = 0.86 + Float(curlIndex % 3) * 0.18
            let pos = SIMD3<Float>(cos(angle) * radius * 0.92 + 0.22, halfH, sin(angle) * radius * 0.66 + 0.18)
            let rot = SIMD3<Float>(prng.range(-0.3, 0.3), prng.range(0, 6.28), prng.range(-0.35, 0.35))
            curlNode.simdPosition = pos
            curlNode.simdEulerAngles = rot
            debrisRoot.addChildNode(curlNode)
            debrisPieces.append(
                DebrisPiece(
                    node: curlNode,
                    position: pos,
                    velocity: .zero,
                    eulerAngles: rot,
                    angularVelocity: .zero,
                    halfHeight: halfH,
                    restitution: 0.12,
                    friction: 0.78,
                    age: 0.0,
                    maxLifetime: 42.0,
                    isSettled: true
                )
            )
        } else {
            let startPos = SIMD3<Float>(smoothedFingerX * 0.55, heroMeshBoundsSize.y * 0.78, smoothedFingerY * 0.35)
            let startRot = SIMD3<Float>(0.0, prng.range(0, 6.28), 0.25)
            curlNode.simdPosition = startPos
            curlNode.simdEulerAngles = startRot
            debrisRoot.addChildNode(curlNode)
            debrisPieces.append(
                DebrisPiece(
                    node: curlNode,
                    position: startPos,
                    velocity: SIMD3<Float>(prng.range(-0.85, 1.35), prng.range(0.95, 1.65), prng.range(0.25, 0.95)),
                    eulerAngles: startRot,
                    angularVelocity: SIMD3<Float>(prng.range(-4.5, 4.5), prng.range(-3.2, 3.2), prng.range(-5.0, 5.0)),
                    halfHeight: halfH,
                    restitution: 0.16,
                    friction: 0.76,
                    age: 0.0,
                    maxLifetime: 22.0,
                    isSettled: false
                )
            )
        }
    }

    private func spawnSettledMicroShards(specimen: ASMRSpecimen, count: Int) {
        trimDebrisPoolIfNeeded(incoming: count)
        let primaryMat = heroPrimaryMaterial ?? makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.38, metalness: 0.04)
        let innerMat = heroInnerMaterial ?? makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.32, metalness: 0.02)

        for i in 0..<count {
            let angle = (Float(i) / Float(max(1, count))) * Float.pi * 2.0 + 0.45
            let rad = prng.range(0.82, 1.36)
            let sz = prng.range(0.065, 0.135)
            let mat = (i % 2 == 0) ? primaryMat : innerMat
            let shard = makeFacetedShardNode(size: sz, material: mat, style: ASMRMaterialPreset.surfaceStyle(for: specimen))
            let halfH = sz * 0.42
            let pos = SIMD3<Float>(cos(angle) * rad, halfH, sin(angle) * rad * 0.82)
            let rot = SIMD3<Float>(prng.range(0, 3.14), prng.range(0, 6.28), prng.range(0, 3.14))
            shard.simdPosition = pos
            shard.simdEulerAngles = rot
            debrisRoot.addChildNode(shard)
            debrisPieces.append(
                DebrisPiece(
                    node: shard,
                    position: pos,
                    velocity: .zero,
                    eulerAngles: rot,
                    angularVelocity: .zero,
                    halfHeight: halfH,
                    restitution: 0.25,
                    friction: 0.75,
                    age: 0.0,
                    maxLifetime: 45.0,
                    isSettled: true
                )
            )
        }
    }

    private func spawnPopCellBurst(at origin: SIMD3<Float>, specimen: ASMRSpecimen) {
        let count = specimen.geometryKind == .lotusPod ? 1 : 3
        trimDebrisPoolIfNeeded(incoming: count)
        let mat = heroInnerMaterial ?? makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.32, metalness: 0.03)

        for _ in 0..<count {
            let sz: Float = specimen.geometryKind == .lotusPod ? 0.16 : prng.range(0.05, 0.085)
            let node: SCNNode
            if specimen.geometryKind == .lotusPod {
                let seed = SCNNode(geometry: SCNSphere(radius: 0.092))
                seed.geometry?.materials = [mat]
                seed.simdScale = SIMD3<Float>(0.96, 1.24, 0.96)
                node = seed
            } else {
                node = makeFacetedShardNode(size: sz, material: mat, style: ASMRMaterialPreset.surfaceStyle(for: specimen))
            }

            let halfH = sz * 0.48
            node.simdPosition = origin + SIMD3<Float>(0.0, 0.06, 0.0)
            debrisRoot.addChildNode(node)
            debrisPieces.append(
                DebrisPiece(
                    node: node,
                    position: node.simdPosition,
                    velocity: SIMD3<Float>(prng.range(-1.2, 1.2), prng.range(1.6, 2.8), prng.range(-1.2, 1.2)),
                    eulerAngles: SIMD3<Float>(prng.range(0, 3), prng.range(0, 3), prng.range(0, 3)),
                    angularVelocity: SIMD3<Float>(prng.range(-8, 8), prng.range(-8, 8), prng.range(-8, 8)),
                    halfHeight: halfH,
                    restitution: 0.34,
                    friction: 0.72,
                    age: 0.0,
                    maxLifetime: 14.0,
                    isSettled: false
                )
            )
        }

        emitParticulateBurst(
            at: origin,
            specimen: specimen,
            count: 8,
            intensity: 0.55
        )
    }

    private func handleImpulseBurst(
        kind: TactileImpulseEvent.Kind,
        intensity: Double,
        snapshot: NieNieSceneStateSnapshot
    ) {
        let origin = SIMD3<Float>(
            Float(finiteClamped(snapshot.fingerX, -1.0, 1.0)) * 0.45,
            heroMeshBoundsSize.y * 0.52,
            Float(finiteClamped(snapshot.fingerY, -1.0, 1.0)) * 0.28
        )

        let shardCount: Int
        let particleCount: Int

        switch kind {
        case .stressTick:
            shardCount = intensity > 0.45 ? 2 : 1
            particleCount = 5
        case .microCrack:
            shardCount = 4
            particleCount = 10
            toolStrikeImpulse = max(toolStrikeImpulse, 0.55)
        case .majorCrack:
            shardCount = 8
            particleCount = 16
            toolStrikeImpulse = max(toolStrikeImpulse, 0.82)
        case .brassTap:
            shardCount = 5
            particleCount = 12
            toolStrikeImpulse = 1.0
        case .rollerCrush:
            shardCount = 5
            particleCount = 14
            toolStrikeImpulse = max(toolStrikeImpulse, 0.65)
        case .sliceComplete:
            shardCount = 3
            particleCount = 10
            toolStrikeImpulse = 1.0
        case .carveCurl:
            shardCount = 2
            particleCount = 9
            toolStrikeImpulse = 0.85
        case .cellPop:
            shardCount = 3
            particleCount = 9
            toolStrikeImpulse = max(toolStrikeImpulse, 0.72)
        case .shatter:
            shardCount = 18
            particleCount = 28
            toolStrikeImpulse = 1.0
        }

        spawnFractureShards(
            origin: origin,
            specimen: snapshot.specimen,
            count: shardCount,
            speedScale: Float(0.75 + intensity * 0.95)
        )
        emitParticulateBurst(
            at: origin,
            specimen: snapshot.specimen,
            count: particleCount,
            intensity: Float(intensity)
        )
    }

    private func triggerHeroDestruction(specimen: ASMRSpecimen, preSettled: Bool) {
        specimenScaleNode.isHidden = true

        let tier = currentSnapshot?.qualityTier ?? .balanced60
        let baseCount = tier == .eco30 ? 16 : (tier == .balanced60 ? 24 : 32)
        let origin = SIMD3<Float>(0.0, heroMeshBoundsSize.y * 0.42, 0.0)

        if preSettled {
            spawnSettledMicroShards(specimen: specimen, count: baseCount)
        } else {
            spawnFractureShards(
                origin: origin,
                specimen: specimen,
                count: baseCount,
                speedScale: 1.45
            )
            emitParticulateBurst(
                at: origin,
                specimen: specimen,
                count: tier == .eco30 ? 18 : 34,
                intensity: 1.0
            )
        }
    }

    private func spawnFractureShards(
        origin: SIMD3<Float>,
        specimen: ASMRSpecimen,
        count: Int,
        speedScale: Float
    ) {
        let thermalDivisor = ProcessInfo.processInfo.isLowPowerModeEnabled ? 2 : 1
        let safeCount = max(1, count / thermalDivisor)
        trimDebrisPoolIfNeeded(incoming: safeCount)

        let primaryMat = heroPrimaryMaterial ?? makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.36, metalness: 0.04)
        let innerMat = heroInnerMaterial ?? makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.30, metalness: 0.02)
        let style = ASMRMaterialPreset.surfaceStyle(for: specimen)
        let restitution: Float = {
            switch specimen.family {
            case .frostIce, .mineralChalk: return 0.38
            case .sugarGlass: return 0.30
            case .botanicalCrisp: return 0.22
            case .soapWax, .foamSlime: return 0.14
            }
        }()

        for i in 0..<safeCount {
            let size = prng.range(0.08, 0.22)
            let mat = (i % 3 == 0) ? innerMat : primaryMat
            let shard = makeFacetedShardNode(size: size, material: mat, style: style)
            let halfH = size * 0.44

            let angle = prng.range(0.0, Float.pi * 2.0)
            let radialSpeed = prng.range(0.65, 2.25) * speedScale
            let upSpeed = prng.range(1.25, 3.15) * speedScale

            let startPos = origin + SIMD3<Float>(
                prng.range(-0.24, 0.24),
                prng.range(-0.08, 0.18),
                prng.range(-0.20, 0.20)
            )
            let startRot = SIMD3<Float>(prng.range(0, 6.28), prng.range(0, 6.28), prng.range(0, 6.28))

            shard.simdPosition = startPos
            shard.simdEulerAngles = startRot
            debrisRoot.addChildNode(shard)

            debrisPieces.append(
                DebrisPiece(
                    node: shard,
                    position: startPos,
                    velocity: SIMD3<Float>(cos(angle) * radialSpeed, upSpeed, sin(angle) * radialSpeed),
                    eulerAngles: startRot,
                    angularVelocity: SIMD3<Float>(
                        prng.range(-10.5, 10.5),
                        prng.range(-10.5, 10.5),
                        prng.range(-10.5, 10.5)
                    ),
                    halfHeight: halfH,
                    restitution: restitution,
                    friction: 0.72,
                    age: 0.0,
                    maxLifetime: prng.range(16.0, 26.0),
                    isSettled: false
                )
            )
        }
    }

    private func makeFacetedShardNode(
        size: Float,
        material: SCNMaterial,
        style: SpecimenSurfaceStyle
    ) -> SCNNode {
        let geometry: SCNGeometry
        let variant = Int(prng.nextUInt64() % 3)

        switch style {
        case .crystalIce, .crystalMineral, .sugarGlaze:
            if variant == 0 {
                let pyr = SCNPyramid(
                    width: CGFloat(size * 1.15),
                    height: CGFloat(size * 1.35),
                    length: CGFloat(size * 0.95)
                )
                geometry = pyr
            } else {
                let prism = SCNCylinder(radius: CGFloat(size * 0.58), height: CGFloat(size * 1.12))
                prism.radialSegmentCount = variant == 1 ? 5 : 6
                geometry = prism
            }
        default:
            let box = SCNBox(
                width: CGFloat(size * prng.range(0.75, 1.35)),
                height: CGFloat(size * prng.range(0.55, 1.05)),
                length: CGFloat(size * prng.range(0.75, 1.25)),
                chamferRadius: CGFloat(size * 0.14)
            )
            geometry = box
        }

        geometry.materials = [material]
        return SCNNode(geometry: geometry)
    }

    private func emitParticulateBurst(
        at origin: SIMD3<Float>,
        specimen: ASMRSpecimen,
        count: Int,
        intensity: Float
    ) {
        let host = SCNNode()
        host.simdPosition = origin
        debrisRoot.addChildNode(host)

        let ps = SCNParticleSystem()
        ps.particleImage = StudioAtmosphereCache.softParticleImage()
        ps.loops = false
        ps.emissionDuration = 0.08
        ps.birthRate = CGFloat(max(40, count * 12))
        ps.particleLifeSpan = specimen.family == .mineralChalk ? 1.15 : 0.72
        ps.particleLifeSpanVariation = 0.26
        ps.particleSize = specimen.family == .mineralChalk ? 0.09 : 0.042
        ps.particleSizeVariation = 0.025
        ps.particleColor = uiColor(hex: specimen.particleHex, alpha: specimen.family == .mineralChalk ? 0.52 : 0.78)
        ps.particleColorVariation = SCNVector4(0.06, 0.06, 0.06, 0.14)
        ps.emitterShape = SCNSphere(radius: 0.22)
        ps.birthLocation = .surface
        ps.spreadingAngle = 145.0
        ps.particleVelocity = CGFloat(1.3 + intensity * 1.6)
        ps.particleVelocityVariation = 0.75
        ps.dampingFactor = specimen.family == .mineralChalk ? 2.4 : 0.65
        ps.acceleration = SCNVector3(0.0, specimen.family == .mineralChalk ? -1.4 : -5.8, 0.0)
        ps.isAffectedByGravity = false
        ps.isLightingEnabled = false
        ps.blendMode = .alpha

        let slowMo = currentSnapshot?.slowMoFactor ?? 1.0
        ps.speedFactor = CGFloat(min(1.0, max(0.15, slowMo)))

        host.addParticleSystem(ps)
        host.runAction(
            SCNAction.sequence([
                SCNAction.wait(duration: 1.8),
                SCNAction.removeFromParentNode()
            ])
        )
    }

    private func clearAllDebris() {
        for piece in debrisPieces {
            piece.node.removeFromParentNode()
        }
        debrisPieces.removeAll(keepingCapacity: true)
        clearChildren(of: debrisRoot)
    }

    // MARK: - Live Animated 3D Tactile Tool Rigging

    private func rebuildActiveToolRig(tool: TactileTool, quality: GraphicsQualityTier) {
        clearChildren(of: toolRigRoot)
        let q = quality.qualityIndex
        let steelMat = ProceduralASMRTextures.makePBRMaterial(preset: .damascusSteel, quality: q)
        let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)
        let walnutMat = ProceduralASMRTextures.makePBRMaterial(preset: .oiledWalnut, quality: q)

        let rig = SCNNode()

        switch tool {
        case .hinokiKnife:
            // Gleaming Japanese Damascus steel Santoku blade + octagonal oiled walnut handle
            let bladePath = UIBezierPath()
            bladePath.move(to: CGPoint(x: -0.78, y: -0.16))
            bladePath.addLine(to: CGPoint(x: 0.44, y: -0.16))
            bladePath.addQuadCurve(to: CGPoint(x: 0.68, y: 0.14), controlPoint: CGPoint(x: 0.66, y: -0.12))
            bladePath.addLine(to: CGPoint(x: -0.78, y: 0.18))
            bladePath.close()

            let bladeShape = SCNShape(path: bladePath, extrusionDepth: 0.024)
            bladeShape.chamferRadius = 0.006
            bladeShape.materials = [steelMat]
            let blade = SCNNode(geometry: bladeShape)
            blade.simdPosition = SIMD3<Float>(0.0, 0.0, -0.012)
            rig.addChildNode(blade)

            // Brass bolster collar
            let bolster = SCNNode(geometry: SCNCylinder(radius: 0.088, height: 0.12))
            (bolster.geometry as? SCNCylinder)?.radialSegmentCount = 8
            bolster.geometry?.materials = [brassMat]
            bolster.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            bolster.simdPosition = SIMD3<Float>(-0.84, 0.06, 0.0)
            rig.addChildNode(bolster)

            // Octagonal oiled walnut handle
            let handle = SCNNode(geometry: SCNCylinder(radius: 0.086, height: 0.82))
            (handle.geometry as? SCNCylinder)?.radialSegmentCount = 8
            handle.geometry?.materials = [walnutMat]
            handle.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            handle.simdPosition = SIMD3<Float>(-1.30, 0.06, 0.0)
            rig.addChildNode(handle)

        case .carvingBlade:
            // Slender curved steel paring / soap-carving blade + brass ferrule + turned walnut handle
            let bladePath = UIBezierPath()
            bladePath.move(to: CGPoint(x: -0.25, y: -0.065))
            bladePath.addQuadCurve(to: CGPoint(x: 0.46, y: 0.02), controlPoint: CGPoint(x: 0.22, y: -0.09))
            bladePath.addLine(to: CGPoint(x: -0.25, y: 0.055))
            bladePath.close()

            let bladeShape = SCNShape(path: bladePath, extrusionDepth: 0.016)
            bladeShape.chamferRadius = 0.004
            bladeShape.materials = [steelMat]
            let blade = SCNNode(geometry: bladeShape)
            blade.simdPosition = SIMD3<Float>(0.0, 0.0, -0.008)
            rig.addChildNode(blade)

            let ferrule = SCNNode(geometry: SCNCylinder(radius: 0.056, height: 0.14))
            ferrule.geometry?.materials = [brassMat]
            ferrule.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            ferrule.simdPosition = SIMD3<Float>(-0.32, 0.0, 0.0)
            rig.addChildNode(ferrule)

            let handle = SCNNode(geometry: SCNCapsule(capRadius: 0.062, height: 0.88))
            handle.geometry?.materials = [walnutMat]
            handle.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            handle.simdPosition = SIMD3<Float>(-0.80, 0.0, 0.0)
            rig.addChildNode(handle)

        case .brassSpoon:
            // Sculpted antique brass French tasting spoon
            let bowl = SCNNode(geometry: SCNSphere(radius: 0.22))
            bowl.geometry?.materials = [brassMat]
            bowl.simdScale = SIMD3<Float>(1.38, 0.36, 0.94)
            bowl.simdPosition = SIMD3<Float>(0.34, 0.0, 0.0)
            rig.addChildNode(bowl)

            let stem = SCNNode(geometry: SCNCylinder(radius: 0.032, height: 1.24))
            stem.geometry?.materials = [brassMat]
            stem.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5 - 0.12)
            stem.simdPosition = SIMD3<Float>(-0.46, 0.07, 0.0)
            rig.addChildNode(stem)

            let finial = SCNNode(geometry: SCNSphere(radius: 0.056))
            finial.geometry?.materials = [brassMat]
            finial.simdScale = SIMD3<Float>(1.4, 0.72, 1.0)
            finial.simdPosition = SIMD3<Float>(-1.08, 0.14, 0.0)
            rig.addChildNode(finial)

        case .walnutRoller:
            // Heavy turned oiled walnut roller cylinder + brass collars + axle handles
            let drum = SCNNode(geometry: SCNCylinder(radius: 0.23, height: 1.56))
            (drum.geometry as? SCNCylinder)?.radialSegmentCount = 32
            drum.geometry?.materials = [walnutMat]
            drum.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            drum.name = "rollerDrum"
            rig.addChildNode(drum)

            for side in [-1.0 as Float, 1.0 as Float] {
                let collar = SCNNode(geometry: SCNCylinder(radius: 0.238, height: 0.055))
                collar.geometry?.materials = [brassMat]
                collar.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                collar.simdPosition = SIMD3<Float>(side * 0.78, 0.0, 0.0)
                rig.addChildNode(collar)

                let handle = SCNNode(geometry: SCNCapsule(capRadius: 0.068, height: 0.42))
                handle.geometry?.materials = [walnutMat]
                handle.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                handle.simdPosition = SIMD3<Float>(side * 1.00, 0.0, 0.0)
                rig.addChildNode(handle)
            }

        case .pinchCrush, .burstPop:
            // Subtle luminous champagne-gold tactile focus ring hugging the press point
            let ringMat = SCNMaterial()
            ringMat.lightingModel = .physicallyBased
            ringMat.diffuse.contents = uiColor(hex: 0xD8A85C)
            ringMat.metalness.contents = NSNumber(value: 0.72)
            ringMat.roughness.contents = NSNumber(value: 0.24)
            ringMat.emission.contents = uiColor(hex: 0xD8A85C)
            ringMat.emission.intensity = 0.24

            let mainRing = SCNNode(geometry: SCNTorus(ringRadius: tool == .burstPop ? 0.24 : 0.46, pipeRadius: 0.015))
            mainRing.geometry?.materials = [ringMat]
            mainRing.name = "focusRing"
            rig.addChildNode(mainRing)

            if tool == .pinchCrush {
                let innerRing = SCNNode(geometry: SCNTorus(ringRadius: 0.30, pipeRadius: 0.009))
                innerRing.geometry?.materials = [ringMat]
                innerRing.opacity = 0.62
                innerRing.name = "innerFocusRing"
                rig.addChildNode(innerRing)
            } else {
                // Compact cross-point precision pips for Pop & Burst
                for i in 0..<4 {
                    let a = (Float(i) / 4.0) * Float.pi * 2.0
                    let pip = SCNNode(geometry: SCNSphere(radius: 0.022))
                    pip.geometry?.materials = [ringMat]
                    pip.simdPosition = SIMD3<Float>(cos(a) * 0.24, 0.0, sin(a) * 0.24)
                    rig.addChildNode(pip)
                }
            }
        }

        toolRigRoot.addChildNode(rig)
        activeToolNode = rig
    }

    private func updateToolRigPose(snapshot: NieNieSceneStateSnapshot, dt: Float) {
        guard let rig = activeToolNode else { return }

        if snapshot.isDestroyed {
            rig.opacity = max(0.0, rig.opacity - CGFloat(dt * 4.0))
            return
        }

        let targetFX = Float(finiteClamped(snapshot.fingerX, -1.0, 1.0))
        let targetFY = Float(finiteClamped(snapshot.fingerY, -1.0, 1.0))
        let smooth = 1.0 - exp(-dt * 16.0)
        smoothedFingerX += (targetFX - smoothedFingerX) * smooth
        smoothedFingerY += (targetFY - smoothedFingerY) * smooth
        toolMotionPhase += dt

        let interacting = snapshot.isInteracting
        let stress = Float(finiteClamped(snapshot.stressFraction, 0.0, 1.0))
        let heroTop = heroMeshBoundsSize.y
        let hoverBreath = sin(toolMotionPhase * 2.2) * 0.025

        switch snapshot.activeTool {
        case .hinokiKnife:
            rig.opacity = 1.0
            let cutX = interacting ? smoothedFingerX * 0.72 : 0.44
            let chopDrop = toolStrikeImpulse * 0.34 + (interacting ? 0.18 : 0.0)
            let y = max(0.24, heroTop + 0.36 - chopDrop + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.36 : 0.06
            rig.simdPosition = SIMD3<Float>(cutX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.08,
                Float.pi * 0.5 + 0.16,
                -0.18 - toolStrikeImpulse * 0.24
            )

        case .carvingBlade:
            rig.opacity = 1.0
            let glideX = interacting ? smoothedFingerX * 0.74 : -0.34
            let y = max(0.26, heroTop + 0.14 - (interacting ? 0.10 : 0.0) + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.38 : 0.18
            rig.simdPosition = SIMD3<Float>(glideX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.22,
                0.24,
                -0.36 - toolStrikeImpulse * 0.18
            )

        case .brassSpoon:
            rig.opacity = 1.0
            let tapX = interacting ? smoothedFingerX * 0.55 : -0.78
            let strikeDip = toolStrikeImpulse * 0.42
            let y = max(0.32, heroTop + 0.46 - strikeDip + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.35 : 0.22
            rig.simdPosition = SIMD3<Float>(tapX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.14,
                -0.28,
                -0.32 - toolStrikeImpulse * 0.44
            )

        case .walnutRoller:
            rig.opacity = 1.0
            let rollZ = interacting ? smoothedFingerY * 0.62 : -0.58 + sin(toolMotionPhase * 1.4) * 0.08
            let rollX = interacting ? smoothedFingerX * 0.35 : 0.0
            let y = max(0.26, heroTop + 0.22 - (interacting ? 0.14 : 0.0))
            rig.simdPosition = SIMD3<Float>(rollX, y, rollZ)
            rig.simdEulerAngles = SIMD3<Float>(0.0, 0.0, 0.0)
            if let drum = rig.childNode(withName: "rollerDrum", recursively: false) {
                drum.simdEulerAngles = SIMD3<Float>(rollZ * 4.2, 0.0, Float.pi * 0.5)
            }

        case .pinchCrush:
            let showPresence = interacting || stress > 0.08
            rig.opacity = showPresence ? CGFloat(interacting ? 0.88 : 0.52) : 0.22
            let pinchScale = max(0.56, 1.12 - stress * 0.48)
            rig.simdScale = SIMD3<Float>(pinchScale, 1.0, pinchScale)
            rig.simdPosition = SIMD3<Float>(
                interacting ? smoothedFingerX * 0.42 : 0.0,
                heroTop * 0.52 + 0.04,
                interacting ? smoothedFingerY * 0.32 : 0.0
            )
            rig.simdEulerAngles = SIMD3<Float>(0.0, toolMotionPhase * 0.35, 0.0)

        case .burstPop:
            let showPresence = interacting || snapshot.cellsPopped > 0
            rig.opacity = showPresence ? CGFloat(interacting ? 0.90 : 0.48) : 0.24
            let pulse = 1.0 + toolStrikeImpulse * 0.28
            rig.simdScale = SIMD3<Float>(pulse, 1.0, pulse)
            rig.simdPosition = SIMD3<Float>(
                interacting ? smoothedFingerX * 0.72 : 0.0,
                heroTop + 0.08,
                interacting ? smoothedFingerY * 0.68 : 0.0
            )
            rig.simdEulerAngles = SIMD3<Float>(0.0, -toolMotionPhase * 0.45, 0.0)
        }
    }

    // MARK: - Material & Utility Helpers

    private func makeSolidPBRMaterial(
        hex: UInt32,
        roughness: CGFloat,
        metalness: CGFloat
    ) -> SCNMaterial {
        let mat = SCNMaterial()
        mat.lightingModel = .physicallyBased
        mat.diffuse.contents = uiColor(hex: hex)
        mat.roughness.contents = NSNumber(value: Double(min(1.0, max(0.04, roughness))))
        mat.metalness.contents = NSNumber(value: Double(min(1.0, max(0.0, metalness))))
        return mat
    }

    private func makeGlassMaterial(
        tintHex: UInt32,
        transparency: CGFloat,
        roughness: CGFloat
    ) -> SCNMaterial {
        let mat = SCNMaterial()
        mat.lightingModel = .physicallyBased
        mat.diffuse.contents = uiColor(hex: tintHex)
        mat.roughness.contents = NSNumber(value: Double(min(1.0, max(0.03, roughness))))
        mat.metalness.contents = NSNumber(value: 0.04)
        mat.fresnelExponent = 2.1
        mat.transparency = min(1.0, max(0.10, transparency))
        mat.transparencyMode = .aOne
        mat.blendMode = .alpha
        return mat
    }

    private func uiColor(hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let clampedA = alpha.isFinite ? min(1.0, max(0.0, alpha)) : 1.0
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: clampedA)
    }

    private func finiteClamped(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
        guard value.isFinite else { return lower }
        return min(upper, max(lower, value))
    }

    private func clearChildren(of node: SCNNode) {
        for child in node.childNodes {
            child.removeFromParentNode()
        }
    }
}
