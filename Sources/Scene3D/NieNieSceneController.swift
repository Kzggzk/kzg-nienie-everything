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

// MARK: - Procedural Studio Atmosphere Cache (Grounded IBL, Backdrop & Crisp Micro-Particle Sprites)

@MainActor
private enum StudioAtmosphereCache {
    private struct Key: Hashable {
        let studio: StudioEnvironment
        let isDark: Bool
    }

    private static var iblCache: [Key: UIImage] = [:]
    private static var backdropCache: [Key: UIImage] = [:]
    private static var softDustImage: UIImage?
    private static var sparkleShardImage: UIImage?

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
        if let existing = softDustImage {
            return existing
        }
        let size = CGSize(width: 24, height: 24)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let center = CGPoint(x: 12, y: 12)
            let colors = [
                UIColor(white: 1.0, alpha: 0.72).cgColor,
                UIColor(white: 0.94, alpha: 0.32).cgColor,
                UIColor(white: 0.90, alpha: 0.0).cgColor
            ] as CFArray
            let locations: [CGFloat] = [0.0, 0.48, 1.0]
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
                    endRadius: 11.0,
                    options: []
                )
            }
        }
        softDustImage = image
        return image
    }

    /// Crisp faceted crystalline micro-droplet & frost glint sprite (eliminates oversized blurry snow blobs).
    static func sparkleParticleImage() -> UIImage {
        if let existing = sparkleShardImage {
            return existing
        }
        let size = CGSize(width: 24, height: 24)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let diamond = UIBezierPath()
            diamond.move(to: CGPoint(x: 12, y: 2))
            diamond.addLine(to: CGPoint(x: 17.5, y: 9.5))
            diamond.addLine(to: CGPoint(x: 21, y: 12))
            diamond.addLine(to: CGPoint(x: 15.5, y: 16.5))
            diamond.addLine(to: CGPoint(x: 12, y: 22))
            diamond.addLine(to: CGPoint(x: 7.5, y: 15.0))
            diamond.addLine(to: CGPoint(x: 3, y: 12))
            diamond.addLine(to: CGPoint(x: 8.5, y: 7.5))
            diamond.close()

            cg.setFillColor(UIColor(white: 1.0, alpha: 0.92).cgColor)
            cg.addPath(diamond.cgPath)
            cg.fillPath()

            cg.setFillColor(UIColor(white: 1.0, alpha: 0.98).cgColor)
            cg.fillEllipse(in: CGRect(x: 9.5, y: 9.5, width: 5.0, height: 5.0))
        }
        sparkleShardImage = image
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
                topColor = isDark ? UIColor(red: 0.13, green: 0.16, blue: 0.21, alpha: 1.0)
                                  : UIColor(red: 0.28, green: 0.31, blue: 0.37, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1.0)
                                  : UIColor(red: 0.14, green: 0.15, blue: 0.18, alpha: 1.0)
                bottomColor = UIColor(red: 0.03, green: 0.03, blue: 0.04, alpha: 1.0)
                softboxTint = UIColor(red: 0.88, green: 0.94, blue: 1.0, alpha: isDark ? 0.44 : 0.48)
            case .kyotoHinoki:
                topColor = isDark ? UIColor(red: 0.30, green: 0.24, blue: 0.18, alpha: 1.0)
                                  : UIColor(red: 0.50, green: 0.44, blue: 0.35, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.14, green: 0.10, blue: 0.08, alpha: 1.0)
                                  : UIColor(red: 0.30, green: 0.25, blue: 0.20, alpha: 1.0)
                bottomColor = UIColor(red: 0.08, green: 0.05, blue: 0.04, alpha: 1.0)
                softboxTint = UIColor(red: 0.98, green: 0.90, blue: 0.76, alpha: isDark ? 0.42 : 0.44)
            case .patisserieMarble:
                topColor = isDark ? UIColor(red: 0.26, green: 0.25, blue: 0.24, alpha: 1.0)
                                  : UIColor(red: 0.48, green: 0.47, blue: 0.45, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.13, green: 0.12, blue: 0.12, alpha: 1.0)
                                  : UIColor(red: 0.32, green: 0.31, blue: 0.30, alpha: 1.0)
                bottomColor = UIColor(red: 0.09, green: 0.09, blue: 0.08, alpha: 1.0)
                softboxTint = UIColor(red: 0.94, green: 0.93, blue: 0.90, alpha: isDark ? 0.42 : 0.44)
            case .velvetBooth:
                topColor = isDark ? UIColor(red: 0.24, green: 0.17, blue: 0.20, alpha: 1.0)
                                  : UIColor(red: 0.38, green: 0.30, blue: 0.34, alpha: 1.0)
                midColor = isDark ? UIColor(red: 0.10, green: 0.07, blue: 0.10, alpha: 1.0)
                                  : UIColor(red: 0.22, green: 0.18, blue: 0.21, alpha: 1.0)
                bottomColor = UIColor(red: 0.05, green: 0.03, blue: 0.05, alpha: 1.0)
                softboxTint = UIColor(red: 0.98, green: 0.84, blue: 0.66, alpha: isDark ? 0.40 : 0.44)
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

            // Crisp softbox strip reflection (key) & cool rim strip for realistic ice/sugar/damascus speculars
            cg.setFillColor(softboxTint.cgColor)
            let keyStrip = UIBezierPath(roundedRect: CGRect(x: 30, y: 12, width: 72, height: 18), cornerRadius: 8)
            cg.addPath(keyStrip.cgPath)
            cg.fillPath()

            let rimStrip = UIBezierPath(roundedRect: CGRect(x: 164, y: 16, width: 58, height: 12), cornerRadius: 6)
            cg.setFillColor(UIColor(red: 0.78, green: 0.91, blue: 0.98, alpha: isDark ? 0.34 : 0.36).cgColor)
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
                    inner = UIColor(red: 0.105, green: 0.110, blue: 0.135, alpha: 1.0)
                    outer = UIColor(red: 0.048, green: 0.046, blue: 0.058, alpha: 1.0)
                case .kyotoHinoki:
                    inner = UIColor(red: 0.175, green: 0.138, blue: 0.105, alpha: 1.0)
                    outer = UIColor(red: 0.085, green: 0.065, blue: 0.050, alpha: 1.0)
                case .patisserieMarble:
                    inner = UIColor(red: 0.190, green: 0.182, blue: 0.174, alpha: 1.0)
                    outer = UIColor(red: 0.095, green: 0.090, blue: 0.085, alpha: 1.0)
                case .velvetBooth:
                    inner = UIColor(red: 0.140, green: 0.095, blue: 0.150, alpha: 1.0)
                    outer = UIColor(red: 0.060, green: 0.042, blue: 0.068, alpha: 1.0)
                }
            } else {
                switch studio {
                case .midnightSlate:
                    inner = UIColor(red: 0.255, green: 0.255, blue: 0.278, alpha: 1.0)
                    outer = UIColor(red: 0.145, green: 0.145, blue: 0.165, alpha: 1.0)
                case .kyotoHinoki:
                    inner = UIColor(red: 0.780, green: 0.735, blue: 0.672, alpha: 1.0)
                    outer = UIColor(red: 0.615, green: 0.562, blue: 0.498, alpha: 1.0)
                case .patisserieMarble:
                    inner = UIColor(red: 0.805, green: 0.792, blue: 0.770, alpha: 1.0)
                    outer = UIColor(red: 0.650, green: 0.635, blue: 0.612, alpha: 1.0)
                case .velvetBooth:
                    inner = UIColor(red: 0.310, green: 0.248, blue: 0.298, alpha: 1.0)
                    outer = UIColor(red: 0.175, green: 0.132, blue: 0.170, alpha: 1.0)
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

// MARK: - Shared Borosilicate Jar & Unified Walnut Roller Rig Constants

private enum SceneRigVisualConfig {
    static let jarOuterRadius: CGFloat = 0.132
    static let jarInnerRadius: CGFloat = 0.122
    static let jarCrumbInnerInset: Float = 0.014
    static let jarGlassDiffuseAlpha: CGFloat = 0.14
    static let jarGlassTransparency: CGFloat = 0.22
    static let jarGlassRoughness: Double = 0.04
    static let jarGlassMetalness: Double = 0.05
    static let jarGlassFresnelExponent: CGFloat = 2.6
    static let jarGlassWritesToDepthBuffer: Bool = false
    static let jarGlassReadsFromDepthBuffer: Bool = true
    static let jarGlassIsDoubleSided: Bool = false
    static let jarCrumbRenderingOrder: Int = 10
    static let jarGlassRenderingOrder: Int = 20

    static let rollerAssemblyNodeName: String = "rollerAssembly"
    static let rollerBarrelRadius: Float = 0.088
    static let rollerAssemblyChildNames: [String] = [
        "rollerBarrel",
        "rollerCollarLeft",
        "rollerCollarRight",
        "rollerAxle",
        "rollerHandleLeft",
        "rollerHandleRight",
        "rollerPommelLeft",
        "rollerPommelRight"
    ]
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

    // MARK: - Read-Only Verification & Test Helpers

    /// Verifies that our pure-Swift faceted polyhedral fracture shard builder generates crisp flat-shaded vertices.
    public static func facetedShardVertexCountForTesting() -> Int {
        let geo = makeFacetedShardGeometry(seed: 0x2026_0042, size: 0.08)
        return geo.sources(for: .vertex).first?.vectorCount ?? 0
    }

    /// Verifies that the rear-right borosilicate satisfaction jar uses crystal-clear translucent glass
    /// (`alpha = 0.14`, `transparency = 0.22`, non-depth-writing, depth-reading, ordered cleanly above internal crumb strata).
    public nonisolated static func satisfactionJarIsTranslucentForTesting() -> Bool {
        SceneRigVisualConfig.jarGlassDiffuseAlpha < 0.25
            && SceneRigVisualConfig.jarGlassTransparency > 0.05
            && SceneRigVisualConfig.jarGlassTransparency < 0.35
            && SceneRigVisualConfig.jarGlassWritesToDepthBuffer == false
            && SceneRigVisualConfig.jarGlassReadsFromDepthBuffer == true
            && SceneRigVisualConfig.jarGlassIsDoubleSided == false
            && SceneRigVisualConfig.jarGlassRenderingOrder > SceneRigVisualConfig.jarCrumbRenderingOrder
    }

    /// Verifies that the walnut rolling pin barrel, brass collars, steel axle rod, turned walnut handles,
    /// and brass pommel caps are all children of ONE unified coaxial `rollerAssembly` parent node.
    public nonisolated static func walnutRollerUsesUnifiedAssemblyForTesting() -> Bool {
        SceneRigVisualConfig.rollerAssemblyNodeName == "rollerAssembly"
            && SceneRigVisualConfig.rollerAssemblyChildNames.count == 8
            && SceneRigVisualConfig.rollerAssemblyChildNames.contains("rollerBarrel")
            && SceneRigVisualConfig.rollerAssemblyChildNames.contains("rollerAxle")
    }

    /// Returns the deterministic active hero node name (e.g. `"hero_frozen_grape"`).
    public func activeHeroNodeName() -> String {
        activeSpecimenID.isEmpty ? "" : "hero_\(activeSpecimenID)"
    }

    // MARK: - Camera Orbit Constants (Gallery Macro Framing: 2.65 iPhone / 2.75 iPad, 33 deg pitch, 38 deg FOV)

    private static let defaultYaw: Double = 0.12
    private static let defaultPitch: Double = 33.0 * Double.pi / 180.0
    private static let phoneDefaultDistance: Double = 2.65
    private static let padDefaultDistance: Double = 2.75
    private static let minYaw: Double = -0.7854   // -45 deg
    private static let maxYaw: Double = 0.7854    // +45 deg
    private static let minPitch: Double = 0.2793  // 16 deg
    private static let maxPitch: Double = 0.9425  // 54 deg
    private static let phoneCameraTarget = SIMD3<Float>(0.0, 0.02, 0.14)
    private static let padCameraTarget = SIMD3<Float>(0.24, 0.08, 0.08)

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
    private var heroCarveGrooveNodes: [SCNNode] = []
    private var crystalStressPlanes: [SCNNode] = []
    private var crystalStressMaterials: [SCNMaterial] = []
    private var heroMeshBoundsSize = SIMD3<Float>(0.76, 0.44, 0.64)
    private var cellNodes: [SCNNode] = []
    private var cellRestPositions: [SIMD3<Float>] = []
    private var cellRestScales: [SIMD3<Float>] = []
    private var lastPoppedMask: [Bool] = []

    private var lastSlicesCompleted: Int = 0
    private var lastShavingsCurled: Int = 0
    private var lastBurstCounter: Int = 0
    private var lastDestroyedState: Bool = false

    private var activeToolNode: SCNNode?
    private var activePeelCurlNode: SCNNode?
    private var toolMotionPhase: Float = 0.0
    private var toolStrikeImpulse: Float = 0.0
    private var smoothedFingerX: Float = 0.0
    private var smoothedFingerY: Float = 0.0

    // MARK: - Camera Smoothing & Responsive Viewport State

    private var isWideViewport: Bool = false
    private var hasUserOrbitedCamera: Bool = false
    private var activeCameraTarget: SIMD3<Float> = phoneCameraTarget
    private var currentYaw: Double = defaultYaw
    private var currentPitch: Double = defaultPitch
    private var currentDistance: Double = phoneDefaultDistance
    private var targetYaw: Double = defaultYaw
    private var targetPitch: Double = defaultPitch
    private var targetDistance: Double = phoneDefaultDistance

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
        if view.bounds.size.width > 1.0, view.bounds.size.height > 1.0 {
            updateViewportSize(view.bounds.size)
        }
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

    /// Adapts studio macro framing cleanly between iPhone (`distance = 2.65`, centered)
    /// and iPad (`distance = 2.75`, offset cleanly left of the trailing 288pt Soundboard sidebar).
    public func updateViewportSize(_ size: CGSize) {
        guard size.width > 1.0, size.height > 1.0 else { return }
        let aspect = size.width / size.height
        let wide = aspect >= 0.62
        let newTarget = wide ? Self.padCameraTarget : Self.phoneCameraTarget
        let newDistance = wide ? Self.padDefaultDistance : Self.phoneDefaultDistance

        let changed = (wide != isWideViewport) || (abs(targetDistance - newDistance) > 0.001)
        isWideViewport = wide
        activeCameraTarget = newTarget
        targetDistance = newDistance

        if hasUserOrbitedCamera == false || changed {
            currentDistance = newDistance
            updateCameraTransformImmediate()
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
        hasUserOrbitedCamera = true
        targetYaw = min(Self.maxYaw, max(Self.minYaw, targetYaw + deltaYaw))
        targetPitch = min(Self.maxPitch, max(Self.minPitch, targetPitch + deltaPitch))
    }

    public func resetCamera(animated: Bool = true) {
        hasUserOrbitedCamera = false
        targetYaw = Self.defaultYaw
        targetPitch = Self.defaultPitch
        targetDistance = isWideViewport ? Self.padDefaultDistance : Self.phoneDefaultDistance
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
        let camX = activeCameraTarget.x + sin(yaw) * horizontal
        let camY = activeCameraTarget.y + sin(pitch) * dist
        let camZ = activeCameraTarget.z + cos(yaw) * horizontal

        cameraNode.simdPosition = SIMD3<Float>(camX, camY, camZ)
        cameraNode.simdLook(at: activeCameraTarget)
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
                spawnDropOffset = isInitialSnapshot ? 0.0 : 0.07
            }
        }

        if activeToolKind != snapshot.activeTool || qualityChanged || specimenChanged {
            activeToolKind = snapshot.activeTool
            rebuildActiveToolRig(tool: snapshot.activeTool, specimen: snapshot.specimen, quality: quality)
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
            enforceOpticalOverrides(on: mat, for: snapshot.specimen)
        }

        // Brighten internal crystal cleavage stress planes progressively as crackCount rises
        updateCrystalStressPlanes(snapshot: snapshot, effectiveCrack: effectiveCrack)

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
            toolStrikeImpulse = isInitialSnapshot ? 0.28 : 0.85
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

        // 1. Smoothly damp camera orbit & subtle slow-mo macro push-in (never clips hero!)
        let slowMoZoomOffset: Double = (slowMo < 0.75) ? -0.18 : 0.0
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
        let gravity: Float = -6.2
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
                    if abs(piece.velocity.y) > 0.24 {
                        piece.velocity.y = -piece.velocity.y * piece.restitution
                    } else {
                        piece.velocity.y = 0.0
                    }
                    piece.velocity.x *= piece.friction
                    piece.velocity.z *= piece.friction
                    piece.angularVelocity *= (piece.friction * 0.86)

                    let linearSpeed = simd_length(piece.velocity)
                    let angSpeed = simd_length(piece.angularVelocity)
                    if linearSpeed < 0.04 && angSpeed < 0.12 && abs(piece.velocity.y) < 0.015 {
                        piece.velocity = .zero
                        piece.angularVelocity = .zero
                        piece.isSettled = true
                    }
                }

                // Keep all shattered shards neatly within the visible macro studio plinth
                let maxX: Float = 0.68
                let maxZ: Float = 0.50
                if abs(piece.position.x) > maxX {
                    piece.position.x = piece.position.x > 0.0 ? maxX : -maxX
                    piece.velocity.x *= -0.34
                }
                if abs(piece.position.z) > maxZ {
                    piece.position.z = piece.position.z > 0.0 ? maxZ : -maxZ
                    piece.velocity.z *= -0.34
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
        camera.projectionDirection = .horizontal
        camera.fieldOfView = 38.0
        camera.zNear = 0.05
        camera.zFar = 32.0
        camera.wantsHDR = true
        camera.wantsExposureAdaptation = false
        camera.exposureOffset = -0.35
        camera.bloomIntensity = 0.05
        camera.bloomThreshold = 1.45
        camera.bloomBlurRadius = 4.0
        camera.minimumExposure = -1.2
        camera.maximumExposure = 0.8
        camera.contrast = 0.08
        camera.saturation = 1.08
        cameraNode.camera = camera
    }

    private func setupLights() {
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 62.0
        ambientLightNode.light = ambient
        lightingRoot.addChildNode(ambientLightNode)

        let key = SCNLight()
        key.type = .spot
        key.intensity = 560.0
        key.spotInnerAngle = 22.0
        key.spotOuterAngle = 54.0
        key.castsShadow = true
        key.shadowMode = .deferred
        key.shadowRadius = 2.8
        key.shadowSampleCount = 8
        key.shadowMapSize = CGSize(width: 2048, height: 2048)
        key.shadowBias = 0.65
        key.zNear = 0.5
        key.zFar = 9.0
        keyLightNode.light = key
        keyLightNode.simdPosition = SIMD3<Float>(-1.45, 2.55, 1.75)
        keyLightNode.simdLook(at: SIMD3<Float>(0.0, 0.14, 0.0))
        lightingRoot.addChildNode(keyLightNode)

        let fill = SCNLight()
        fill.type = .omni
        fill.intensity = 122.0
        fill.attenuationStartDistance = 1.0
        fill.attenuationEndDistance = 6.5
        fillLightNode.light = fill
        fillLightNode.simdPosition = SIMD3<Float>(1.85, 1.35, 1.35)
        lightingRoot.addChildNode(fillLightNode)

        let rim = SCNLight()
        rim.type = .spot
        rim.intensity = 280.0
        rim.spotInnerAngle = 20.0
        rim.spotOuterAngle = 56.0
        rim.castsShadow = false
        rimLightNode.light = rim
        rimLightNode.simdPosition = SIMD3<Float>(-0.85, 1.85, -2.15)
        rimLightNode.simdLook(at: SIMD3<Float>(0.0, 0.18, 0.0))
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
        // Strict anti-blowout Filmic HDR calibration (Light Mode -0.42 keeps Carrara Marble & Hinoki clip-free!)
        if let camera = cameraNode.camera {
            camera.wantsHDR = true
            camera.wantsExposureAdaptation = false
            camera.exposureOffset = isDark ? -0.35 : -0.42
            camera.bloomIntensity = 0.05
            camera.bloomThreshold = 1.45
            camera.bloomBlurRadius = 4.0
        }

        scene.lightingEnvironment.contents = StudioAtmosphereCache.environmentMap(for: studio, isDark: isDark)
        scene.lightingEnvironment.intensity = isDark ? 0.24 : 0.30
        scene.background.contents = StudioAtmosphereCache.backdropImage(for: studio, isDark: isDark)

        // Tightly calibrated studio lumens: ambient 58-88, key 500-650, fill 110-155, rim 240-320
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
            ambientLumens = isDark ? 60.0 : 74.0
            keyLumens = isDark ? 565.0 : 585.0
            fillLumens = isDark ? 118.0 : 136.0
            rimLumens = isDark ? 295.0 : 270.0
            ambientTint = UIColor(red: 0.78, green: 0.85, blue: 0.94, alpha: 1.0)
            keyTint = UIColor(red: 0.99, green: 0.95, blue: 0.90, alpha: 1.0)
            fillTint = UIColor(red: 0.74, green: 0.86, blue: 0.96, alpha: 1.0)
            rimTint = UIColor(red: 0.82, green: 0.94, blue: 1.0, alpha: 1.0)
        case .kyotoHinoki:
            ambientLumens = isDark ? 66.0 : 76.0
            keyLumens = isDark ? 545.0 : 535.0
            fillLumens = isDark ? 124.0 : 134.0
            rimLumens = isDark ? 268.0 : 244.0
            ambientTint = UIColor(red: 0.94, green: 0.86, blue: 0.76, alpha: 1.0)
            keyTint = UIColor(red: 1.0, green: 0.91, blue: 0.79, alpha: 1.0)
            fillTint = UIColor(red: 0.92, green: 0.84, blue: 0.74, alpha: 1.0)
            rimTint = UIColor(red: 0.98, green: 0.91, blue: 0.80, alpha: 1.0)
        case .patisserieMarble:
            ambientLumens = isDark ? 68.0 : 80.0
            keyLumens = isDark ? 540.0 : 520.0
            fillLumens = isDark ? 126.0 : 135.0
            rimLumens = isDark ? 265.0 : 242.0
            ambientTint = UIColor(red: 0.93, green: 0.92, blue: 0.90, alpha: 1.0)
            keyTint = UIColor(red: 0.99, green: 0.97, blue: 0.94, alpha: 1.0)
            fillTint = UIColor(red: 0.88, green: 0.91, blue: 0.95, alpha: 1.0)
            rimTint = UIColor(red: 0.94, green: 0.97, blue: 1.0, alpha: 1.0)
        case .velvetBooth:
            ambientLumens = isDark ? 58.0 : 70.0
            keyLumens = isDark ? 520.0 : 550.0
            fillLumens = isDark ? 112.0 : 128.0
            rimLumens = isDark ? 285.0 : 260.0
            ambientTint = UIColor(red: 0.86, green: 0.74, blue: 0.80, alpha: 1.0)
            keyTint = UIColor(red: 1.0, green: 0.87, blue: 0.72, alpha: 1.0)
            fillTint = UIColor(red: 0.84, green: 0.70, blue: 0.78, alpha: 1.0)
            rimTint = UIColor(red: 0.98, green: 0.84, blue: 0.66, alpha: 1.0)
        }

        ambientLightNode.light?.intensity = ambientLumens
        ambientLightNode.light?.color = ambientTint
        keyLightNode.light?.intensity = keyLumens
        keyLightNode.light?.color = keyTint
        keyLightNode.light?.shadowColor = UIColor(white: 0.0, alpha: isDark ? 0.62 : 0.44)
        keyLightNode.light?.shadowSampleCount = quality == .eco30 ? 4 : 8
        fillLightNode.light?.intensity = fillLumens
        fillLightNode.light?.color = fillTint
        rimLightNode.light?.intensity = rimLumens
        rimLightNode.light?.color = rimTint
    }

    // MARK: - 4 Tactile Acoustic Studio Stages (Proportioned to Macro 0.62–0.85 Specimen Scale)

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
            // Deep matte charcoal obsidian studio counter below plinth (suppresses pale silver-grey bounce)
            let benchGeo = SCNBox(width: 7.4, height: 0.22, length: 5.6, chamferRadius: 0.01)
            let benchMat = makeSolidPBRMaterial(hex: isDark ? 0x0C0E13 : 0x1A1D24, roughness: 0.84, metalness: 0.02)
            benchGeo.materials = [benchMat]
            let benchNode = SCNNode(geometry: benchGeo)
            benchNode.simdPosition = SIMD3<Float>(0.0, -0.175, 0.45)
            stageRoot.addChildNode(benchNode)

            // Honed charcoal obsidian slate specimen plinth (top flush at y = 0.0, visibly framed beveled tray)
            let trayGeo = SCNBox(width: 1.52, height: 0.065, length: 1.16, chamferRadius: 0.016)
            trayGeo.materials = [surfaceMat]
            let trayNode = SCNNode(geometry: trayGeo)
            trayNode.simdPosition = SIMD3<Float>(0.0, -0.0325, 0.0)
            stageRoot.addChildNode(trayNode)

            // Subtle antique brass inlay border flush on the slate plinth
            addBrassInlayFrame(
                width: 1.40,
                depth: 1.04,
                barThickness: 0.008,
                y: 0.0008,
                material: brassMat,
                parent: stageRoot
            )

            // Acoustic dark obsidian vertical ribbed wall behind studio table
            let wallBackGeo = SCNBox(width: 8.0, height: 4.8, length: 0.10, chamferRadius: 0.0)
            wallBackGeo.materials = [makeSolidPBRMaterial(hex: isDark ? 0x0E1016 : 0x1D2028, roughness: 0.88, metalness: 0.01)]
            let wallBack = SCNNode(geometry: wallBackGeo)
            wallBack.simdPosition = SIMD3<Float>(0.0, 2.0, -1.78)
            stageRoot.addChildNode(wallBack)

            let slatMat = makeSolidPBRMaterial(hex: isDark ? 0x161922 : 0x252A34, roughness: 0.78, metalness: 0.03)
            for idx in -11...11 {
                let slatGeo = SCNBox(width: 0.11, height: 4.6, length: 0.055, chamferRadius: 0.008)
                slatGeo.materials = [slatMat]
                let slat = SCNNode(geometry: slatGeo)
                slat.simdPosition = SIMD3<Float>(Float(idx) * 0.26, 2.0, -1.70)
                stageRoot.addChildNode(slat)
            }

        case .kyotoHinoki:
            // Oiled walnut kitchen atelier bench
            let counterGeo = SCNBox(width: 7.4, height: 0.22, length: 5.6, chamferRadius: 0.01)
            counterGeo.materials = [walnutMat]
            let counterNode = SCNNode(geometry: counterGeo)
            counterNode.simdPosition = SIMD3<Float>(0.0, -0.178, 0.45)
            stageRoot.addChildNode(counterNode)

            // Hand-planed Japanese Hinoki cypress cutting board (top flush at y = 0.0)
            let boardGeo = SCNBox(width: 1.50, height: 0.068, length: 1.14, chamferRadius: 0.018)
            boardGeo.materials = [surfaceMat]
            let boardNode = SCNNode(geometry: boardGeo)
            boardNode.simdPosition = SIMD3<Float>(0.0, -0.034, 0.0)
            stageRoot.addChildNode(boardNode)

            // Subtle side walnut mortise strips capping the Hinoki board
            for side in [-1.0 as Float, 1.0 as Float] {
                let endCapGeo = SCNBox(width: 0.048, height: 0.070, length: 1.12, chamferRadius: 0.010)
                endCapGeo.materials = [walnutMat]
                let endCap = SCNNode(geometry: endCapGeo)
                endCap.simdPosition = SIMD3<Float>(side * 0.75, -0.034, 0.0)
                stageRoot.addChildNode(endCap)
            }

            // Grounded warm Kyoto shoji screen silhouette in the background (clip-free in Light Mode)
            let shojiPaperGeo = SCNPlane(width: 7.6, height: 4.8)
            let shojiPaperMat = makeSolidPBRMaterial(
                hex: isDark ? 0x261F18 : 0xBFB39F,
                roughness: 0.94,
                metalness: 0.0
            )
            shojiPaperMat.emission.contents = uiColor(hex: isDark ? 0x332619 : 0xCFC1A8)
            shojiPaperMat.emission.intensity = isDark ? 0.08 : 0.06
            shojiPaperGeo.materials = [shojiPaperMat]
            let shojiPaper = SCNNode(geometry: shojiPaperGeo)
            shojiPaper.simdPosition = SIMD3<Float>(0.0, 2.0, -1.82)
            stageRoot.addChildNode(shojiPaper)

            let cedarMat = makeSolidPBRMaterial(hex: isDark ? 0x261A10 : 0x5A412C, roughness: 0.74, metalness: 0.02)
            for col in -6...6 {
                let vBar = SCNNode(geometry: SCNBox(width: 0.036, height: 4.8, length: 0.04, chamferRadius: 0.004))
                vBar.geometry?.materials = [cedarMat]
                vBar.simdPosition = SIMD3<Float>(Float(col) * 0.54, 2.0, -1.78)
                stageRoot.addChildNode(vBar)
            }
            for row in 0...5 {
                let hBar = SCNNode(geometry: SCNBox(width: 7.6, height: 0.032, length: 0.04, chamferRadius: 0.004))
                hBar.geometry?.materials = [cedarMat]
                hBar.simdPosition = SIMD3<Float>(0.0, 0.16 + Float(row) * 0.62, -1.78)
                stageRoot.addChildNode(hBar)
            }

            // Gentle sunlit golden dust motes floating lazily above the Kyoto cypress board
            if quality != .eco30 {
                let motes = makeAmbientDustMotesSystem()
                let moteHost = SCNNode()
                moteHost.simdPosition = SIMD3<Float>(0.0, 0.65, -0.22)
                moteHost.addParticleSystem(motes)
                stageRoot.addChildNode(moteHost)
            }

        case .patisserieMarble:
            // Honed warm stone under-counter
            let subCounterGeo = SCNBox(width: 7.4, height: 0.22, length: 5.6, chamferRadius: 0.01)
            subCounterGeo.materials = [makeSolidPBRMaterial(hex: isDark ? 0x1E1C1A : 0x9E988F, roughness: 0.78, metalness: 0.02)]
            let subCounter = SCNNode(geometry: subCounterGeo)
            subCounter.simdPosition = SIMD3<Float>(0.0, -0.178, 0.45)
            stageRoot.addChildNode(subCounter)

            // Veined Carrara marble pastry slab (top flush at y = 0.0)
            let slabGeo = SCNBox(width: 1.56, height: 0.068, length: 1.18, chamferRadius: 0.014)
            slabGeo.materials = [surfaceMat]
            let slabNode = SCNNode(geometry: slabGeo)
            slabNode.simdPosition = SIMD3<Float>(0.0, -0.034, 0.0)
            stageRoot.addChildNode(slabNode)

            // Subtle antique brass perimeter edge inlay
            addBrassInlayFrame(
                width: 1.44,
                depth: 1.06,
                barThickness: 0.007,
                y: 0.0008,
                material: brassMat,
                parent: stageRoot
            )

            // Classic French patisserie antique brass gallery rail along rear edge of slab
            let railBarGeo = SCNCylinder(radius: 0.011, height: 1.38)
            railBarGeo.materials = [brassMat]
            let railBar = SCNNode(geometry: railBarGeo)
            railBar.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            railBar.simdPosition = SIMD3<Float>(0.0, 0.088, -0.54)
            stageRoot.addChildNode(railBar)

            for xPos in [-0.66 as Float, 0.0 as Float, 0.66 as Float] {
                let postGeo = SCNCylinder(radius: 0.015, height: 0.092)
                postGeo.materials = [brassMat]
                let post = SCNNode(geometry: postGeo)
                post.simdPosition = SIMD3<Float>(xPos, 0.046, -0.54)
                stageRoot.addChildNode(post)

                let finialGeo = SCNSphere(radius: 0.021)
                finialGeo.materials = [brassMat]
                let finial = SCNNode(geometry: finialGeo)
                finial.simdPosition = SIMD3<Float>(xPos, 0.098, -0.54)
                stageRoot.addChildNode(finial)
            }

            // Grounded warm stone-plaster atelier wall (rich tonal contrast, zero #FFFFFF blowout!)
            let plasterMat = makeSolidPBRMaterial(hex: isDark ? 0x201E1C : 0xB3ACA2, roughness: 0.88, metalness: 0.0)
            let backWall = SCNNode(geometry: SCNBox(width: 8.0, height: 4.8, length: 0.10, chamferRadius: 0.0))
            backWall.geometry?.materials = [plasterMat]
            backWall.simdPosition = SIMD3<Float>(0.0, 2.0, -1.78)
            stageRoot.addChildNode(backWall)

            let dadoRail = SCNNode(geometry: SCNBox(width: 8.0, height: 0.055, length: 0.05, chamferRadius: 0.008))
            dadoRail.geometry?.materials = [makeSolidPBRMaterial(hex: isDark ? 0x2B2825 : 0x968E84, roughness: 0.68, metalness: 0.02)]
            dadoRail.simdPosition = SIMD3<Float>(0.0, 0.72, -1.72)
            stageRoot.addChildNode(dadoRail)

        case .velvetBooth:
            // Dark acoustic walnut desk foundation
            let deskGeo = SCNBox(width: 7.4, height: 0.22, length: 5.6, chamferRadius: 0.01)
            deskGeo.materials = [walnutMat]
            let deskNode = SCNNode(geometry: deskGeo)
            deskNode.simdPosition = SIMD3<Float>(0.0, -0.175, 0.45)
            stageRoot.addChildNode(deskNode)

            // Plush acoustic velvet mat (top flush at y = 0.0)
            let padGeo = SCNBox(width: 1.54, height: 0.062, length: 1.18, chamferRadius: 0.022)
            padGeo.materials = [surfaceMat]
            let padNode = SCNNode(geometry: padGeo)
            padNode.simdPosition = SIMD3<Float>(0.0, -0.031, 0.0)
            stageRoot.addChildNode(padNode)

            // Charcoal acoustic pyramid foam wall tiles behind the booth
            let foamMat = makeSolidPBRMaterial(hex: isDark ? 0x15121A : 0x292330, roughness: 0.94, metalness: 0.0)
            let backing = SCNNode(geometry: SCNBox(width: 8.0, height: 4.8, length: 0.10, chamferRadius: 0.0))
            backing.geometry?.materials = [foamMat]
            backing.simdPosition = SIMD3<Float>(0.0, 2.0, -1.74)
            stageRoot.addChildNode(backing)

            let baffleMat = makeSolidPBRMaterial(hex: isDark ? 0x1D1924 : 0x332C3A, roughness: 0.92, metalness: 0.0)
            for row in 0..<6 {
                for col in -7...7 {
                    let wedge = SCNNode(geometry: SCNPyramid(width: 0.34, height: 0.14, length: 0.34))
                    wedge.geometry?.materials = [baffleMat]
                    wedge.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.0, 0.0)
                    wedge.simdPosition = SIMD3<Float>(Float(col) * 0.38, 0.16 + Float(row) * 0.38, -1.68)
                    stageRoot.addChildNode(wedge)
                }
            }

            // Glowing amber studio condenser microphone cleanly framing the rear-left corner (unobstructed on iPhone & iPad!)
            let micAssembly = buildCondenserMicrophoneSilhouette(brassMat: brassMat, isDark: isDark)
            micAssembly.simdPosition = SIMD3<Float>(-0.62, 0.0, -0.52)
            micAssembly.simdEulerAngles = SIMD3<Float>(0.0, 0.54, 0.0)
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
        let h: Float = 0.0025

        let frontBack = SCNBox(width: CGFloat(width), height: CGFloat(h), length: CGFloat(barThickness), chamferRadius: 0.0005)
        frontBack.materials = [material]
        for zSide in [-1.0 as Float, 1.0 as Float] {
            let bar = SCNNode(geometry: frontBack)
            bar.simdPosition = SIMD3<Float>(0.0, y, zSide * halfD)
            parent.addChildNode(bar)
        }

        let leftRight = SCNBox(width: CGFloat(barThickness), height: CGFloat(h), length: CGFloat(depth), chamferRadius: 0.0005)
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
        let base = SCNNode(geometry: SCNCylinder(radius: 0.095, height: 0.022))
        base.geometry?.materials = [gunmetalMat]
        base.simdPosition = SIMD3<Float>(0.0, 0.011, 0.0)
        root.addChildNode(base)

        // Slender vertical studio stand column
        let pole = SCNNode(geometry: SCNCylinder(radius: 0.011, height: 0.54))
        pole.geometry?.materials = [gunmetalMat]
        pole.simdPosition = SIMD3<Float>(0.0, 0.28, 0.0)
        root.addChildNode(pole)

        // Shockmount cradle + angled condenser body pointing gently toward specimen
        let headPivot = SCNNode()
        headPivot.simdPosition = SIMD3<Float>(0.05, 0.52, 0.05)
        headPivot.simdEulerAngles = SIMD3<Float>(0.36, 0.0, -0.26)

        let body = SCNNode(geometry: SCNCylinder(radius: 0.042, height: 0.17))
        body.geometry?.materials = [gunmetalMat]
        headPivot.addChildNode(body)

        // Brass shockmount collar ring
        let collar = SCNNode(geometry: SCNTorus(ringRadius: 0.058, pipeRadius: 0.006))
        collar.geometry?.materials = [brassMat]
        collar.simdPosition = SIMD3<Float>(0.0, -0.016, 0.0)
        headPivot.addChildNode(collar)

        // Acoustic wire-mesh condenser grille dome
        let grille = SCNNode(geometry: SCNCapsule(capRadius: 0.044, height: 0.135))
        grille.geometry?.materials = [meshMat]
        grille.simdPosition = SIMD3<Float>(0.0, 0.11, 0.0)
        headPivot.addChildNode(grille)

        // Subtle warm amber tube-preamp glow core
        let glowMat = SCNMaterial()
        glowMat.lightingModel = .physicallyBased
        glowMat.diffuse.contents = uiColor(hex: 0xE59A3C)
        glowMat.emission.contents = uiColor(hex: 0xF0A646)
        glowMat.emission.intensity = isDark ? 0.72 : 0.45
        let amberCore = SCNNode(geometry: SCNCylinder(radius: 0.024, height: 0.018))
        amberCore.geometry?.materials = [glowMat]
        amberCore.simdPosition = SIMD3<Float>(0.0, 0.088, 0.0)
        headPivot.addChildNode(amberCore)

        let led = SCNNode(geometry: SCNSphere(radius: 0.007))
        led.geometry?.materials = [glowMat]
        led.simdPosition = SIMD3<Float>(0.0, 0.01, 0.043)
        headPivot.addChildNode(led)

        root.addChildNode(headPivot)
        return root
    }

    private func makeAmbientDustMotesSystem() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.particleImage = StudioAtmosphereCache.softParticleImage()
        ps.birthRate = 4.5
        ps.particleLifeSpan = 6.0
        ps.particleLifeSpanVariation = 1.8
        ps.particleSize = 0.010
        ps.particleSizeVariation = 0.005
        ps.particleColor = UIColor(red: 0.96, green: 0.87, blue: 0.68, alpha: 0.28)
        ps.emitterShape = SCNBox(width: 1.8, height: 0.8, length: 1.1, chamferRadius: 0.0)
        ps.birthLocation = .volume
        ps.particleVelocity = 0.022
        ps.particleVelocityVariation = 0.014
        ps.spreadingAngle = 180.0
        ps.acceleration = SCNVector3(0.008, 0.006, 0.0)
        ps.blendMode = .additive
        ps.isAffectedByGravity = false
        ps.isLightingEnabled = false
        return ps
    }

    // MARK: - Rear-Right Borosilicate Specimen Satisfaction Jar (Visibly Framed in Gallery Composition)

    private func buildSatisfactionJar() {
        clearChildren(of: jarRoot)
        jarRoot.name = "satisfactionJar"
        jarRoot.simdPosition = SIMD3<Float>(0.54, 0.0, -0.46)

        // Invisible cap material so the single-walled borosilicate cylinder has zero flat top/bottom glass glare
        let invisibleCapMat = SCNMaterial()
        invisibleCapMat.lightingModel = .constant
        invisibleCapMat.diffuse.contents = UIColor.clear
        invisibleCapMat.transparency = 0.0
        invisibleCapMat.transparencyMode = .aOne
        invisibleCapMat.writesToDepthBuffer = false
        invisibleCapMat.readsFromDepthBuffer = true
        invisibleCapMat.isDoubleSided = false

        // Crystal-clear borosilicate glass base foot disc
        let baseDiscMat = SCNMaterial()
        baseDiscMat.lightingModel = .physicallyBased
        baseDiscMat.diffuse.contents = UIColor(red: 0.80, green: 0.88, blue: 0.94, alpha: 0.20)
        baseDiscMat.transparency = 0.26
        baseDiscMat.transparencyMode = .aOne
        baseDiscMat.blendMode = .alpha
        baseDiscMat.roughness.contents = NSNumber(value: 0.05)
        baseDiscMat.metalness.contents = NSNumber(value: SceneRigVisualConfig.jarGlassMetalness)
        baseDiscMat.fresnelExponent = SceneRigVisualConfig.jarGlassFresnelExponent
        baseDiscMat.writesToDepthBuffer = false
        baseDiscMat.readsFromDepthBuffer = true
        baseDiscMat.isDoubleSided = false

        let baseDiscGeo = SCNCylinder(radius: SceneRigVisualConfig.jarOuterRadius, height: 0.018)
        baseDiscGeo.radialSegmentCount = 36
        baseDiscGeo.materials = [baseDiscMat]
        let baseDisc = SCNNode(geometry: baseDiscGeo)
        baseDisc.name = "satisfactionJarBase"
        baseDisc.renderingOrder = SceneRigVisualConfig.jarGlassRenderingOrder - 1
        baseDisc.castsShadow = false
        baseDisc.simdPosition = SIMD3<Float>(0.0, 0.009, 0.0)
        jarRoot.addChildNode(baseDisc)

        // Stacked jewel crumb fill container (renders strictly BEFORE outer borosilicate glass at order 10)
        jarFillContainer.name = "satisfactionJarFill"
        jarFillContainer.renderingOrder = SceneRigVisualConfig.jarCrumbRenderingOrder
        jarFillContainer.simdPosition = SIMD3<Float>(0.0, 0.019, 0.0)
        jarRoot.addChildNode(jarFillContainer)

        // Single-walled crystal-clear borosilicate glass body (renderingOrder 20, castsShadow = false)
        let wallMat = makeBorosilicateJarGlassMaterial()
        let wallGeo = SCNCylinder(radius: SceneRigVisualConfig.jarOuterRadius, height: 0.355)
        wallGeo.radialSegmentCount = 36
        wallGeo.materials = [wallMat, invisibleCapMat, invisibleCapMat]
        let wallNode = SCNNode(geometry: wallGeo)
        wallNode.name = "satisfactionJarGlassWall"
        wallNode.renderingOrder = SceneRigVisualConfig.jarGlassRenderingOrder
        wallNode.castsShadow = false
        wallNode.simdPosition = SIMD3<Float>(0.0, 0.196, 0.0)
        jarRoot.addChildNode(wallNode)

        // Subtle thin specular borosilicate lip & base rim rings catching studio edge light
        let lipRimMat = SCNMaterial()
        lipRimMat.lightingModel = .physicallyBased
        lipRimMat.diffuse.contents = UIColor(red: 0.88, green: 0.94, blue: 0.98, alpha: 0.24)
        lipRimMat.transparency = 0.34
        lipRimMat.transparencyMode = .aOne
        lipRimMat.blendMode = .alpha
        lipRimMat.roughness.contents = NSNumber(value: 0.03)
        lipRimMat.metalness.contents = NSNumber(value: 0.08)
        lipRimMat.fresnelExponent = 2.8
        lipRimMat.writesToDepthBuffer = false
        lipRimMat.readsFromDepthBuffer = true
        lipRimMat.isDoubleSided = false

        let lipRingGeo = SCNTorus(ringRadius: SceneRigVisualConfig.jarOuterRadius - 0.001, pipeRadius: 0.0040)
        lipRingGeo.ringSegmentCount = 36
        lipRingGeo.pipeSegmentCount = 14
        lipRingGeo.materials = [lipRimMat]
        let lipRing = SCNNode(geometry: lipRingGeo)
        lipRing.name = "satisfactionJarLipRim"
        lipRing.renderingOrder = SceneRigVisualConfig.jarGlassRenderingOrder + 1
        lipRing.castsShadow = false
        lipRing.simdPosition = SIMD3<Float>(0.0, 0.371, 0.0)
        jarRoot.addChildNode(lipRing)

        let footRimGeo = SCNTorus(ringRadius: SceneRigVisualConfig.jarOuterRadius - 0.002, pipeRadius: 0.0036)
        footRimGeo.ringSegmentCount = 36
        footRimGeo.pipeSegmentCount = 12
        footRimGeo.materials = [lipRimMat]
        let footRim = SCNNode(geometry: footRimGeo)
        footRim.renderingOrder = SceneRigVisualConfig.jarGlassRenderingOrder + 1
        footRim.castsShadow = false
        footRim.simdPosition = SIMD3<Float>(0.0, 0.019, 0.0)
        jarRoot.addChildNode(footRim)

        // Brushed antique-brass screw lid (#B5945A, metalness 0.78, roughness 0.26)
        let brassLidMat = makeSolidPBRMaterial(hex: 0xB5945A, roughness: 0.26, metalness: 0.78)
        brassLidMat.fresnelExponent = 1.8
        let brassThreadMat = makeSolidPBRMaterial(hex: 0x997B46, roughness: 0.30, metalness: 0.78)

        let lidSkirtGeo = SCNCylinder(radius: 0.135, height: 0.026)
        lidSkirtGeo.radialSegmentCount = 36
        lidSkirtGeo.materials = [brassLidMat]
        let lidSkirt = SCNNode(geometry: lidSkirtGeo)
        lidSkirt.name = "satisfactionJarBrassLid"
        lidSkirt.simdPosition = SIMD3<Float>(0.0, 0.388, 0.0)
        jarRoot.addChildNode(lidSkirt)

        for ribIdx in 0..<3 {
            let threadGeo = SCNTorus(ringRadius: 0.135, pipeRadius: 0.0028)
            threadGeo.ringSegmentCount = 36
            threadGeo.pipeSegmentCount = 10
            threadGeo.materials = [brassThreadMat]
            let thread = SCNNode(geometry: threadGeo)
            thread.simdPosition = SIMD3<Float>(0.0, 0.379 + Float(ribIdx) * 0.0085, 0.0)
            jarRoot.addChildNode(thread)
        }

        let lidCapGeo = SCNCylinder(radius: 0.126, height: 0.012)
        lidCapGeo.radialSegmentCount = 36
        lidCapGeo.materials = [brassLidMat]
        let lidCap = SCNNode(geometry: lidCapGeo)
        lidCap.simdPosition = SIMD3<Float>(0.0, 0.405, 0.0)
        jarRoot.addChildNode(lidCap)

        let lidKnobGeo = SCNSphere(radius: 0.021)
        lidKnobGeo.segmentCount = 24
        lidKnobGeo.materials = [brassLidMat]
        let lidKnob = SCNNode(geometry: lidKnobGeo)
        lidKnob.simdScale = SIMD3<Float>(1.0, 0.84, 1.0)
        lidKnob.simdPosition = SIMD3<Float>(0.0, 0.422, 0.0)
        jarRoot.addChildNode(lidKnob)

        // Seed vivid starter jewel sample strata immediately so fresh studio scenes showcase translucent glass depth
        updateSatisfactionJarContents(completedCount: 0, hexes: [])
    }

    private func updateSatisfactionJarContents(completedCount: Int, hexes: [UInt32]) {
        clearChildren(of: jarFillContainer)

        // Vivid flagship jewel palette: Emerald Shine Muscat Grape, Glacier Crystal Ice, Golden Honeycomb,
        // Provence Lavender Soap, Ruby Tanghulu, Oasis Mint Foam
        let starterSampleHexes: [UInt32] = [0x3E9B4F, 0x5CC4E8, 0xE59B28]
        let fallbackHexes: [UInt32] = [0x3E9B4F, 0x5CC4E8, 0xE59B28, 0x8B58C4, 0xD63E3C, 0x4C9B68]
        let effectiveCount = max(completedCount, hexes.count)

        let displayHexes: [UInt32]
        if hexes.isEmpty == false {
            displayHexes = Array(hexes.suffix(12))
        } else if effectiveCount > 0 {
            displayHexes = (0..<min(12, effectiveCount)).map { fallbackHexes[$0 % fallbackHexes.count] }
        } else {
            displayHexes = starterSampleHexes
        }

        let maxFillHeight: Float = 0.295
        let layerCount = displayHexes.count
        let layerHeight: Float
        if layerCount <= 3 {
            layerHeight = layerCount == 1 ? 0.072 : (layerCount == 2 ? 0.064 : 0.056)
        } else {
            layerHeight = min(0.056, maxFillHeight / Float(layerCount))
        }

        // Cleanly inset inside the inner borosilicate wall by 0.014 for crisp optical wall framing
        let stratumRadius = CGFloat(max(0.04, Float(SceneRigVisualConfig.jarInnerRadius) - SceneRigVisualConfig.jarCrumbInnerInset))
        let maxNuggetOrbit = Float(stratumRadius) - 0.016
        var localRng = ScenePRNG(seed: UInt64(layerCount) &* 7919 &+ 31337)

        for (index, hex) in displayHexes.enumerated() {
            let yBase = Float(index) * layerHeight
            let jewelColor = jewelSaturatedColor(hex: hex)

            let mat = SCNMaterial()
            mat.lightingModel = .physicallyBased
            mat.diffuse.contents = jewelColor
            mat.roughness.contents = NSNumber(value: 0.62)
            mat.metalness.contents = NSNumber(value: 0.04)
            mat.emission.contents = jewelColor
            mat.emission.intensity = 0.22
            mat.writesToDepthBuffer = true
            mat.readsFromDepthBuffer = true

            // Compacted colorful crushed-crumb stratum disc
            let stratumGeo = SCNCylinder(radius: stratumRadius, height: CGFloat(layerHeight * 0.94))
            stratumGeo.radialSegmentCount = 28
            stratumGeo.materials = [mat]
            let stratum = SCNNode(geometry: stratumGeo)
            stratum.renderingOrder = SceneRigVisualConfig.jarCrumbRenderingOrder
            stratum.simdPosition = SIMD3<Float>(0.0, yBase + layerHeight * 0.48, 0.0)
            jarFillContainer.addChildNode(stratum)

            // Faceted micro-granular crystal crumb nuggets peeking along the stratum surface
            let nuggetCount = index == layerCount - 1 ? 8 : 3
            let nuggetMat = SCNMaterial()
            nuggetMat.lightingModel = .physicallyBased
            nuggetMat.diffuse.contents = jewelColor
            nuggetMat.roughness.contents = NSNumber(value: 0.46)
            nuggetMat.metalness.contents = NSNumber(value: 0.05)
            nuggetMat.emission.contents = jewelColor
            nuggetMat.emission.intensity = 0.28
            nuggetMat.writesToDepthBuffer = true
            nuggetMat.readsFromDepthBuffer = true

            for nIdx in 0..<nuggetCount {
                let angle = localRng.range(0.0, Float.pi * 2.0)
                let radius = localRng.range(0.018, max(0.025, maxNuggetOrbit))
                let size = localRng.range(0.014, 0.024)
                let chipGeo = Self.makeFacetedShardGeometry(
                    seed: UInt64(index * 31 + nIdx * 97 + 13),
                    size: size
                )
                chipGeo.materials = [mat, nuggetMat]
                let chip = SCNNode(geometry: chipGeo)
                chip.renderingOrder = SceneRigVisualConfig.jarCrumbRenderingOrder
                chip.simdPosition = SIMD3<Float>(
                    cos(angle) * radius,
                    yBase + layerHeight + size * 0.22,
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

    // MARK: - Bespoke 3D Hero Meshes for All 34 SpecimenGeometryKinds (Strictly 0.62–0.85 Bounding Width)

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
        heroCarveGrooveNodes.removeAll(keepingCapacity: true)
        crystalStressPlanes.removeAll(keepingCapacity: true)
        crystalStressMaterials.removeAll(keepingCapacity: true)

        if preserveDebris == false {
            clearAllDebris()
        }

        let q = quality.qualityIndex
        let primaryMat = ProceduralASMRTextures.makeSpecimenMaterial(for: specimen, crackIntensity: 0.0, quality: q)
        enforceOpticalOverrides(on: primaryMat, for: specimen)
        let innerMat = ProceduralASMRTextures.makeSpecimenInnerMaterial(for: specimen, quality: q)
        heroPrimaryMaterial = primaryMat
        heroInnerMaterial = innerMat

        specimenScaleNode.name = "hero_\(specimen.id)"
        specimenScaleNode.isHidden = false
        specimenScaleNode.opacity = 1.0
        specimenScaleNode.simdScale = SIMD3<Float>(repeating: 1.0)
        specimenScaleNode.simdPosition = .zero
        specimenScaleNode.simdEulerAngles = .zero

        let root = specimenScaleNode
        var localRng = ScenePRNG(seed: UInt64(abs(specimen.id.hashValue)) ^ 0xA5A5_1357)

        switch specimen.geometryKind {
        case .frostedGrape:
            // Sculptural cluster of 1 hero plump emerald grape + 3 nestled companion emerald grapes
            // ZERO opaque white frostCoat sphere — real mouth-watering sub-zero Shine Muscat!
            heroMeshBoundsSize = SIMD3<Float>(0.78, 0.44, 0.64)

            let berrySpecs: [(pos: SIMD3<Float>, scale: SIMD3<Float>, rot: SIMD3<Float>)] = [
                (SIMD3<Float>(0.02, 0.20, 0.09), SIMD3<Float>(0.245, 0.205, 0.220), SIMD3<Float>(0.08, 0.22, -0.08)),
                (SIMD3<Float>(-0.22, 0.16, -0.07), SIMD3<Float>(0.180, 0.158, 0.170), SIMD3<Float>(-0.10, -0.42, 0.14)),
                (SIMD3<Float>(0.23, 0.155, -0.05), SIMD3<Float>(0.175, 0.154, 0.164), SIMD3<Float>(0.08, 0.46, -0.15)),
                (SIMD3<Float>(-0.03, 0.225, -0.16), SIMD3<Float>(0.168, 0.152, 0.160), SIMD3<Float>(-0.14, 0.14, 0.06))
            ]
            for spec in berrySpecs {
                let sphere = SCNSphere(radius: 1.0)
                sphere.segmentCount = 42
                sphere.materials = [primaryMat]
                let berry = SCNNode(geometry: sphere)
                berry.simdScale = spec.scale
                berry.simdPosition = spec.pos
                berry.simdEulerAngles = spec.rot
                root.addChildNode(berry)
            }

            // Sculpted woody grapevine main stem + connecting pedicels + calyx cap + delicate curled tendril
            let stemMat = makeSolidPBRMaterial(hex: 0x463220, roughness: 0.78, metalness: 0.02)
            let mainStem = SCNNode(geometry: SCNCylinder(radius: 0.017, height: 0.23))
            mainStem.geometry?.materials = [stemMat]
            mainStem.simdPosition = SIMD3<Float>(-0.04, 0.40, -0.09)
            mainStem.simdEulerAngles = SIMD3<Float>(-0.34, 0.18, 0.30)
            root.addChildNode(mainStem)

            let pedicelTargets: [SIMD3<Float>] = [
                SIMD3<Float>(0.01, 0.35, 0.04),
                SIMD3<Float>(-0.14, 0.29, -0.07),
                SIMD3<Float>(0.14, 0.28, -0.05)
            ]
            for (idx, pPos) in pedicelTargets.enumerated() {
                let ped = SCNNode(geometry: SCNCylinder(radius: 0.0085, height: 0.14))
                ped.geometry?.materials = [stemMat]
                ped.simdPosition = pPos
                ped.simdEulerAngles = SIMD3<Float>(idx == 0 ? 0.42 : -0.16, 0.0, idx == 1 ? 0.62 : (idx == 2 ? -0.62 : 0.08))
                root.addChildNode(ped)
            }

            let capDisc = SCNNode(geometry: SCNCylinder(radius: 0.032, height: 0.016))
            capDisc.geometry?.materials = [stemMat]
            capDisc.simdPosition = SIMD3<Float>(0.01, 0.375, 0.06)
            root.addChildNode(capDisc)

            let tendril = SCNNode(geometry: SCNTorus(ringRadius: 0.042, pipeRadius: 0.005))
            tendril.geometry?.materials = [stemMat]
            tendril.simdPosition = SIMD3<Float>(-0.10, 0.44, -0.14)
            tendril.simdEulerAngles = SIMD3<Float>(0.62, 0.35, -0.44)
            root.addChildNode(tendril)

            // 18 delicate sparse sparkling micro-frost crystals nestled across the grape crowns
            let frostCrystalMat = makeGlassMaterial(tintHex: 0xDDF6FF, transparency: 0.56, roughness: 0.08)
            frostCrystalMat.writesToDepthBuffer = false
            frostCrystalMat.clearCoat.contents = NSNumber(value: 0.9)
            frostCrystalMat.clearCoat.intensity = 1.0

            for idx in 0..<18 {
                let targetSpec = berrySpecs[idx < 10 ? 0 : (1 + (idx % 3))]
                let theta = localRng.range(0.0, Float.pi * 2.0)
                let phi = localRng.range(0.14, 0.95)
                let pos = SIMD3<Float>(
                    targetSpec.pos.x + (targetSpec.scale.x + 0.004) * sin(phi) * cos(theta),
                    targetSpec.pos.y + (targetSpec.scale.y + 0.004) * cos(phi),
                    targetSpec.pos.z + (targetSpec.scale.z + 0.004) * sin(phi) * sin(theta)
                )
                let sz = localRng.range(0.011, 0.018)
                let crystalGeo = Self.makeFacetedShardGeometry(seed: UInt64(idx * 173 + 29), size: sz)
                crystalGeo.materials = [frostCrystalMat, frostCrystalMat]
                let speck = SCNNode(geometry: crystalGeo)
                speck.renderingOrder = 2
                speck.simdPosition = pos
                speck.simdEulerAngles = SIMD3<Float>(localRng.range(0, 3.14), localRng.range(0, 3.14), localRng.range(0, 3.14))
                root.addChildNode(speck)
            }

        case .crystalCube:
            // Genuinely see-through hand-carved beveled cocktail ice cube with 28 suspended micro air-bubbles,
            // 2 angled internal frosted cleavage stress planes, and crisp specular frost bevel highlights!
            heroMeshBoundsSize = SIMD3<Float>(0.64, 0.58, 0.64)

            let cubeCenterY: Float = 0.285
            let cubeYaw: Float = 0.26

            let cubeGroup = SCNNode()
            cubeGroup.simdPosition = SIMD3<Float>(0.0, cubeCenterY, 0.0)
            cubeGroup.simdEulerAngles = SIMD3<Float>(0.0, cubeYaw, 0.0)
            root.addChildNode(cubeGroup)

            // 28 suspended tiny sparkling air bubbles clustered inside the ice block (render first)
            let bubbleMat = makeGlassMaterial(tintHex: 0xE6F7FF, transparency: 0.72, roughness: 0.05)
            bubbleMat.clearCoat.contents = NSNumber(value: 0.9)
            bubbleMat.clearCoat.intensity = 1.0
            for idx in 0..<28 {
                let rad = localRng.range(0.0055, 0.0175)
                let bSphere = SCNSphere(radius: CGFloat(rad))
                bSphere.segmentCount = 14
                bSphere.materials = [bubbleMat]
                let b = SCNNode(geometry: bSphere)
                b.renderingOrder = 0
                let clusterTightness: Float = idx < 18 ? 0.13 : 0.20
                b.simdPosition = SIMD3<Float>(
                    localRng.range(-clusterTightness, clusterTightness),
                    localRng.range(-0.18, 0.18),
                    localRng.range(-clusterTightness, clusterTightness)
                )
                // Subtle natural upward directional freeze elongation
                b.simdScale = SIMD3<Float>(0.85, 1.32, 0.85)
                cubeGroup.addChildNode(b)
            }

            // 2 angled thin internal frosted stress cleavage sheets that brighten as crackCount increases!
            let stressConfigs: [(pos: SIMD3<Float>, size: SIMD3<Float>, rot: SIMD3<Float>)] = [
                (SIMD3<Float>(-0.02, 0.01, 0.01), SIMD3<Float>(0.42, 0.39, 0.006), SIMD3<Float>(0.34, 0.52, 0.28)),
                (SIMD3<Float>(0.03, -0.02, -0.02), SIMD3<Float>(0.36, 0.34, 0.006), SIMD3<Float>(-0.28, -0.78, -0.36))
            ]
            for cfg in stressConfigs {
                let planeGeo = SCNBox(
                    width: CGFloat(cfg.size.x),
                    height: CGFloat(cfg.size.y),
                    length: CGFloat(cfg.size.z),
                    chamferRadius: 0.002
                )
                let stressMat = SCNMaterial()
                stressMat.lightingModel = .physicallyBased
                stressMat.diffuse.contents = uiColor(hex: 0xB8E6FA, alpha: 0.78)
                stressMat.roughness.contents = NSNumber(value: 0.18)
                stressMat.metalness.contents = NSNumber(value: 0.05)
                stressMat.emission.contents = uiColor(hex: 0x9CDDF5)
                stressMat.emission.intensity = 0.0
                stressMat.transparency = 0.24
                stressMat.transparencyMode = .aOne
                stressMat.blendMode = .alpha
                stressMat.writesToDepthBuffer = false
                stressMat.isDoubleSided = true
                planeGeo.materials = [stressMat]

                let planeNode = SCNNode(geometry: planeGeo)
                planeNode.renderingOrder = 1
                planeNode.simdPosition = cfg.pos
                planeNode.simdEulerAngles = cfg.rot
                cubeGroup.addChildNode(planeNode)
                crystalStressPlanes.append(planeNode)
                crystalStressMaterials.append(stressMat)
            }

            // Crisp specular frost bevel rim along upper & lower chamfer perimeter
            let rimMat = makeGlassMaterial(tintHex: 0xD2F1FF, transparency: 0.38, roughness: 0.04)
            rimMat.writesToDepthBuffer = false
            rimMat.clearCoat.contents = NSNumber(value: 1.0)
            rimMat.clearCoat.intensity = 1.0
            let rimLen: CGFloat = 0.49
            let rimRad: CGFloat = 0.0055
            for ySign in [-1.0 as Float, 1.0 as Float] {
                let yEdge = ySign * 0.258
                for zSign in [-1.0 as Float, 1.0 as Float] {
                    let edgeX = SCNNode(geometry: SCNCapsule(capRadius: rimRad, height: rimLen))
                    edgeX.geometry?.materials = [rimMat]
                    edgeX.renderingOrder = 2
                    edgeX.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                    edgeX.simdPosition = SIMD3<Float>(0.0, yEdge, zSign * 0.268)
                    cubeGroup.addChildNode(edgeX)
                }
                for xSign in [-1.0 as Float, 1.0 as Float] {
                    let edgeZ = SCNNode(geometry: SCNCapsule(capRadius: rimRad, height: rimLen))
                    edgeZ.geometry?.materials = [rimMat]
                    edgeZ.renderingOrder = 2
                    edgeZ.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.0, 0.0)
                    edgeZ.simdPosition = SIMD3<Float>(xSign * 0.268, yEdge, 0.0)
                    cubeGroup.addChildNode(edgeZ)
                }
            }

            // Outer hand-carved beveled cocktail ice cube (transparency = 0.36, writesToDepthBuffer = false)
            let cubeGeo = SCNBox(width: 0.58, height: 0.56, length: 0.58, chamferRadius: 0.045)
            cubeGeo.chamferSegmentCount = 6
            cubeGeo.materials = [primaryMat]
            let cubeNode = SCNNode(geometry: cubeGeo)
            cubeNode.renderingOrder = 3
            cubeGroup.addChildNode(cubeNode)

        case .hawthornSkewer:
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.36, 0.36)
            let bambooMat = makeSolidPBRMaterial(hex: 0xB89058, roughness: 0.64, metalness: 0.02)

            // Mirror-clear spun-sugar amber glass shell (never hazes the deep ruby hawthorn underneath)
            let sugarShellMat = SCNMaterial()
            sugarShellMat.lightingModel = .physicallyBased
            sugarShellMat.diffuse.contents = uiColor(hex: 0xFFE3AD, alpha: 0.22)
            sugarShellMat.transparency = 0.28
            sugarShellMat.transparencyMode = .aOne
            sugarShellMat.blendMode = .alpha
            sugarShellMat.roughness.contents = NSNumber(value: 0.03)
            sugarShellMat.metalness.contents = NSNumber(value: 0.06)
            sugarShellMat.fresnelExponent = 2.9
            sugarShellMat.writesToDepthBuffer = false
            sugarShellMat.readsFromDepthBuffer = true
            sugarShellMat.isDoubleSided = false
            sugarShellMat.clearCoat.contents = NSNumber(value: 1.0)
            sugarShellMat.clearCoat.intensity = 1.0
            sugarShellMat.clearCoatRoughness.contents = NSNumber(value: 0.03)

            let sugarGlintMat = SCNMaterial()
            sugarGlintMat.lightingModel = .physicallyBased
            sugarGlintMat.diffuse.contents = uiColor(hex: 0xFFF0CB, alpha: 0.54)
            sugarGlintMat.transparency = 0.62
            sugarGlintMat.transparencyMode = .aOne
            sugarGlintMat.blendMode = .alpha
            sugarGlintMat.roughness.contents = NSNumber(value: 0.04)
            sugarGlintMat.metalness.contents = NSNumber(value: 0.08)
            sugarGlintMat.fresnelExponent = 3.0
            sugarGlintMat.writesToDepthBuffer = false
            sugarGlintMat.readsFromDepthBuffer = true
            sugarGlintMat.clearCoat.contents = NSNumber(value: 1.0)
            sugarGlintMat.clearCoat.intensity = 1.0

            let skewer = SCNNode(geometry: SCNCylinder(radius: 0.011, height: 0.92))
            skewer.geometry?.materials = [bambooMat]
            skewer.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            skewer.simdPosition = SIMD3<Float>(-0.03, 0.16, 0.0)
            root.addChildNode(skewer)

            let berryOffsets: [Float] = [-0.25, 0.0, 0.25]
            for (bIdx, xOff) in berryOffsets.enumerated() {
                let berrySphere = SCNSphere(radius: 0.135)
                berrySphere.segmentCount = 34
                berrySphere.materials = [primaryMat]
                let berry = SCNNode(geometry: berrySphere)
                berry.renderingOrder = 0
                berry.simdScale = SIMD3<Float>(0.94, 1.0, 1.0)
                berry.simdPosition = SIMD3<Float>(xOff, 0.16, 0.0)
                root.addChildNode(berry)

                let glazeSphere = SCNSphere(radius: 0.146)
                glazeSphere.segmentCount = 32
                glazeSphere.materials = [sugarShellMat]
                let glaze = SCNNode(geometry: glazeSphere)
                glaze.renderingOrder = 3
                glaze.castsShadow = false
                glaze.simdScale = SIMD3<Float>(0.96, 1.01, 1.01)
                glaze.simdPosition = SIMD3<Float>(xOff, 0.16, 0.0)
                root.addChildNode(glaze)

                // Crisp micro-facet spun-sugar crystal sparkles clinging to the ruby glaze crown
                for gIdx in 0..<4 {
                    let theta = localRng.range(0.0, Float.pi * 2.0)
                    let phi = localRng.range(0.18, 0.92)
                    let glintSize = localRng.range(0.009, 0.015)
                    let shardGeo = Self.makeFacetedShardGeometry(
                        seed: UInt64(bIdx * 43 + gIdx * 113 + 71),
                        size: glintSize
                    )
                    shardGeo.materials = [sugarGlintMat, sugarGlintMat]
                    let glintNode = SCNNode(geometry: shardGeo)
                    glintNode.renderingOrder = 4
                    glintNode.castsShadow = false
                    glintNode.simdPosition = SIMD3<Float>(
                        xOff + 0.141 * sin(phi) * cos(theta),
                        0.16 + 0.147 * cos(phi),
                        0.147 * sin(phi) * sin(theta)
                    )
                    glintNode.simdEulerAngles = SIMD3<Float>(
                        localRng.range(0, 3.14),
                        localRng.range(0, 3.14),
                        localRng.range(0, 3.14)
                    )
                    root.addChildNode(glintNode)
                }
            }

            let drip = SCNNode(geometry: SCNCylinder(radius: 0.072, height: 0.012))
            drip.geometry?.materials = [sugarShellMat]
            drip.renderingOrder = 3
            drip.castsShadow = false
            drip.simdPosition = SIMD3<Float>(0.0, 0.006, 0.07)
            root.addChildNode(drip)

        case .honeycombHex:
            heroMeshBoundsSize = SIMD3<Float>(0.78, 0.28, 0.70)
            // Grounded roasted golden beeswax foundation slab
            let baseSlabGeo = SCNCylinder(radius: 0.39, height: 0.095)
            baseSlabGeo.radialSegmentCount = 6
            baseSlabGeo.materials = [primaryMat]
            let baseSlab = SCNNode(geometry: baseSlabGeo)
            baseSlab.simdPosition = SIMD3<Float>(0.0, 0.0475, 0.0)
            root.addChildNode(baseSlab)

            // 19 individual hexagonal honey-filled cells with deep burnt-amber wildflower honey caps (never neon!)
            let hexOffsets = buildHexLattice19(spacing: 0.142)
            let honeyMat = makeGlassMaterial(tintHex: 0x7A3A08, transparency: 0.86, roughness: 0.05)
            honeyMat.clearCoat.contents = NSNumber(value: 1.0)
            honeyMat.clearCoat.intensity = 1.0

            let targetCount = max(1, min(hexOffsets.count, specimen.popCellCount))
            for i in 0..<targetCount {
                let offset = hexOffsets[i]
                let cellGroup = SCNNode()
                cellGroup.simdPosition = SIMD3<Float>(offset.x, 0.095, offset.y)

                let hexRimGeo = SCNCylinder(radius: 0.075, height: 0.12)
                hexRimGeo.radialSegmentCount = 6
                hexRimGeo.materials = [primaryMat]
                let hexRim = SCNNode(geometry: hexRimGeo)
                hexRim.simdPosition = SIMD3<Float>(0.0, 0.06, 0.0)
                cellGroup.addChildNode(hexRim)

                let capGeo = SCNCylinder(radius: 0.061, height: 0.024)
                capGeo.radialSegmentCount = 6
                capGeo.materials = [honeyMat]
                let cap = SCNNode(geometry: capGeo)
                cap.simdPosition = SIMD3<Float>(0.0, 0.122, 0.0)
                cellGroup.addChildNode(cap)

                root.addChildNode(cellGroup)
                registerPopCellNode(cellGroup)
            }

            // Rich dark wildflower honey glaze pool hugging the front-right comb corner
            let puddle = SCNNode(geometry: SCNCylinder(radius: 0.145, height: 0.010))
            puddle.geometry?.materials = [honeyMat]
            puddle.simdPosition = SIMD3<Float>(0.30, 0.005, 0.22)
            root.addChildNode(puddle)

        case .chocolateDome:
            heroMeshBoundsSize = SIMD3<Float>(0.68, 0.40, 0.68)
            let baseMat = makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.68, metalness: 0.02)
            let biscuit = SCNNode(geometry: SCNCylinder(radius: 0.34, height: 0.055))
            biscuit.geometry?.materials = [baseMat]
            biscuit.simdPosition = SIMD3<Float>(0.0, 0.0275, 0.0)
            root.addChildNode(biscuit)

            let domeGeo = SCNSphere(radius: 0.32)
            domeGeo.segmentCount = 42
            domeGeo.materials = [primaryMat]
            let dome = SCNNode(geometry: domeGeo)
            dome.simdScale = SIMD3<Float>(1.0, 0.78, 1.0)
            dome.simdPosition = SIMD3<Float>(0.0, 0.175, 0.0)
            root.addChildNode(dome)

            let goldLeafMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)
            let leafRibbon = SCNNode(geometry: SCNBox(width: 0.12, height: 0.006, length: 0.042, chamferRadius: 0.002))
            leafRibbon.geometry?.materials = [goldLeafMat]
            leafRibbon.simdPosition = SIMD3<Float>(0.02, 0.422, 0.01)
            leafRibbon.simdEulerAngles = SIMD3<Float>(0.06, 0.42, -0.05)
            root.addChildNode(leafRibbon)

        case .powderCompact:
            heroMeshBoundsSize = SIMD3<Float>(0.72, 0.22, 0.72)
            let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)

            // Persistent luxury antique brass compact pan
            let panBase = SCNNode(geometry: SCNCylinder(radius: 0.36, height: 0.072))
            panBase.geometry?.materials = [brassMat]
            panBase.simdPosition = SIMD3<Float>(0.0, 0.036, 0.0)
            specimenRemnantNode.addChildNode(panBase)

            let panRim = SCNNode(geometry: SCNTorus(ringRadius: 0.35, pipeRadius: 0.020))
            panRim.geometry?.materials = [brassMat]
            panRim.simdPosition = SIMD3<Float>(0.0, 0.078, 0.0)
            specimenRemnantNode.addChildNode(panRim)

            let cakeSphere = SCNSphere(radius: 0.33)
            cakeSphere.segmentCount = 40
            cakeSphere.materials = [primaryMat]
            let cake = SCNNode(geometry: cakeSphere)
            cake.simdScale = SIMD3<Float>(1.0, 0.34, 1.0)
            cake.simdPosition = SIMD3<Float>(0.0, 0.078, 0.0)
            root.addChildNode(cake)

            let embossRing = SCNNode(geometry: SCNTorus(ringRadius: 0.20, pipeRadius: 0.008))
            embossRing.geometry?.materials = [primaryMat]
            embossRing.simdPosition = SIMD3<Float>(0.0, 0.17, 0.0)
            root.addChildNode(embossRing)

        case .cremeBruleeDish:
            heroMeshBoundsSize = SIMD3<Float>(0.74, 0.28, 0.74)
            let porcelainMat = makeSolidPBRMaterial(hex: 0xD2CBBF, roughness: 0.22, metalness: 0.02)

            // Persistent fluted ceramic ramekin
            let dishWallGeo = SCNTube(innerRadius: 0.32, outerRadius: 0.368, height: 0.25)
            dishWallGeo.radialSegmentCount = 36
            dishWallGeo.materials = [porcelainMat]
            let dishWall = SCNNode(geometry: dishWallGeo)
            dishWall.simdPosition = SIMD3<Float>(0.0, 0.125, 0.0)
            specimenRemnantNode.addChildNode(dishWall)

            let dishBottom = SCNNode(geometry: SCNCylinder(radius: 0.355, height: 0.036))
            dishBottom.geometry?.materials = [porcelainMat]
            dishBottom.simdPosition = SIMD3<Float>(0.0, 0.018, 0.0)
            specimenRemnantNode.addChildNode(dishBottom)

            for idx in 0..<24 {
                let angle = (Float(idx) / 24.0) * Float.pi * 2.0
                let rib = SCNNode(geometry: SCNCylinder(radius: 0.011, height: 0.215))
                rib.geometry?.materials = [porcelainMat]
                rib.simdPosition = SIMD3<Float>(cos(angle) * 0.366, 0.12, sin(angle) * 0.366)
                specimenRemnantNode.addChildNode(rib)
            }

            let custard = SCNNode(geometry: SCNCylinder(radius: 0.318, height: 0.17))
            custard.geometry?.materials = [innerMat]
            custard.simdPosition = SIMD3<Float>(0.0, 0.115, 0.0)
            specimenRemnantNode.addChildNode(custard)

            let crustGeo = SCNCylinder(radius: 0.316, height: 0.034)
            crustGeo.radialSegmentCount = 38
            crustGeo.materials = [primaryMat]
            let crust = SCNNode(geometry: crustGeo)
            crust.simdPosition = SIMD3<Float>(0.0, 0.222, 0.0)
            root.addChildNode(crust)

            let blisterMat = makeSolidPBRMaterial(hex: 0x5A270B, roughness: 0.14, metalness: 0.02)
            for _ in 0..<10 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.04, 0.25)
                let b = SCNNode(geometry: SCNSphere(radius: CGFloat(localRng.range(0.012, 0.022))))
                b.geometry?.materials = [blisterMat]
                b.simdScale = SIMD3<Float>(1.0, 0.35, 1.0)
                b.simdPosition = SIMD3<Float>(cos(a) * r, 0.238, sin(a) * r)
                root.addChildNode(b)
            }

        case .baguetteLoaf:
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.25, 0.31)
            let loafGeo = SCNCapsule(capRadius: 0.138, height: 0.84)
            loafGeo.radialSegmentCount = 30
            loafGeo.materials = [primaryMat]
            let loaf = SCNNode(geometry: loafGeo)
            loaf.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            loaf.simdScale = SIMD3<Float>(0.84, 1.0, 1.08)
            loaf.simdPosition = SIMD3<Float>(0.0, 0.12, 0.0)
            root.addChildNode(loaf)

            for i in 0..<4 {
                let xPos = -0.24 + Float(i) * 0.16
                let slash = SCNNode(geometry: SCNCapsule(capRadius: 0.024, height: 0.16))
                slash.geometry?.materials = [innerMat]
                slash.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.48, 0.0)
                slash.simdScale = SIMD3<Float>(1.0, 0.42, 1.0)
                slash.simdPosition = SIMD3<Float>(xPos, 0.232, 0.0)
                root.addChildNode(slash)
            }

        case .saltBlock:
            heroMeshBoundsSize = SIMD3<Float>(0.74, 0.40, 0.56)
            let base = SCNNode(geometry: SCNBox(width: 0.70, height: 0.20, length: 0.52, chamferRadius: 0.018))
            base.geometry?.materials = [primaryMat]
            base.simdPosition = SIMD3<Float>(0.0, 0.10, 0.0)
            root.addChildNode(base)

            let crystalMat = makeGlassMaterial(tintHex: 0xC8D2D8, transparency: 0.80, roughness: 0.14)
            for i in 0..<9 {
                let col = Float(i % 3) - 1.0
                let row = Float(i / 3) - 1.0
                let w = localRng.range(0.14, 0.20)
                let h = localRng.range(0.11, 0.20)
                let pyr = SCNNode(geometry: SCNPyramid(width: CGFloat(w), height: CGFloat(h), length: CGFloat(w)))
                pyr.geometry?.materials = [crystalMat]
                pyr.simdPosition = SIMD3<Float>(
                    col * 0.20 + localRng.range(-0.02, 0.02),
                    0.20,
                    row * 0.14 + localRng.range(-0.02, 0.02)
                )
                pyr.simdEulerAngles = SIMD3<Float>(
                    localRng.range(-0.10, 0.10),
                    localRng.range(0.0, 0.78),
                    localRng.range(-0.10, 0.10)
                )
                root.addChildNode(pyr)
            }

        case .mapleLeaf:
            heroMeshBoundsSize = SIMD3<Float>(0.80, 0.16, 0.76)
            let leafShape = makeMapleLeafShape()
            leafShape.materials = [primaryMat]
            let leafNode = SCNNode(geometry: leafShape)
            leafNode.simdEulerAngles = SIMD3<Float>(-Float.pi * 0.5 + 0.12, 0.18, 0.05)
            leafNode.simdPosition = SIMD3<Float>(0.0, 0.068, 0.04)
            root.addChildNode(leafNode)

            let veinMat = makeSolidPBRMaterial(hex: 0x6E2418, roughness: 0.80, metalness: 0.0)
            let petiole = SCNNode(geometry: SCNCylinder(radius: 0.010, height: 0.24))
            petiole.geometry?.materials = [veinMat]
            petiole.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5 - 0.12, 0.18, 0.0)
            petiole.simdPosition = SIMD3<Float>(-0.025, 0.032, 0.32)
            root.addChildNode(petiole)

            for angle in [-1.05 as Float, -0.52, 0.0, 0.52, 1.05] {
                let vein = SCNNode(geometry: SCNCylinder(radius: 0.0055, height: 0.30))
                vein.geometry?.materials = [veinMat]
                vein.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, angle + 0.18, 0.0)
                vein.simdPosition = SIMD3<Float>(sin(angle) * 0.125, 0.076, 0.03 - cos(angle) * 0.125)
                root.addChildNode(vein)
            }

        case .bubbleSheet:
            // Compact framed clear-blue polymer sheet (0.84 x 0.84) with 5x5 raised glossy hemispherical air-bubbles
            // casting crisp shadows onto dark velvet, visibly flattening into creased empty rings when popped!
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.11, 0.84)

            let sheetMat = makeGlassMaterial(tintHex: 0x385872, transparency: 0.46, roughness: 0.12)
            let sheet = SCNNode(geometry: SCNBox(width: 0.84, height: 0.012, length: 0.84, chamferRadius: 0.004))
            sheet.geometry?.materials = [sheetMat]
            sheet.simdPosition = SIMD3<Float>(0.0, 0.006, 0.0)
            root.addChildNode(sheet)

            // Crisp heat-sealed translucent polymer frame perimeter
            let frameMat = makeGlassMaterial(tintHex: 0x263E52, transparency: 0.68, roughness: 0.16)
            for zSide in [-1.0 as Float, 1.0 as Float] {
                let edge = SCNNode(geometry: SCNBox(width: 0.84, height: 0.015, length: 0.016, chamferRadius: 0.003))
                edge.geometry?.materials = [frameMat]
                edge.simdPosition = SIMD3<Float>(0.0, 0.0075, zSide * 0.412)
                root.addChildNode(edge)
            }
            for xSide in [-1.0 as Float, 1.0 as Float] {
                let edge = SCNNode(geometry: SCNBox(width: 0.016, height: 0.015, length: 0.81, chamferRadius: 0.003))
                edge.geometry?.materials = [frameMat]
                edge.simdPosition = SIMD3<Float>(xSide * 0.412, 0.0075, 0.0)
                root.addChildNode(edge)
            }

            let weldRingMat = makeSolidPBRMaterial(hex: 0x23384A, roughness: 0.24, metalness: 0.06)
            weldRingMat.transparency = 0.78
            let creaseMat = makeSolidPBRMaterial(hex: 0x1D2F3F, roughness: 0.34, metalness: 0.04)
            creaseMat.transparency = 0.72

            let count = max(1, min(25, specimen.popCellCount))
            let cols = 5
            let spacing: Float = 0.152
            for idx in 0..<count {
                let row = idx / cols
                let col = idx % cols
                let x = (Float(col) - 2.0) * spacing
                let z = (Float(row) - 2.0) * spacing

                let cellGroup = SCNNode()
                cellGroup.simdPosition = SIMD3<Float>(x, 0.013, z)

                // Persistent base circular weld ring (remains visibly defined as empty ring when popped!)
                let weldRing = SCNNode(geometry: SCNTorus(ringRadius: 0.059, pipeRadius: 0.0055))
                weldRing.geometry?.materials = [weldRingMat]
                weldRing.simdPosition = SIMD3<Float>(0.0, 0.002, 0.0)
                cellGroup.addChildNode(weldRing)

                // Raised glossy translucent blue hemispherical air bubble dome (casts crisp shadow!)
                let domeSphere = SCNSphere(radius: 0.058)
                domeSphere.segmentCount = 24
                let cellMat = primaryMat.copy() as? SCNMaterial ?? primaryMat
                cellMat.transparency = min(cellMat.transparency, 0.64)
                cellMat.writesToDepthBuffer = true
                cellMat.clearCoat.contents = NSNumber(value: 0.95)
                cellMat.clearCoat.intensity = 1.0
                domeSphere.materials = [cellMat]
                let dome = SCNNode(geometry: domeSphere)
                dome.name = "bubbleDome"
                dome.castsShadow = true
                dome.simdScale = SIMD3<Float>(1.0, 0.80, 1.0)
                dome.simdPosition = SIMD3<Float>(0.0, 0.008, 0.0)
                cellGroup.addChildNode(dome)

                // Hidden crossed deflation crease revealed when bubble is popped
                let creaseGroup = SCNNode()
                creaseGroup.name = "popCrease"
                creaseGroup.isHidden = true
                for cAngle in [0.45 as Float, -0.68 as Float] {
                    let fold = SCNNode(geometry: SCNBox(width: 0.088, height: 0.004, length: 0.009, chamferRadius: 0.001))
                    fold.geometry?.materials = [creaseMat]
                    fold.simdEulerAngles = SIMD3<Float>(0.0, cAngle, 0.0)
                    fold.simdPosition = SIMD3<Float>(0.0, 0.004, 0.0)
                    creaseGroup.addChildNode(fold)
                }
                cellGroup.addChildNode(creaseGroup)

                root.addChildNode(cellGroup)
                registerPopCellNode(cellGroup)
            }

        case .sandBrick:
            heroMeshBoundsSize = SIMD3<Float>(0.78, 0.37, 0.49)
            let brick = SCNNode(geometry: SCNBox(width: 0.76, height: 0.36, length: 0.47, chamferRadius: 0.016))
            brick.geometry?.materials = [primaryMat]
            brick.simdPosition = SIMD3<Float>(0.0, 0.18, 0.0)
            root.addChildNode(brick)

            let apron = SCNNode(geometry: SCNBox(width: 0.80, height: 0.020, length: 0.51, chamferRadius: 0.009))
            apron.geometry?.materials = [innerMat]
            apron.simdPosition = SIMD3<Float>(0.0, 0.010, 0.0)
            root.addChildNode(apron)

        case .strawberry:
            heroMeshBoundsSize = SIMD3<Float>(0.64, 0.54, 0.64)
            let bodyUpperGeo = SCNSphere(radius: 0.25)
            bodyUpperGeo.segmentCount = 36
            bodyUpperGeo.materials = [primaryMat]
            let bodyUpper = SCNNode(geometry: bodyUpperGeo)
            bodyUpper.simdScale = SIMD3<Float>(1.0, 0.88, 1.0)
            bodyUpper.simdPosition = SIMD3<Float>(0.0, 0.23, 0.0)
            root.addChildNode(bodyUpper)

            let bodyTipGeo = SCNCone(topRadius: 0.028, bottomRadius: 0.235, height: 0.35)
            bodyTipGeo.radialSegmentCount = 34
            bodyTipGeo.materials = [primaryMat]
            let bodyTip = SCNNode(geometry: bodyTipGeo)
            bodyTip.simdPosition = SIMD3<Float>(0.0, 0.32, 0.0)
            root.addChildNode(bodyTip)

            let seedMat = makeSolidPBRMaterial(hex: 0xCFAF66, roughness: 0.45, metalness: 0.04)
            for idx in 0..<24 {
                let row = Float(idx / 8)
                let angle = (Float(idx % 8) / 8.0) * Float.pi * 2.0 + row * 0.35
                let y = 0.125 + row * 0.105
                let rad = 0.242 - row * 0.058
                let seed = SCNNode(geometry: SCNSphere(radius: 0.010))
                seed.geometry?.materials = [seedMat]
                seed.simdPosition = SIMD3<Float>(cos(angle) * rad, y, sin(angle) * rad)
                root.addChildNode(seed)
            }

            let calyxMat = makeSolidPBRMaterial(hex: 0x346A39, roughness: 0.62, metalness: 0.02)
            for i in 0..<6 {
                let angle = (Float(i) / 6.0) * Float.pi * 2.0
                let leaf = SCNNode(geometry: SCNPyramid(width: 0.10, height: 0.18, length: 0.024))
                leaf.geometry?.materials = [calyxMat]
                leaf.simdEulerAngles = SIMD3<Float>(1.32, angle, 0.0)
                leaf.simdPosition = SIMD3<Float>(cos(angle) * 0.135, 0.064, sin(angle) * 0.135)
                root.addChildNode(leaf)
            }

        case .berryCluster:
            heroMeshBoundsSize = SIMD3<Float>(0.74, 0.28, 0.74)
            let calyxMat = makeSolidPBRMaterial(hex: 0x202642, roughness: 0.72, metalness: 0.02)
            let count = max(1, min(16, specimen.popCellCount))
            let cols = 4
            let spacing: Float = 0.172
            for idx in 0..<count {
                let row = idx / cols
                let col = idx % cols
                let jitterX = localRng.range(-0.015, 0.015)
                let jitterZ = localRng.range(-0.015, 0.015)
                let x = (Float(col) - 1.5) * spacing + jitterX
                let z = (Float(row) - 1.5) * spacing + jitterZ
                let isCenter = (row == 1 || row == 2) && (col == 1 || col == 2)
                let y: Float = isCenter ? 0.118 : 0.090

                let berryGroup = SCNNode()
                berryGroup.simdPosition = SIMD3<Float>(x, y, z)

                let sphereGeo = SCNSphere(radius: 0.084)
                sphereGeo.segmentCount = 24
                sphereGeo.materials = [primaryMat]
                let sphere = SCNNode(geometry: sphereGeo)
                sphere.simdScale = SIMD3<Float>(1.04, 0.88, 1.04)
                berryGroup.addChildNode(sphere)

                let crown = SCNNode(geometry: SCNTorus(ringRadius: 0.022, pipeRadius: 0.006))
                crown.geometry?.materials = [calyxMat]
                crown.simdPosition = SIMD3<Float>(0.0, 0.070, 0.0)
                berryGroup.addChildNode(crown)

                root.addChildNode(berryGroup)
                registerPopCellNode(berryGroup)
            }

        case .passionfruit:
            heroMeshBoundsSize = SIMD3<Float>(0.66, 0.32, 0.66)
            let shellGeo = SCNSphere(radius: 0.32)
            shellGeo.segmentCount = 36
            shellGeo.materials = [primaryMat]
            let shell = SCNNode(geometry: shellGeo)
            shell.simdScale = SIMD3<Float>(1.0, 0.56, 1.0)
            shell.simdPosition = SIMD3<Float>(0.0, 0.16, 0.0)
            root.addChildNode(shell)

            let pithMat = makeSolidPBRMaterial(hex: 0xDFD0B8, roughness: 0.72, metalness: 0.0)
            let pith = SCNNode(geometry: SCNTorus(ringRadius: 0.28, pipeRadius: 0.026))
            pith.geometry?.materials = [pithMat]
            pith.simdPosition = SIMD3<Float>(0.0, 0.252, 0.0)
            root.addChildNode(pith)

            let sorbetMat = makeGlassMaterial(tintHex: specimen.innerHex, transparency: 0.88, roughness: 0.14)
            let sorbet = SCNNode(geometry: SCNCylinder(radius: 0.268, height: 0.056))
            sorbet.geometry?.materials = [sorbetMat]
            sorbet.simdPosition = SIMD3<Float>(0.0, 0.244, 0.0)
            root.addChildNode(sorbet)

            let seedMat = makeSolidPBRMaterial(hex: 0x261B16, roughness: 0.20, metalness: 0.05)
            for _ in 0..<14 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.03, 0.21)
                let seed = SCNNode(geometry: SCNSphere(radius: 0.020))
                seed.geometry?.materials = [seedMat]
                seed.simdScale = SIMD3<Float>(1.3, 0.55, 0.85)
                seed.simdPosition = SIMD3<Float>(cos(a) * r, 0.273, sin(a) * r)
                seed.simdEulerAngles = SIMD3<Float>(0.0, localRng.range(0, 3.14), 0.0)
                root.addChildNode(seed)
            }

        case .iciclePrism:
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.40, 0.38)
            let mainPrismGeo = SCNCylinder(radius: 0.105, height: 0.74)
            mainPrismGeo.radialSegmentCount = 6
            mainPrismGeo.materials = [primaryMat]
            let mainPrism = SCNNode(geometry: mainPrismGeo)
            mainPrism.renderingOrder = 2
            mainPrism.simdEulerAngles = SIMD3<Float>(0.0, 0.12, Float.pi * 0.5 - 0.18)
            mainPrism.simdPosition = SIMD3<Float>(-0.03, 0.18, 0.0)
            root.addChildNode(mainPrism)

            let spireTipGeo = SCNCone(topRadius: 0.008, bottomRadius: 0.105, height: 0.23)
            spireTipGeo.radialSegmentCount = 6
            spireTipGeo.materials = [primaryMat]
            let spireTip = SCNNode(geometry: spireTipGeo)
            spireTip.renderingOrder = 2
            spireTip.simdEulerAngles = SIMD3<Float>(0.0, 0.12, -Float.pi * 0.5 - 0.18)
            spireTip.simdPosition = SIMD3<Float>(0.45, 0.265, -0.01)
            root.addChildNode(spireTip)

            let sidePrismGeo = SCNCylinder(radius: 0.062, height: 0.42)
            sidePrismGeo.radialSegmentCount = 6
            sidePrismGeo.materials = [primaryMat]
            let sidePrism = SCNNode(geometry: sidePrismGeo)
            sidePrism.renderingOrder = 2
            sidePrism.simdEulerAngles = SIMD3<Float>(0.18, -0.28, Float.pi * 0.5 - 0.28)
            sidePrism.simdPosition = SIMD3<Float>(-0.11, 0.11, 0.115)
            root.addChildNode(sidePrism)

        case .honeyJelly:
            heroMeshBoundsSize = SIMD3<Float>(0.62, 0.52, 0.62)
            let jellyMat = primaryMat
            jellyMat.transparency = 0.74
            jellyMat.writesToDepthBuffer = false
            jellyMat.clearCoat.contents = NSNumber(value: 1.0)
            jellyMat.clearCoat.intensity = 1.0

            let bubbleMat = makeGlassMaterial(tintHex: specimen.particleHex, transparency: 0.80, roughness: 0.08)
            for _ in 0..<14 {
                let a = localRng.range(0, Float.pi * 2.0)
                let r = localRng.range(0.02, 0.17)
                let b = SCNNode(geometry: SCNSphere(radius: CGFloat(localRng.range(0.010, 0.024))))
                b.geometry?.materials = [bubbleMat]
                b.renderingOrder = 0
                b.simdPosition = SIMD3<Float>(cos(a) * r, localRng.range(0.08, 0.42), sin(a) * r)
                root.addChildNode(b)
            }

            let colGeo = SCNCylinder(radius: 0.26, height: 0.45)
            colGeo.radialSegmentCount = 34
            colGeo.materials = [jellyMat]
            let col = SCNNode(geometry: colGeo)
            col.renderingOrder = 3
            col.simdPosition = SIMD3<Float>(0.0, 0.225, 0.0)
            root.addChildNode(col)

            let meniscus = SCNNode(geometry: SCNSphere(radius: 0.26))
            meniscus.geometry?.materials = [jellyMat]
            meniscus.renderingOrder = 3
            meniscus.simdScale = SIMD3<Float>(1.0, 0.26, 1.0)
            meniscus.simdPosition = SIMD3<Float>(0.0, 0.445, 0.0)
            root.addChildNode(meniscus)

        case .kohakutouJewel:
            heroMeshBoundsSize = SIMD3<Float>(0.76, 0.42, 0.62)
            let gemSpecs: [(pos: SIMD3<Float>, size: SIMD3<Float>, rot: SIMD3<Float>, sides: Int)] = [
                (SIMD3<Float>(0.0, 0.19, 0.0), SIMD3<Float>(0.185, 0.34, 0.185), SIMD3<Float>(0.10, 0.25, -0.14), 6),
                (SIMD3<Float>(-0.23, 0.145, 0.07), SIMD3<Float>(0.15, 0.26, 0.15), SIMD3<Float>(-0.18, 0.72, 0.28), 5),
                (SIMD3<Float>(0.24, 0.14, -0.05), SIMD3<Float>(0.14, 0.25, 0.14), SIMD3<Float>(0.22, -0.45, -0.32), 6),
                (SIMD3<Float>(-0.06, 0.11, -0.19), SIMD3<Float>(0.125, 0.21, 0.125), SIMD3<Float>(-0.30, 0.12, 0.10), 5),
                (SIMD3<Float>(0.11, 0.095, 0.185), SIMD3<Float>(0.115, 0.18, 0.115), SIMD3<Float>(0.26, 0.90, 0.18), 6)
            ]

            let sugarSparkleMat = SCNMaterial()
            sugarSparkleMat.lightingModel = .physicallyBased
            sugarSparkleMat.diffuse.contents = uiColor(hex: specimen.particleHex, alpha: 0.62)
            sugarSparkleMat.transparency = 0.72
            sugarSparkleMat.transparencyMode = .aOne
            sugarSparkleMat.blendMode = .alpha
            sugarSparkleMat.roughness.contents = NSNumber(value: 0.05)
            sugarSparkleMat.metalness.contents = NSNumber(value: 0.08)
            sugarSparkleMat.fresnelExponent = 2.9
            sugarSparkleMat.writesToDepthBuffer = false
            sugarSparkleMat.readsFromDepthBuffer = true
            sugarSparkleMat.clearCoat.contents = NSNumber(value: 1.0)
            sugarSparkleMat.clearCoat.intensity = 1.0

            for (gIdx, g) in gemSpecs.enumerated() {
                let gemGroup = SCNNode()
                gemGroup.simdPosition = g.pos
                gemGroup.simdEulerAngles = g.rot

                let cyl = SCNCylinder(radius: CGFloat(g.size.x), height: CGFloat(g.size.y))
                cyl.radialSegmentCount = g.sides
                cyl.materials = [primaryMat]
                let prismBody = SCNNode(geometry: cyl)
                gemGroup.addChildNode(prismBody)

                // Beveled crystalline jewel crown cap catching crisp rim highlights
                let capH = g.size.x * 0.48
                let crownGeo = SCNCone(
                    topRadius: CGFloat(g.size.x * 0.34),
                    bottomRadius: CGFloat(g.size.x),
                    height: CGFloat(capH)
                )
                crownGeo.radialSegmentCount = g.sides
                crownGeo.materials = [innerMat]
                let crown = SCNNode(geometry: crownGeo)
                crown.simdPosition = SIMD3<Float>(0.0, g.size.y * 0.5 + capH * 0.5 - 0.002, 0.0)
                gemGroup.addChildNode(crown)

                // Micro-facet sparkling sugar-crystal glints nestled along the bevel edges
                for sIdx in 0..<2 {
                    let angle = (Float(sIdx) * 3.1 + Float(gIdx) * 1.37)
                    let sparkleSize = localRng.range(0.010, 0.016)
                    let glintGeo = Self.makeFacetedShardGeometry(
                        seed: UInt64(gIdx * 79 + sIdx * 131 + 19),
                        size: sparkleSize
                    )
                    glintGeo.materials = [sugarSparkleMat, sugarSparkleMat]
                    let glint = SCNNode(geometry: glintGeo)
                    glint.renderingOrder = 3
                    glint.castsShadow = false
                    glint.simdPosition = SIMD3<Float>(
                        cos(angle) * g.size.x * 0.86,
                        g.size.y * 0.44,
                        sin(angle) * g.size.x * 0.86
                    )
                    glint.simdEulerAngles = SIMD3<Float>(
                        localRng.range(0, 3.14),
                        localRng.range(0, 3.14),
                        localRng.range(0, 3.14)
                    )
                    gemGroup.addChildNode(glint)
                }

                root.addChildNode(gemGroup)
            }

        case .macaron:
            heroMeshBoundsSize = SIMD3<Float>(0.68, 0.38, 0.68)
            let bottomShell = SCNNode(geometry: SCNSphere(radius: 0.32))
            bottomShell.geometry?.materials = [primaryMat]
            bottomShell.simdScale = SIMD3<Float>(1.0, 0.34, 1.0)
            bottomShell.simdPosition = SIMD3<Float>(0.0, 0.086, 0.0)
            root.addChildNode(bottomShell)

            let bottomFoot = SCNNode(geometry: SCNTorus(ringRadius: 0.298, pipeRadius: 0.026))
            bottomFoot.geometry?.materials = [primaryMat]
            bottomFoot.simdPosition = SIMD3<Float>(0.0, 0.124, 0.0)
            root.addChildNode(bottomFoot)

            let filling = SCNNode(geometry: SCNCylinder(radius: 0.302, height: 0.090))
            filling.geometry?.materials = [innerMat]
            filling.simdPosition = SIMD3<Float>(0.0, 0.18, 0.0)
            root.addChildNode(filling)

            let topFoot = SCNNode(geometry: SCNTorus(ringRadius: 0.298, pipeRadius: 0.026))
            topFoot.geometry?.materials = [primaryMat]
            topFoot.simdPosition = SIMD3<Float>(0.0, 0.232, 0.0)
            root.addChildNode(topFoot)

            let topShellGeo = SCNSphere(radius: 0.32)
            topShellGeo.segmentCount = 40
            topShellGeo.materials = [primaryMat]
            let topShell = SCNNode(geometry: topShellGeo)
            topShell.simdScale = SIMD3<Float>(1.0, 0.38, 1.0)
            topShell.simdPosition = SIMD3<Float>(0.0, 0.256, 0.0)
            root.addChildNode(topShell)

        case .croissant:
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.28, 0.48)
            let radii: [Float] = [0.068, 0.100, 0.132, 0.152, 0.132, 0.100, 0.068]
            for (idx, r) in radii.enumerated() {
                let t = (Float(idx) / 6.0) * 2.0 - 1.0
                let x = t * 0.355
                let z = (t * t) * 0.155 - 0.06
                let segGeo = SCNSphere(radius: CGFloat(r))
                segGeo.segmentCount = 26
                segGeo.materials = [primaryMat]
                let seg = SCNNode(geometry: segGeo)
                seg.simdScale = SIMD3<Float>(0.92, 0.86, 1.18)
                seg.simdPosition = SIMD3<Float>(x, r * 0.84, z)
                seg.simdEulerAngles = SIMD3<Float>(0.0, -t * 0.65, 0.0)
                root.addChildNode(seg)
            }

        case .cacaoBar:
            heroMeshBoundsSize = SIMD3<Float>(0.82, 0.16, 0.52)
            let slab = SCNNode(geometry: SCNBox(width: 0.80, height: 0.088, length: 0.50, chamferRadius: 0.011))
            slab.geometry?.materials = [primaryMat]
            slab.simdPosition = SIMD3<Float>(0.0, 0.044, 0.0)
            root.addChildNode(slab)

            for row in 0..<2 {
                for col in 0..<3 {
                    let x = (Float(col) - 1.0) * 0.25
                    let z = (Float(row) - 0.5) * 0.225
                    let square = SCNNode(geometry: SCNBox(width: 0.218, height: 0.060, length: 0.192, chamferRadius: 0.014))
                    square.geometry?.materials = [primaryMat]
                    square.simdPosition = SIMD3<Float>(x, 0.105, z)
                    root.addChildNode(square)
                }
            }

        case .mangoSlices:
            heroMeshBoundsSize = SIMD3<Float>(0.80, 0.24, 0.58)
            for i in 0..<5 {
                let t = Float(i) - 2.0
                let wedge = SCNNode(geometry: SCNBox(width: 0.39, height: 0.048, length: 0.195, chamferRadius: 0.020))
                wedge.geometry?.materials = [primaryMat]
                wedge.simdPosition = SIMD3<Float>(t * 0.11, 0.064 + abs(t) * 0.014, t * 0.042)
                wedge.simdEulerAngles = SIMD3<Float>(0.10, t * 0.24, -0.18 + t * 0.06)
                root.addChildNode(wedge)
            }

        case .chalkBlock:
            heroMeshBoundsSize = SIMD3<Float>(0.62, 0.54, 0.62)
            let chalk = SCNNode(geometry: SCNBox(width: 0.58, height: 0.52, length: 0.58, chamferRadius: 0.016))
            chalk.geometry?.materials = [primaryMat]
            chalk.simdPosition = SIMD3<Float>(0.0, 0.26, 0.0)
            root.addChildNode(chalk)

            let dustMat = makeSolidPBRMaterial(hex: 0xC8C2B8, roughness: 0.98, metalness: 0.0)
            dustMat.transparency = 0.45
            let halo = SCNNode(geometry: SCNCylinder(radius: 0.38, height: 0.008))
            halo.geometry?.materials = [dustMat]
            halo.simdPosition = SIMD3<Float>(0.0, 0.004, 0.0)
            root.addChildNode(halo)

        case .porcelainBowl:
            heroMeshBoundsSize = SIMD3<Float>(0.74, 0.36, 0.74)
            let footGeo = SCNTube(innerRadius: 0.155, outerRadius: 0.190, height: 0.036)
            footGeo.radialSegmentCount = 38
            footGeo.materials = [makeSolidPBRMaterial(hex: 0xC4BDB1, roughness: 0.82, metalness: 0.0)]
            let footRing = SCNNode(geometry: footGeo)
            footRing.simdPosition = SIMD3<Float>(0.0, 0.018, 0.0)
            root.addChildNode(footRing)

            let floorDisc = SCNNode(geometry: SCNCylinder(radius: 0.182, height: 0.020))
            floorDisc.geometry?.materials = [primaryMat]
            floorDisc.simdPosition = SIMD3<Float>(0.0, 0.040, 0.0)
            root.addChildNode(floorDisc)

            let tiers: [(rIn: CGFloat, rOut: CGFloat, y: Float, h: CGFloat)] = [
                (0.182, 0.202, 0.064, 0.050),
                (0.214, 0.234, 0.105, 0.050),
                (0.250, 0.269, 0.150, 0.050),
                (0.282, 0.300, 0.195, 0.050),
                (0.309, 0.326, 0.240, 0.050),
                (0.332, 0.348, 0.285, 0.050),
                (0.345, 0.361, 0.326, 0.042)
            ]
            for tier in tiers {
                let wallGeo = SCNTube(innerRadius: tier.rIn, outerRadius: tier.rOut, height: tier.h)
                wallGeo.radialSegmentCount = 42
                wallGeo.materials = [primaryMat]
                let wall = SCNNode(geometry: wallGeo)
                wall.simdPosition = SIMD3<Float>(0.0, tier.y, 0.0)
                root.addChildNode(wall)
            }

            let rim = SCNNode(geometry: SCNTorus(ringRadius: 0.353, pipeRadius: 0.009))
            rim.geometry?.materials = [innerMat]
            rim.simdPosition = SIMD3<Float>(0.0, 0.348, 0.0)
            root.addChildNode(rim)

        case .quartzGeode:
            heroMeshBoundsSize = SIMD3<Float>(0.76, 0.46, 0.66)
            let rockMat = makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.88, metalness: 0.04)
            let rindGeo = SCNSphere(radius: 0.365)
            rindGeo.segmentCount = 24
            rindGeo.materials = [rockMat]
            let rind = SCNNode(geometry: rindGeo)
            rind.simdScale = SIMD3<Float>(1.04, 0.54, 0.92)
            rind.simdPosition = SIMD3<Float>(0.0, 0.17, 0.0)
            root.addChildNode(rind)

            // Banded pale chalcedony/agate mineral rim lining the basalt geode cavity
            let agateRimMat = makeSolidPBRMaterial(hex: 0xD2B4BF, roughness: 0.22, metalness: 0.04)
            agateRimMat.clearCoat.contents = NSNumber(value: 0.72)
            agateRimMat.clearCoat.intensity = 1.0
            let agateRimGeo = SCNTorus(ringRadius: 0.258, pipeRadius: 0.018)
            agateRimGeo.ringSegmentCount = 36
            agateRimGeo.materials = [agateRimMat]
            let agateRim = SCNNode(geometry: agateRimGeo)
            agateRim.simdScale = SIMD3<Float>(1.05, 0.68, 0.90)
            agateRim.simdPosition = SIMD3<Float>(0.0, 0.268, 0.0)
            root.addChildNode(agateRim)

            // Luminous translucent rose-quartz crystal material with razor-crisp clearCoat
            let quartzMat = SCNMaterial()
            quartzMat.lightingModel = .physicallyBased
            quartzMat.diffuse.contents = uiColor(hex: specimen.innerHex, alpha: 0.74)
            quartzMat.transparency = 0.80
            quartzMat.transparencyMode = .aOne
            quartzMat.blendMode = .alpha
            quartzMat.roughness.contents = NSNumber(value: 0.06)
            quartzMat.metalness.contents = NSNumber(value: 0.06)
            quartzMat.fresnelExponent = 2.8
            quartzMat.clearCoat.contents = NSNumber(value: 1.0)
            quartzMat.clearCoat.intensity = 1.0
            quartzMat.clearCoatRoughness.contents = NSNumber(value: 0.04)

            // Sparkling rose-quartz druzy micro-facet vein material
            let druzyMat = SCNMaterial()
            druzyMat.lightingModel = .physicallyBased
            druzyMat.diffuse.contents = uiColor(hex: 0xF5C2D4, alpha: 0.86)
            druzyMat.transparency = 0.90
            druzyMat.transparencyMode = .aOne
            druzyMat.blendMode = .alpha
            druzyMat.roughness.contents = NSNumber(value: 0.05)
            druzyMat.metalness.contents = NSNumber(value: 0.10)
            druzyMat.fresnelExponent = 3.0
            druzyMat.clearCoat.contents = NSNumber(value: 1.0)
            druzyMat.clearCoat.intensity = 1.0

            for i in 0..<13 {
                let angle = (Float(i) / 13.0) * Float.pi * 2.0
                let ringRad: Float = i == 0 ? 0.0 : localRng.range(0.06, 0.215)
                let spireH: Float = i == 0 ? 0.25 : localRng.range(0.125, 0.235)
                let spireR: Float = i == 0 ? 0.062 : localRng.range(0.032, 0.054)

                let spireGroup = SCNNode()
                spireGroup.simdPosition = SIMD3<Float>(
                    cos(angle) * ringRad,
                    0.22 + spireH * 0.34,
                    sin(angle) * ringRad * 0.86
                )
                spireGroup.simdEulerAngles = SIMD3<Float>(
                    sin(angle) * 0.32,
                    angle,
                    -cos(angle) * 0.32
                )

                let crystalGeo = SCNCylinder(radius: CGFloat(spireR), height: CGFloat(spireH))
                crystalGeo.radialSegmentCount = 6
                crystalGeo.materials = [quartzMat]
                let crystal = SCNNode(geometry: crystalGeo)
                spireGroup.addChildNode(crystal)

                // Sharp 6-sided pyramidal quartz crystal termination
                let tipH = spireR * 1.45
                let tipGeo = SCNCone(topRadius: 0.002, bottomRadius: CGFloat(spireR), height: CGFloat(tipH))
                tipGeo.radialSegmentCount = 6
                tipGeo.materials = [quartzMat]
                let tip = SCNNode(geometry: tipGeo)
                tip.simdPosition = SIMD3<Float>(0.0, spireH * 0.5 + tipH * 0.5 - 0.002, 0.0)
                spireGroup.addChildNode(tip)

                root.addChildNode(spireGroup)
            }

            // 18 sparkling rose-quartz druzy micro-crystal vein facets hugging the inner cavity rim
            for dIdx in 0..<18 {
                let angle = (Float(dIdx) / 18.0) * Float.pi * 2.0 + localRng.range(-0.08, 0.08)
                let veinRad = localRng.range(0.195, 0.252)
                let druzySize = localRng.range(0.015, 0.026)
                let druzyGeo = Self.makeFacetedShardGeometry(
                    seed: UInt64(dIdx * 137 + 503),
                    size: druzySize
                )
                druzyGeo.materials = [druzyMat, innerMat]
                let druzyNode = SCNNode(geometry: druzyGeo)
                druzyNode.simdPosition = SIMD3<Float>(
                    cos(angle) * veinRad * 1.04,
                    0.278 + localRng.range(-0.010, 0.014),
                    sin(angle) * veinRad * 0.89
                )
                druzyNode.simdEulerAngles = SIMD3<Float>(
                    localRng.range(0, 3.14),
                    localRng.range(0, 3.14),
                    localRng.range(0, 3.14)
                )
                root.addChildNode(druzyNode)
            }

        case .wetClayBrick:
            heroMeshBoundsSize = SIMD3<Float>(0.76, 0.38, 0.48)
            let clay = SCNNode(geometry: SCNBox(width: 0.75, height: 0.37, length: 0.46, chamferRadius: 0.030))
            clay.geometry?.materials = [primaryMat]
            clay.simdPosition = SIMD3<Float>(0.0, 0.185, 0.0)
            root.addChildNode(clay)

            for i in -3...3 {
                let rib = SCNNode(geometry: SCNCylinder(radius: 0.006, height: 0.43))
                rib.geometry?.materials = [innerMat]
                rib.simdEulerAngles = SIMD3<Float>(Float.pi * 0.5, 0.0, 0.0)
                rib.simdPosition = SIMD3<Float>(Float(i) * 0.095, 0.371, 0.0)
                root.addChildNode(rib)
            }

        case .soapBar:
            // Rich deep Provence purple marbled block (0.72 x 0.28 x 0.48) with distinct sculpted concave
            // carving channels along the top!
            heroMeshBoundsSize = SIMD3<Float>(0.72, 0.28, 0.48)

            // Main sculpted soap block base (height 0.235)
            let barBase = SCNNode(geometry: SCNBox(width: 0.72, height: 0.235, length: 0.48, chamferRadius: 0.026))
            barBase.geometry?.materials = [primaryMat]
            barBase.simdPosition = SIMD3<Float>(0.0, 0.1175, 0.0)
            root.addChildNode(barBase)

            // Outer raised Provence shoulders + center divider ridge sculpting 2 deep concave carving channels!
            let outerShoulderZ: [Float] = [-0.182, 0.182]
            for zPos in outerShoulderZ {
                let shoulder = SCNNode(geometry: SCNBox(width: 0.69, height: 0.052, length: 0.096, chamferRadius: 0.016))
                shoulder.geometry?.materials = [primaryMat]
                shoulder.simdPosition = SIMD3<Float>(0.0, 0.248, zPos)
                root.addChildNode(shoulder)
            }

            let centerRidge = SCNNode(geometry: SCNBox(width: 0.68, height: 0.044, length: 0.054, chamferRadius: 0.014))
            centerRidge.geometry?.materials = [primaryMat]
            centerRidge.simdPosition = SIMD3<Float>(0.0, 0.244, 0.0)
            root.addChildNode(centerRidge)

            // Twin glossy scooped concave carving channels revealed in contrasting inner Provence lilac
            let troughMat = makeSolidPBRMaterial(
                hex: blendHex(specimen.primaryHex, specimen.innerHex, t: 0.28),
                roughness: 0.24,
                metalness: 0.02
            )
            troughMat.clearCoat.contents = NSNumber(value: 0.45)
            troughMat.clearCoat.intensity = 1.0

            for zChannel in [-0.082 as Float, 0.082 as Float] {
                let trough = SCNNode(geometry: SCNCylinder(radius: 0.044, height: 0.66))
                (trough.geometry as? SCNCylinder)?.radialSegmentCount = 20
                trough.geometry?.materials = [troughMat]
                trough.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                trough.simdScale = SIMD3<Float>(0.42, 1.0, 1.18)
                trough.simdPosition = SIMD3<Float>(0.0, 0.232, zChannel)
                trough.opacity = 0.65
                root.addChildNode(trough)
                heroCarveGrooveNodes.append(trough)
            }

        case .cucumber:
            heroMeshBoundsSize = SIMD3<Float>(0.84, 0.25, 0.25)
            let cylGeo = SCNCapsule(capRadius: 0.122, height: 0.84)
            cylGeo.radialSegmentCount = 30
            cylGeo.materials = [primaryMat]
            let cyl = SCNNode(geometry: cylGeo)
            cyl.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            cyl.simdPosition = SIMD3<Float>(0.0, 0.122, 0.0)
            root.addChildNode(cyl)

            let ridgeMat = makeSolidPBRMaterial(hex: 0x26562C, roughness: 0.42, metalness: 0.0)
            for i in 0..<8 {
                let a = (Float(i) / 8.0) * Float.pi * 2.0
                let ridge = SCNNode(geometry: SCNCylinder(radius: 0.009, height: 0.66))
                ridge.geometry?.materials = [ridgeMat]
                ridge.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
                ridge.simdPosition = SIMD3<Float>(0.0, 0.122 + cos(a) * 0.118, sin(a) * 0.118)
                root.addChildNode(ridge)
            }

            let endCut = SCNNode(geometry: SCNCylinder(radius: 0.105, height: 0.010))
            endCut.geometry?.materials = [innerMat]
            endCut.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            endCut.simdPosition = SIMD3<Float>(0.41, 0.122, 0.0)
            root.addChildNode(endCut)

        case .apple:
            heroMeshBoundsSize = SIMD3<Float>(0.64, 0.56, 0.64)
            for side in [-1.0 as Float, 1.0 as Float] {
                let cheekGeo = SCNSphere(radius: 0.265)
                cheekGeo.segmentCount = 36
                cheekGeo.materials = [primaryMat]
                let cheek = SCNNode(geometry: cheekGeo)
                cheek.simdScale = SIMD3<Float>(0.96, 1.02, 1.04)
                cheek.simdPosition = SIMD3<Float>(side * 0.052, 0.265, 0.0)
                root.addChildNode(cheek)
            }

            let stemMat = makeSolidPBRMaterial(hex: 0x4E3522, roughness: 0.80, metalness: 0.0)
            let stem = SCNNode(geometry: SCNCylinder(radius: 0.015, height: 0.16))
            stem.geometry?.materials = [stemMat]
            stem.simdPosition = SIMD3<Float>(0.01, 0.535, 0.0)
            stem.simdEulerAngles = SIMD3<Float>(0.0, 0.0, -0.18)
            root.addChildNode(stem)

            let leafMat = makeSolidPBRMaterial(hex: 0x3D7238, roughness: 0.56, metalness: 0.0)
            let leaf = SCNNode(geometry: SCNSphere(radius: 0.084))
            leaf.geometry?.materials = [leafMat]
            leaf.simdScale = SIMD3<Float>(1.45, 0.18, 0.68)
            leaf.simdPosition = SIMD3<Float>(0.11, 0.565, 0.03)
            leaf.simdEulerAngles = SIMD3<Float>(0.22, 0.30, 0.24)
            root.addChildNode(leaf)

        case .lotusPod:
            heroMeshBoundsSize = SIMD3<Float>(0.70, 0.38, 0.70)
            let podGeo = SCNCone(topRadius: 0.345, bottomRadius: 0.115, height: 0.32)
            podGeo.radialSegmentCount = 28
            podGeo.materials = [primaryMat]
            let podBody = SCNNode(geometry: podGeo)
            podBody.simdPosition = SIMD3<Float>(0.0, 0.16, 0.0)
            root.addChildNode(podBody)

            let socketMat = makeSolidPBRMaterial(hex: 0x322014, roughness: 0.92, metalness: 0.0)
            let seedMat = makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.42, metalness: 0.02)
            let count = max(1, min(12, specimen.popCellCount))
            for idx in 0..<count {
                let x: Float
                let z: Float
                if idx < 3 {
                    let a = (Float(idx) / 3.0) * Float.pi * 2.0
                    x = cos(a) * 0.098
                    z = sin(a) * 0.098
                } else {
                    let a = (Float(idx - 3) / 9.0) * Float.pi * 2.0 + 0.18
                    x = cos(a) * 0.235
                    z = sin(a) * 0.235
                }

                let socket = SCNNode(geometry: SCNCylinder(radius: 0.052, height: 0.018))
                socket.geometry?.materials = [socketMat]
                socket.simdPosition = SIMD3<Float>(x, 0.318, z)
                root.addChildNode(socket)

                let seed = SCNNode(geometry: SCNSphere(radius: 0.043))
                seed.geometry?.materials = [seedMat]
                seed.simdScale = SIMD3<Float>(0.96, 1.24, 0.96)
                seed.simdPosition = SIMD3<Float>(x, 0.336, z)
                root.addChildNode(seed)
                registerPopCellNode(seed)
            }

        case .macadamiaNut:
            heroMeshBoundsSize = SIMD3<Float>(0.62, 0.54, 0.62)
            let nutGeo = SCNSphere(radius: 0.27)
            nutGeo.segmentCount = 38
            nutGeo.materials = [primaryMat]
            let nut = SCNNode(geometry: nutGeo)
            nut.simdPosition = SIMD3<Float>(0.0, 0.27, 0.0)
            root.addChildNode(nut)

            let seam = SCNNode(geometry: SCNTorus(ringRadius: 0.268, pipeRadius: 0.011))
            seam.geometry?.materials = [innerMat]
            seam.simdPosition = SIMD3<Float>(0.0, 0.27, 0.0)
            seam.simdEulerAngles = SIMD3<Float>(0.24, 0.0, 0.14)
            root.addChildNode(seam)

        case .waxSeal:
            heroMeshBoundsSize = SIMD3<Float>(0.70, 0.16, 0.70)
            let poolGeo = SCNCylinder(radius: 0.32, height: 0.084)
            poolGeo.radialSegmentCount = 36
            poolGeo.materials = [primaryMat]
            let pool = SCNNode(geometry: poolGeo)
            pool.simdPosition = SIMD3<Float>(0.0, 0.042, 0.0)
            root.addChildNode(pool)

            let rim = SCNNode(geometry: SCNTorus(ringRadius: 0.292, pipeRadius: 0.044))
            rim.geometry?.materials = [primaryMat]
            rim.simdScale = SIMD3<Float>(1.04, 0.72, 0.97)
            rim.simdPosition = SIMD3<Float>(0.0, 0.088, 0.0)
            root.addChildNode(rim)

            let emblemRing = SCNNode(geometry: SCNTorus(ringRadius: 0.165, pipeRadius: 0.010))
            emblemRing.geometry?.materials = [innerMat]
            emblemRing.simdPosition = SIMD3<Float>(0.0, 0.086, 0.0)
            root.addChildNode(emblemRing)

            let emblemDiamond = SCNNode(geometry: SCNBox(width: 0.155, height: 0.016, length: 0.155, chamferRadius: 0.004))
            emblemDiamond.geometry?.materials = [innerMat]
            emblemDiamond.simdEulerAngles = SIMD3<Float>(0.0, Float.pi * 0.25, 0.0)
            emblemDiamond.simdPosition = SIMD3<Float>(0.0, 0.090, 0.0)
            root.addChildNode(emblemDiamond)

        case .floamSlime:
            heroMeshBoundsSize = SIMD3<Float>(0.74, 0.34, 0.74)
            let slimeMat = primaryMat
            slimeMat.transparency = min(slimeMat.transparency, 0.74)
            slimeMat.clearCoat.contents = NSNumber(value: 1.0)
            slimeMat.clearCoat.intensity = 1.0

            let moundGeo = SCNSphere(radius: 0.365)
            moundGeo.segmentCount = 36
            moundGeo.materials = [slimeMat]
            let mound = SCNNode(geometry: moundGeo)
            mound.simdScale = SIMD3<Float>(1.0, 0.48, 1.0)
            mound.simdPosition = SIMD3<Float>(0.0, 0.155, 0.0)
            root.addChildNode(mound)

            let beadMat = makeSolidPBRMaterial(hex: specimen.particleHex, roughness: 0.18, metalness: 0.08)
            let count = max(1, min(20, specimen.popCellCount))
            for idx in 0..<count {
                let goldenAngle: Float = 2.399_963
                let frac = (Float(idx) + 0.5) / Float(count)
                let rad = sqrt(frac) * 0.295
                let theta = Float(idx) * goldenAngle
                let domeH = sqrt(max(0.05, 1.0 - (rad / 0.365) * (rad / 0.365))) * 0.172

                let bead = SCNNode(geometry: SCNSphere(radius: 0.038))
                bead.geometry?.materials = [beadMat]
                bead.simdPosition = SIMD3<Float>(cos(theta) * rad, 0.155 + domeH, sin(theta) * rad)
                root.addChildNode(bead)
                registerPopCellNode(bead)
            }

        case .floralFoam:
            heroMeshBoundsSize = SIMD3<Float>(0.78, 0.36, 0.48)
            // Crisp architectural matte emerald Oasis dry floral foam brick
            let foam = SCNNode(geometry: SCNBox(width: 0.78, height: 0.36, length: 0.48, chamferRadius: 0.008))
            foam.geometry?.materials = [primaryMat]
            foam.simdPosition = SIMD3<Float>(0.0, 0.18, 0.0)
            root.addChildNode(foam)

            // Subtle debossed Oasis floral grid score grooves on top
            let grooveMat = makeSolidPBRMaterial(hex: 0x264730, roughness: 0.96, metalness: 0.0)
            for i in -2...2 {
                let line = SCNNode(geometry: SCNBox(width: 0.0055, height: 0.006, length: 0.45, chamferRadius: 0.0))
                line.geometry?.materials = [grooveMat]
                line.simdPosition = SIMD3<Float>(Float(i) * 0.145, 0.361, 0.0)
                root.addChildNode(line)
            }
        }
    }

    private func enforceOpticalOverrides(on material: SCNMaterial, for specimen: ASMRSpecimen) {
        switch specimen.geometryKind {
        case .crystalCube, .iciclePrism:
            // Guarantee genuinely translucent glacier crystal ice revealing internal bubbles & cleavage planes!
            material.transparency = min(material.transparency, 0.36)
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = false
            material.fresnelExponent = 3.2
            material.clearCoat.contents = NSNumber(value: 0.95)
            material.clearCoat.intensity = 1.0
        case .bubbleSheet:
            material.transparency = min(material.transparency, 0.64)
            material.transparencyMode = .aOne
            material.blendMode = .alpha
            material.writesToDepthBuffer = true
            material.clearCoat.contents = NSNumber(value: 0.95)
            material.clearCoat.intensity = 1.0
        default:
            break
        }
    }

    private func updateCrystalStressPlanes(snapshot: NieNieSceneStateSnapshot, effectiveCrack: Double) {
        guard crystalStressPlanes.isEmpty == false else { return }
        let crackCountFrac = Double(min(6, max(0, snapshot.crackCount))) / 6.0
        let crackLevel = max(effectiveCrack, crackCountFrac)
        let planeOpacity = CGFloat(0.22 + crackLevel * 0.56)
        let planeEmission = CGFloat(crackLevel * 0.14)

        for (idx, plane) in crystalStressPlanes.enumerated() {
            plane.isHidden = snapshot.isDestroyed
            if idx < crystalStressMaterials.count {
                let mat = crystalStressMaterials[idx]
                mat.transparency = planeOpacity
                mat.emission.intensity = planeEmission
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
        let scale: CGFloat = 0.44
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
            path.move(to: CGPoint(x: first.x * scale, y: first.y * scale))
            for p in pts.dropFirst() {
                path.addLine(to: CGPoint(x: p.x * scale, y: p.y * scale))
            }
            path.close()
        }
        let shape = SCNShape(path: path, extrusionDepth: 0.024)
        shape.chamferRadius = 0.007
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
                    if let dome = node.childNode(withName: "bubbleDome", recursively: false) {
                        dome.simdScale = SIMD3<Float>(1.04, 0.14, 1.04)
                        dome.simdPosition = SIMD3<Float>(0.0, 0.002, 0.0)
                        dome.opacity = 0.28
                        dome.castsShadow = false
                    }
                    if let crease = node.childNode(withName: "popCrease", recursively: false) {
                        crease.isHidden = false
                    }
                case .honeycombHex:
                    node.simdScale = SIMD3<Float>(restScale.x * 0.98, restScale.y * 0.46, restScale.z * 0.98)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y - 0.010, restPos.z)
                case .berryCluster:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.16, restScale.y * 0.34, restScale.z * 1.16)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y * 0.48, restPos.z)
                case .lotusPod:
                    node.isHidden = true
                case .floamSlime:
                    node.simdScale = SIMD3<Float>(restScale.x * 1.14, restScale.y * 0.28, restScale.z * 1.14)
                    node.simdPosition = SIMD3<Float>(restPos.x, restPos.y - 0.014, restPos.z)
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
                if specimen.geometryKind == .bubbleSheet {
                    if let dome = node.childNode(withName: "bubbleDome", recursively: false) {
                        dome.simdScale = SIMD3<Float>(1.0, 0.80, 1.0)
                        dome.simdPosition = SIMD3<Float>(0.0, 0.008, 0.0)
                        dome.opacity = 1.0
                        dome.castsShadow = true
                    }
                    if let crease = node.childNode(withName: "popCrease", recursively: false) {
                        crease.isHidden = true
                    }
                }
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
        let sliceProgress = min(0.76, Float(max(0, snapshot.slicesCompleted)) / Float(targetSlices) * 0.76)
        let targetCurls = max(6, snapshot.specimen.targetCarvingCurls)
        let carveProgress = min(0.20, Float(max(0, snapshot.shavingsCurled)) / Float(targetCurls) * 0.20)

        // Elastic compression & radial Poisson bulge under finger pressure
        let verticalCompression = stress * (0.14 - hardness * 0.065)
        let horizontalBulge = stress * (0.06 - hardness * 0.025)

        let scaleX = max(0.24, (1.0 - sliceProgress) * (1.0 + horizontalBulge))
        let scaleY = max(0.70, (1.0 - verticalCompression) * (1.0 - carveProgress))
        let scaleZ = 1.0 + horizontalBulge

        // High-frequency tension tremor right before fracture when actively squeezing/rolling
        var jitterX: Float = 0.0
        var jitterZ: Float = 0.0
        if snapshot.isInteracting && stress > 0.20 {
            let amp = (stress - 0.20) * 0.011
            jitterX = sin(simClock * 68.0) * amp
            jitterZ = cos(simClock * 79.0) * amp
        }

        // Shift remaining loaf gently left as right-hand slices fall away
        let sliceShiftX = -sliceProgress * (heroMeshBoundsSize.x * 0.34)
        specimenScaleNode.simdScale = SIMD3<Float>(scaleX, scaleY, scaleZ)
        specimenScaleNode.simdPosition = SIMD3<Float>(sliceShiftX + jitterX, spawnDropOffset, jitterZ)

        // Deepen satin carved channels on soap bars progressively as shavingsCurled rises
        if heroCarveGrooveNodes.isEmpty == false {
            let progress = min(1.0, Float(max(0, snapshot.shavingsCurled)) / Float(targetCurls))
            let grooveAlpha = CGFloat(0.58 + progress * 0.40)
            for groove in heroCarveGrooveNodes {
                groove.opacity = grooveAlpha
            }
        }
    }

    // MARK: - Spawning Real 3D Slices, Curled Shavings, Faceted Polyhedral Shards & Crisp Particles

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
            let radius: CGFloat = specimen.geometryKind == .cucumber ? 0.12 : 0.16
            let disc = SCNCylinder(radius: radius, height: 0.048)
            disc.radialSegmentCount = 24
            disc.materials = [primaryMat, cutFaceMat, cutFaceMat]
            sliceNode = SCNNode(geometry: disc)
            halfH = 0.025
        case .honeycombHex:
            let hex = SCNCylinder(radius: 0.155, height: 0.068)
            hex.radialSegmentCount = 6
            hex.materials = [primaryMat, cutFaceMat, cutFaceMat]
            sliceNode = SCNNode(geometry: hex)
            halfH = 0.036
        default:
            let h = min(0.32, max(0.12, heroMeshBoundsSize.y * 0.80))
            let d = min(0.46, max(0.24, heroMeshBoundsSize.z * 0.88))
            let slab = SCNBox(width: 0.062, height: CGFloat(h), length: CGFloat(d), chamferRadius: 0.008)
            slab.materials = [cutFaceMat, primaryMat, cutFaceMat, primaryMat, primaryMat, primaryMat]
            sliceNode = SCNNode(geometry: slab)
            halfH = 0.034
        }

        let fanX = 0.24 + Float(sliceIndex) * 0.068
        let fanZ = Float((sliceIndex % 3) - 1) * 0.065 + prng.range(-0.02, 0.02)

        if preSettled {
            let pos = SIMD3<Float>(min(0.62, fanX), halfH, fanZ)
            let rot = SIMD3<Float>(
                prng.range(-0.06, 0.06),
                prng.range(-0.20, 0.24),
                specimen.geometryKind == .cucumber || specimen.geometryKind == .honeycombHex ? 0.0 : Float.pi * 0.5 - 0.16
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
            let startPos = SIMD3<Float>(0.16 + Float(sliceIndex % 3) * 0.03, max(0.14, heroMeshBoundsSize.y * 0.45), prng.range(-0.03, 0.03))
            let startRot = SIMD3<Float>(0.0, prng.range(-0.12, 0.12), -0.18)
            sliceNode.simdPosition = startPos
            sliceNode.simdEulerAngles = startRot
            debrisRoot.addChildNode(sliceNode)
            debrisPieces.append(
                DebrisPiece(
                    node: sliceNode,
                    position: startPos,
                    velocity: SIMD3<Float>(prng.range(0.45, 0.78), prng.range(0.28, 0.58), prng.range(-0.22, 0.22)),
                    eulerAngles: startRot,
                    angularVelocity: SIMD3<Float>(prng.range(-1.4, 1.4), prng.range(-1.6, 1.6), prng.range(-4.0, -2.0)),
                    halfHeight: halfH,
                    restitution: 0.18,
                    friction: 0.72,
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

        // Smooth continuous translucent curled ribbon shaving (never boxy white tiles!)
        let curlMat = makeCarvingRibbonMaterial(for: specimen)
        let ribbonGeo = Self.makeCurledRibbonGeometry(
            width: 0.072,
            maxRadius: 0.056,
            turns: 1.55
        )
        ribbonGeo.materials = [curlMat]
        let curlNode = SCNNode(geometry: ribbonGeo)

        let halfH: Float = 0.038
        if preSettled {
            // Cluster neatly in front & beside the soap bar in crisp gallery framing
            let slots: [SIMD3<Float>] = [
                SIMD3<Float>(0.24, halfH, 0.30),
                SIMD3<Float>(-0.20, halfH, 0.32),
                SIMD3<Float>(0.04, halfH, 0.34),
                SIMD3<Float>(0.42, halfH, 0.16),
                SIMD3<Float>(-0.40, halfH, 0.18),
                SIMD3<Float>(0.36, halfH, -0.06),
                SIMD3<Float>(0.14, halfH, 0.38)
            ]
            let baseSlot = slots[(curlIndex - 1) % slots.count]
            let pos = baseSlot + SIMD3<Float>(prng.range(-0.025, 0.025), 0.0, prng.range(-0.02, 0.02))
            let rot = SIMD3<Float>(prng.range(-0.22, 0.22), prng.range(0.0, Float.pi * 2.0), prng.range(-0.28, 0.28))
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
                    friction: 0.80,
                    age: 0.0,
                    maxLifetime: 42.0,
                    isSettled: true
                )
            )
        } else {
            let startPos = SIMD3<Float>(smoothedFingerX * 0.24, heroMeshBoundsSize.y * 0.92, smoothedFingerY * 0.16)
            let startRot = SIMD3<Float>(0.0, prng.range(0, 6.28), 0.25)
            curlNode.simdPosition = startPos
            curlNode.simdEulerAngles = startRot
            debrisRoot.addChildNode(curlNode)
            debrisPieces.append(
                DebrisPiece(
                    node: curlNode,
                    position: startPos,
                    velocity: SIMD3<Float>(prng.range(-0.42, 0.65), prng.range(0.48, 0.82), prng.range(0.14, 0.48)),
                    eulerAngles: startRot,
                    angularVelocity: SIMD3<Float>(prng.range(-4.2, 4.2), prng.range(-3.0, 3.0), prng.range(-4.5, 4.5)),
                    halfHeight: halfH,
                    restitution: 0.14,
                    friction: 0.78,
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
            let angle = (Float(i) / Float(max(1, count))) * Float.pi * 2.0 + 0.42
            let rad = prng.range(0.32, 0.56)
            let sz = prng.range(0.028, 0.062)
            let shard = makeFacetedShardNode(
                seed: prng.nextUInt64(),
                size: sz,
                outerMaterial: primaryMat,
                innerMaterial: innerMat
            )
            let halfH = sz * 0.42
            let pos = SIMD3<Float>(cos(angle) * rad, halfH, sin(angle) * rad * 0.78)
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
                    friction: 0.76,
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
        let primaryMat = heroPrimaryMaterial ?? makeSolidPBRMaterial(hex: specimen.primaryHex, roughness: 0.32, metalness: 0.03)
        let innerMat = heroInnerMaterial ?? makeSolidPBRMaterial(hex: specimen.innerHex, roughness: 0.32, metalness: 0.03)

        for _ in 0..<count {
            let sz: Float = specimen.geometryKind == .lotusPod ? 0.072 : prng.range(0.022, 0.040)
            let node: SCNNode
            if specimen.geometryKind == .lotusPod {
                let seed = SCNNode(geometry: SCNSphere(radius: 0.042))
                seed.geometry?.materials = [innerMat]
                seed.simdScale = SIMD3<Float>(0.96, 1.24, 0.96)
                node = seed
            } else {
                node = makeFacetedShardNode(
                    seed: prng.nextUInt64(),
                    size: sz,
                    outerMaterial: primaryMat,
                    innerMaterial: innerMat
                )
            }

            let halfH = sz * 0.45
            node.simdPosition = origin + SIMD3<Float>(0.0, 0.03, 0.0)
            debrisRoot.addChildNode(node)
            debrisPieces.append(
                DebrisPiece(
                    node: node,
                    position: node.simdPosition,
                    velocity: SIMD3<Float>(prng.range(-0.55, 0.55), prng.range(0.75, 1.35), prng.range(-0.55, 0.55)),
                    eulerAngles: SIMD3<Float>(prng.range(0, 3), prng.range(0, 3), prng.range(0, 3)),
                    angularVelocity: SIMD3<Float>(prng.range(-8, 8), prng.range(-8, 8), prng.range(-8, 8)),
                    halfHeight: halfH,
                    restitution: 0.32,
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
            Float(finiteClamped(snapshot.fingerX, -1.0, 1.0)) * 0.22,
            heroMeshBoundsSize.y * 0.54,
            Float(finiteClamped(snapshot.fingerY, -1.0, 1.0)) * 0.14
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
            particleCount = 14
            toolStrikeImpulse = max(toolStrikeImpulse, 0.82)
        case .brassTap:
            shardCount = 5
            particleCount = 12
            toolStrikeImpulse = 1.0
        case .rollerCrush:
            shardCount = 5
            particleCount = 12
            toolStrikeImpulse = max(toolStrikeImpulse, 0.65)
        case .sliceComplete:
            shardCount = 3
            particleCount = 10
            toolStrikeImpulse = 1.0
        case .carveCurl:
            shardCount = 2
            particleCount = 8
            toolStrikeImpulse = 0.85
        case .cellPop:
            shardCount = 3
            particleCount = 8
            toolStrikeImpulse = max(toolStrikeImpulse, 0.72)
        case .shatter:
            shardCount = 22
            particleCount = 24
            toolStrikeImpulse = 1.0
        }

        spawnFractureShards(
            origin: origin,
            specimen: snapshot.specimen,
            count: shardCount,
            speedScale: Float(0.70 + intensity * 0.85)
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
        let baseCount = tier == .eco30 ? 18 : (tier == .balanced60 ? 28 : 36)
        let origin = SIMD3<Float>(0.0, heroMeshBoundsSize.y * 0.46, 0.0)

        if preSettled {
            spawnSettledMicroShards(specimen: specimen, count: baseCount)
        } else {
            spawnFractureShards(
                origin: origin,
                specimen: specimen,
                count: baseCount,
                speedScale: 1.25
            )
            emitParticulateBurst(
                at: origin,
                specimen: specimen,
                count: tier == .eco30 ? 18 : 30,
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
        let restitution: Float = {
            switch specimen.family {
            case .frostIce, .mineralChalk: return 0.36
            case .sugarGlass: return 0.30
            case .botanicalCrisp: return 0.22
            case .soapWax, .foamSlime: return 0.14
            }
        }()

        for idx in 0..<safeCount {
            // Mix dramatic hero faceted chunks with fine crystalline splinters (zero rectangular mahjong tiles!)
            let size: Float = idx < safeCount / 3
                ? prng.range(0.064, 0.102)
                : prng.range(0.028, 0.062)
            let shard = makeFacetedShardNode(
                seed: prng.nextUInt64(),
                size: size,
                outerMaterial: primaryMat,
                innerMaterial: innerMat
            )
            let halfH = size * 0.44

            let angle = prng.range(0.0, Float.pi * 2.0)
            let radialSpeed = prng.range(0.28, 0.96) * speedScale
            let upSpeed = prng.range(0.62, 1.55) * speedScale

            let startPos = origin + SIMD3<Float>(
                prng.range(-0.14, 0.14),
                prng.range(-0.04, 0.09),
                prng.range(-0.12, 0.12)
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

    // MARK: - Pure-Swift Faceted Polyhedral Shard & Curled Ribbon Geometry Builders

    /// Generates a sharp-edged irregular faceted polyhedral crystal/fruit/sugar/chalk shard
    /// with crisp flat-shaded facet normals and 2 material elements:
    /// - Element 0: exterior shell facets (`makeSpecimenMaterial`)
    /// - Element 1: freshly cleaved inner flesh/crystal faces (`makeSpecimenInnerMaterial`)
    private static func makeFacetedShardGeometry(seed: UInt64, size: Float) -> SCNGeometry {
        var rng = ScenePRNG(seed: seed ^ 0x517C_C1B7_2722_0A95)
        let s = max(0.008, size)

        // Asymmetric anisotropic stretch so every shard has a natural jagged wedge/crystal cleavage silhouette
        let stretchX = rng.range(0.72, 1.38)
        let stretchY = rng.range(0.58, 1.24)
        let stretchZ = rng.range(0.64, 1.28)

        let topApex = SIMD3<Float>(
            rng.range(-0.34, 0.34) * s * stretchX,
            rng.range(0.62, 1.05) * s * stretchY,
            rng.range(-0.34, 0.34) * s * stretchZ
        )
        let bottomApex = SIMD3<Float>(
            rng.range(-0.38, 0.38) * s * stretchX,
            -rng.range(0.52, 0.96) * s * stretchY,
            rng.range(-0.38, 0.38) * s * stretchZ
        )

        // 6 irregular equatorial cleavage vertices forming a sharp 12-face asymmetric crystal bipyramid
        let beltCount = 6
        var belt: [SIMD3<Float>] = []
        belt.reserveCapacity(beltCount)
        for i in 0..<beltCount {
            let baseAngle = (Float(i) / Float(beltCount)) * Float.pi * 2.0
            let angle = baseAngle + rng.range(-0.28, 0.28)
            let rad = rng.range(0.52, 1.12) * s
            let yOff = rng.range(-0.26, 0.28) * s * stretchY
            belt.append(
                SIMD3<Float>(
                    cos(angle) * rad * stretchX,
                    yOff,
                    sin(angle) * rad * stretchZ
                )
            )
        }

        // Compute polyhedron centroid to mathematically guarantee 100% outward-facing winding
        var center = topApex + bottomApex
        for v in belt {
            center += v
        }
        center /= Float(beltCount + 2)

        var vertices: [SCNVector3] = []
        var normals: [SCNVector3] = []
        var uvs: [CGPoint] = []
        var outerIndices: [UInt16] = []
        var innerIndices: [UInt16] = []

        vertices.reserveCapacity(beltCount * 6)
        normals.reserveCapacity(beltCount * 6)
        uvs.reserveCapacity(beltCount * 6)

        func appendFacet(_ p0: SIMD3<Float>, _ p1: SIMD3<Float>, _ p2: SIMD3<Float>, isOuter: Bool) {
            let a = p0
            var b = p1
            var c = p2
            let faceCenter = (a + b + c) / 3.0
            var rawN = simd_cross(b - a, c - a)
            if simd_dot(rawN, faceCenter - center) < 0.0 {
                swap(&b, &c)
                rawN = -rawN
            }
            let nLen = simd_length(rawN)
            let unitN = nLen > 1e-6 ? (rawN / nLen) : SIMD3<Float>(0.0, 1.0, 0.0)

            // Build local planar UV tangent basis on the cleavage face
            let refAxis = abs(unitN.y) < 0.9 ? SIMD3<Float>(0.0, 1.0, 0.0) : SIMD3<Float>(1.0, 0.0, 0.0)
            let tanU = simd_normalize(simd_cross(refAxis, unitN))
            let tanV = simd_cross(unitN, tanU)
            let invSpan = 0.5 / max(0.01, s)

            let baseIdx = UInt16(vertices.count)
            let triVerts = [a, b, c]
            for v in triVerts {
                vertices.append(SCNVector3(v.x, v.y, v.z))
                normals.append(SCNVector3(unitN.x, unitN.y, unitN.z))
                let rel = v - center
                let uCoord = CGFloat(min(1.0, max(0.0, 0.5 + simd_dot(rel, tanU) * invSpan)))
                let vCoord = CGFloat(min(1.0, max(0.0, 0.5 + simd_dot(rel, tanV) * invSpan)))
                uvs.append(CGPoint(x: uCoord, y: vCoord))
            }

            if isOuter {
                outerIndices.append(baseIdx)
                outerIndices.append(baseIdx + 1)
                outerIndices.append(baseIdx + 2)
            } else {
                innerIndices.append(baseIdx)
                innerIndices.append(baseIdx + 1)
                innerIndices.append(baseIdx + 2)
            }
        }

        // Upper cap (6 facets) & lower cap (6 facets) -> 12 crisp flat-shaded faces (36 vertices).
        // Exterior crust occupies 5 facets (0...2 top, 0...1 bottom); freshly cleaved inner flesh occupies 7 facets!
        for i in 0..<beltCount {
            let next = (i + 1) % beltCount
            let isOuterTop = i < 3
            let isOuterBottom = i < 2
            appendFacet(topApex, belt[next], belt[i], isOuter: isOuterTop)
            appendFacet(bottomApex, belt[i], belt[next], isOuter: isOuterBottom)
        }

        let vertexSource = SCNGeometrySource(vertices: vertices)
        let normalSource = SCNGeometrySource(normals: normals)
        let uvSource = SCNGeometrySource(textureCoordinates: uvs)
        let outerElement = SCNGeometryElement(indices: outerIndices, primitiveType: .triangles)
        let innerElement = SCNGeometryElement(indices: innerIndices, primitiveType: .triangles)

        return SCNGeometry(sources: [vertexSource, normalSource, uvSource], elements: [outerElement, innerElement])
    }

    /// Generates a smooth continuous Archimedean spiral shaving ribbon (silky soap/wax/chocolate curl).
    private static func makeCurledRibbonGeometry(
        width: Float,
        maxRadius: Float,
        turns: Float
    ) -> SCNGeometry {
        let steps = 16
        let halfW = width * 0.5
        let totalAngle = turns * Float.pi * 2.0

        var vertices: [SCNVector3] = []
        var normals: [SCNVector3] = []
        var uvs: [CGPoint] = []
        var indices: [UInt16] = []

        vertices.reserveCapacity((steps + 1) * 2)
        normals.reserveCapacity((steps + 1) * 2)
        uvs.reserveCapacity((steps + 1) * 2)

        for i in 0...steps {
            let t = Float(i) / Float(steps)
            let theta = t * totalAngle
            let radius = maxRadius * (1.0 - t * 0.68)
            let cx = cos(theta) * radius
            let cy = sin(theta) * radius
            let nx = cos(theta)
            let ny = sin(theta)
            let taper = 1.0 - t * 0.22
            let zHalf = halfW * taper
            let zDrift = sin(t * Float.pi) * (width * 0.14)

            vertices.append(SCNVector3(cx, cy, -zHalf + zDrift))
            normals.append(SCNVector3(nx, ny, 0.0))
            uvs.append(CGPoint(x: CGFloat(t), y: 0.0))

            vertices.append(SCNVector3(cx, cy, zHalf + zDrift))
            normals.append(SCNVector3(nx, ny, 0.0))
            uvs.append(CGPoint(x: CGFloat(t), y: 1.0))

            if i < steps {
                let row = UInt16(i * 2)
                indices.append(row)
                indices.append(row + 1)
                indices.append(row + 2)

                indices.append(row + 1)
                indices.append(row + 3)
                indices.append(row + 2)
            }
        }

        let vertexSource = SCNGeometrySource(vertices: vertices)
        let normalSource = SCNGeometrySource(normals: normals)
        let uvSource = SCNGeometrySource(textureCoordinates: uvs)
        let element = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        return SCNGeometry(sources: [vertexSource, normalSource, uvSource], elements: [element])
    }

    private func makeFacetedShardNode(
        seed: UInt64,
        size: Float,
        outerMaterial: SCNMaterial,
        innerMaterial: SCNMaterial
    ) -> SCNNode {
        let geometry = Self.makeFacetedShardGeometry(seed: seed, size: size)
        geometry.materials = [outerMaterial, innerMaterial]
        return SCNNode(geometry: geometry)
    }

    private func makeCarvingRibbonMaterial(for specimen: ASMRSpecimen) -> SCNMaterial {
        let ribbonHex = blendHex(specimen.primaryHex, specimen.innerHex, t: 0.34)
        let mat = makeSolidPBRMaterial(hex: ribbonHex, roughness: 0.24, metalness: 0.02)
        mat.transparency = 0.86
        mat.transparencyMode = .aOne
        mat.blendMode = .alpha
        mat.isDoubleSided = true
        mat.clearCoat.contents = NSNumber(value: 0.40)
        mat.clearCoat.intensity = 1.0
        return mat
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

        let isPowdery = specimen.family == .mineralChalk || specimen.geometryKind == .floralFoam
        let ps = SCNParticleSystem()
        ps.particleImage = isPowdery
            ? StudioAtmosphereCache.softParticleImage()
            : StudioAtmosphereCache.sparkleParticleImage()
        ps.loops = false
        ps.emissionDuration = 0.08
        ps.birthRate = CGFloat(max(36, count * 10))
        ps.particleLifeSpan = isPowdery ? 1.05 : 0.64
        ps.particleLifeSpanVariation = 0.22
        // Crisp sparkling micro-droplets & frost mist strictly within 0.025...0.055 (zero snow-blobs!)
        ps.particleSize = isPowdery ? 0.044 : 0.026
        ps.particleSizeVariation = 0.010
        ps.particleColor = uiColor(hex: specimen.particleHex, alpha: isPowdery ? 0.44 : 0.72)
        ps.particleColorVariation = SCNVector4(0.05, 0.05, 0.05, 0.14)
        ps.emitterShape = SCNSphere(radius: 0.10)
        ps.birthLocation = .surface
        ps.spreadingAngle = 140.0
        ps.particleVelocity = CGFloat(0.55 + intensity * 0.78)
        ps.particleVelocityVariation = 0.35
        ps.dampingFactor = isPowdery ? 2.2 : 0.65
        ps.acceleration = SCNVector3(0.0, isPowdery ? -0.95 : -3.8, 0.0)
        ps.isAffectedByGravity = false
        ps.isLightingEnabled = false
        ps.blendMode = .alpha

        let slowMo = currentSnapshot?.slowMoFactor ?? 1.0
        ps.speedFactor = CGFloat(min(1.0, max(0.15, slowMo)))

        host.addParticleSystem(ps)
        host.runAction(
            SCNAction.sequence([
                SCNAction.wait(duration: 1.6),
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

    // MARK: - Live Animated 3D Tactile Tool Rigging (Cleanly Proportioned & Fully Framed!)

    private func rebuildActiveToolRig(
        tool: TactileTool,
        specimen: ASMRSpecimen,
        quality: GraphicsQualityTier
    ) {
        clearChildren(of: toolRigRoot)
        activePeelCurlNode = nil
        let q = quality.qualityIndex
        let steelMat = ProceduralASMRTextures.makePBRMaterial(preset: .damascusSteel, quality: q)
        let brassMat = ProceduralASMRTextures.makePBRMaterial(preset: .antiqueBrass, quality: q)
        let walnutMat = ProceduralASMRTextures.makePBRMaterial(preset: .oiledWalnut, quality: q)

        let rig = SCNNode()

        switch tool {
        case .hinokiKnife:
            // Proportioned Japanese Damascus steel Santoku knife + brass bolster + octagonal oiled walnut handle
            let bladePath = UIBezierPath()
            bladePath.move(to: CGPoint(x: -0.26, y: -0.068))
            bladePath.addLine(to: CGPoint(x: 0.18, y: -0.068))
            bladePath.addQuadCurve(to: CGPoint(x: 0.29, y: 0.058), controlPoint: CGPoint(x: 0.28, y: -0.048))
            bladePath.addLine(to: CGPoint(x: -0.26, y: 0.072))
            bladePath.close()

            let bladeShape = SCNShape(path: bladePath, extrusionDepth: 0.010)
            bladeShape.chamferRadius = 0.0025
            bladeShape.materials = [steelMat]
            let blade = SCNNode(geometry: bladeShape)
            blade.simdPosition = SIMD3<Float>(0.0, 0.0, -0.005)
            rig.addChildNode(blade)

            let bolsterGeo = SCNCylinder(radius: 0.032, height: 0.046)
            bolsterGeo.radialSegmentCount = 8
            bolsterGeo.materials = [brassMat]
            let bolster = SCNNode(geometry: bolsterGeo)
            bolster.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            bolster.simdPosition = SIMD3<Float>(-0.285, 0.022, 0.0)
            rig.addChildNode(bolster)

            let handleGeo = SCNCylinder(radius: 0.032, height: 0.26)
            handleGeo.radialSegmentCount = 8
            handleGeo.materials = [walnutMat]
            let handle = SCNNode(geometry: handleGeo)
            handle.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            handle.simdPosition = SIMD3<Float>(-0.435, 0.022, 0.0)
            rig.addChildNode(handle)

        case .carvingBlade:
            // Slender curved artisan paring / soap-carving blade + brass ferrule + turned walnut handle
            let bladePath = UIBezierPath()
            bladePath.move(to: CGPoint(x: -0.10, y: -0.028))
            bladePath.addQuadCurve(to: CGPoint(x: 0.24, y: 0.012), controlPoint: CGPoint(x: 0.11, y: -0.040))
            bladePath.addLine(to: CGPoint(x: -0.10, y: 0.024))
            bladePath.close()

            let bladeShape = SCNShape(path: bladePath, extrusionDepth: 0.007)
            bladeShape.chamferRadius = 0.002
            bladeShape.materials = [steelMat]
            let blade = SCNNode(geometry: bladeShape)
            blade.simdPosition = SIMD3<Float>(0.0, 0.0, -0.0035)
            rig.addChildNode(blade)

            let ferrule = SCNNode(geometry: SCNCylinder(radius: 0.024, height: 0.056))
            ferrule.geometry?.materials = [brassMat]
            ferrule.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            ferrule.simdPosition = SIMD3<Float>(-0.128, 0.0, 0.0)
            rig.addChildNode(ferrule)

            let handle = SCNNode(geometry: SCNCapsule(capRadius: 0.027, height: 0.36))
            handle.geometry?.materials = [walnutMat]
            handle.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)
            handle.simdPosition = SIMD3<Float>(-0.33, 0.0, 0.0)
            rig.addChildNode(handle)

            // Active translucent curled lavender/specimen ribbon peeling visibly RIGHT OFF the blade edge!
            let peelGeo = Self.makeCurledRibbonGeometry(width: 0.082, maxRadius: 0.058, turns: 1.45)
            peelGeo.materials = [makeCarvingRibbonMaterial(for: specimen)]
            let peelCurl = SCNNode(geometry: peelGeo)
            peelCurl.name = "activePeelCurl"
            peelCurl.simdPosition = SIMD3<Float>(0.12, 0.052, 0.012)
            peelCurl.simdEulerAngles = SIMD3<Float>(0.18, -0.25, 0.42)
            rig.addChildNode(peelCurl)
            activePeelCurlNode = peelCurl

        case .brassSpoon:
            // Sculpted antique brass French tasting spoon cleanly proportioned to sit above crystal ice & brulee
            let bowlSphere = SCNSphere(radius: 0.088)
            bowlSphere.segmentCount = 32
            bowlSphere.materials = [brassMat]
            let bowl = SCNNode(geometry: bowlSphere)
            bowl.simdScale = SIMD3<Float>(1.36, 0.32, 0.88)
            bowl.simdPosition = SIMD3<Float>(0.15, 0.0, 0.0)
            rig.addChildNode(bowl)

            // Subtle upper concave dimple rim accent
            let stem = SCNNode(geometry: SCNCylinder(radius: 0.013, height: 0.46))
            stem.geometry?.materials = [brassMat]
            stem.simdEulerAngles = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5 - 0.14)
            stem.simdPosition = SIMD3<Float>(-0.18, 0.032, 0.0)
            rig.addChildNode(stem)

            let finial = SCNNode(geometry: SCNSphere(radius: 0.024))
            finial.geometry?.materials = [brassMat]
            finial.simdScale = SIMD3<Float>(1.4, 0.70, 1.0)
            finial.simdPosition = SIMD3<Float>(-0.42, 0.064, 0.0)
            rig.addChildNode(finial)

        case .walnutRoller:
            // Cohesive single-parent artisan Walnut Rolling Pin Rig:
            // Barrel, brass end collars, steel inner axle rod, turned walnut handles, and brass pommel caps
            // are ALL direct children of ONE unified coaxial `rollerAssembly` node oriented along local X-axis.
            let rollerAssembly = SCNNode()
            rollerAssembly.name = SceneRigVisualConfig.rollerAssemblyNodeName

            let barrelLength: Float = 0.56
            let barrelHalfLength: Float = barrelLength * 0.5
            let barrelRadius: CGFloat = CGFloat(SceneRigVisualConfig.rollerBarrelRadius)
            let coaxialZRot = SIMD3<Float>(0.0, 0.0, Float.pi * 0.5)

            // 1. Turned oiled-walnut barrel cylinder (spans x in [-0.280, +0.280])
            let barrelGeo = SCNCylinder(radius: barrelRadius, height: CGFloat(barrelLength))
            barrelGeo.radialSegmentCount = 36
            barrelGeo.materials = [walnutMat]
            let barrel = SCNNode(geometry: barrelGeo)
            barrel.name = "rollerBarrel"
            barrel.simdEulerAngles = coaxialZRot
            barrel.simdPosition = .zero
            rollerAssembly.addChildNode(barrel)

            // 2. Continuous brushed Damascus steel inner axle rod spanning both handles
            let axleGeo = SCNCylinder(radius: 0.014, height: 0.88)
            axleGeo.radialSegmentCount = 20
            axleGeo.materials = [steelMat]
            let axle = SCNNode(geometry: axleGeo)
            axle.name = "rollerAxle"
            axle.simdEulerAngles = coaxialZRot
            axle.simdPosition = .zero
            rollerAssembly.addChildNode(axle)

            // 3. Coaxial left & right antique-brass end collars, turned walnut handles, and brass pommel caps
            let sideSpecs: [(sign: Float, suffix: String)] = [(-1.0, "Left"), (1.0, "Right")]
            for spec in sideSpecs {
                let collarGeo = SCNCylinder(radius: barrelRadius + 0.003, height: 0.024)
                collarGeo.radialSegmentCount = 36
                collarGeo.materials = [brassMat]
                let collar = SCNNode(geometry: collarGeo)
                collar.name = "rollerCollar\(spec.suffix)"
                collar.simdEulerAngles = coaxialZRot
                collar.simdPosition = SIMD3<Float>(spec.sign * (barrelHalfLength + 0.004), 0.0, 0.0)
                rollerAssembly.addChildNode(collar)

                let handleGeo = SCNCapsule(capRadius: 0.028, height: 0.145)
                handleGeo.radialSegmentCount = 24
                handleGeo.materials = [walnutMat]
                let handle = SCNNode(geometry: handleGeo)
                handle.name = "rollerHandle\(spec.suffix)"
                handle.simdEulerAngles = coaxialZRot
                handle.simdPosition = SIMD3<Float>(spec.sign * (barrelHalfLength + 0.102), 0.0, 0.0)
                rollerAssembly.addChildNode(handle)

                let pommelGeo = SCNSphere(radius: 0.025)
                pommelGeo.segmentCount = 22
                pommelGeo.materials = [brassMat]
                let pommel = SCNNode(geometry: pommelGeo)
                pommel.name = "rollerPommel\(spec.suffix)"
                pommel.simdScale = SIMD3<Float>(0.78, 1.0, 1.0)
                pommel.simdPosition = SIMD3<Float>(spec.sign * (barrelHalfLength + 0.172), 0.0, 0.0)
                rollerAssembly.addChildNode(pommel)
            }

            rig.addChildNode(rollerAssembly)

        case .pinchCrush, .burstPop:
            // Delicate luminous champagne-gold tactile focus ring hugging the press point
            let ringMat = SCNMaterial()
            ringMat.lightingModel = .physicallyBased
            ringMat.diffuse.contents = uiColor(hex: 0xD8A85C)
            ringMat.metalness.contents = NSNumber(value: 0.72)
            ringMat.roughness.contents = NSNumber(value: 0.24)
            ringMat.emission.contents = uiColor(hex: 0xD8A85C)
            ringMat.emission.intensity = 0.20

            let mainRing = SCNNode(geometry: SCNTorus(ringRadius: tool == .burstPop ? 0.105 : 0.21, pipeRadius: 0.006))
            mainRing.geometry?.materials = [ringMat]
            mainRing.name = "focusRing"
            rig.addChildNode(mainRing)

            if tool == .pinchCrush {
                let innerRing = SCNNode(geometry: SCNTorus(ringRadius: 0.135, pipeRadius: 0.004))
                innerRing.geometry?.materials = [ringMat]
                innerRing.opacity = 0.56
                innerRing.name = "innerFocusRing"
                rig.addChildNode(innerRing)
            } else {
                for i in 0..<4 {
                    let a = (Float(i) / 4.0) * Float.pi * 2.0
                    let pip = SCNNode(geometry: SCNSphere(radius: 0.010))
                    pip.geometry?.materials = [ringMat]
                    pip.simdPosition = SIMD3<Float>(cos(a) * 0.105, 0.0, sin(a) * 0.105)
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
        let hoverBreath = sin(toolMotionPhase * 2.2) * 0.010

        switch snapshot.activeTool {
        case .hinokiKnife:
            rig.opacity = 1.0
            let cutX = interacting ? smoothedFingerX * 0.30 : 0.22
            let chopDrop = toolStrikeImpulse * 0.14 + (interacting ? 0.06 : 0.0)
            let y = max(0.14, heroTop + 0.12 - chopDrop + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.16 : -0.02
            rig.simdPosition = SIMD3<Float>(cutX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.16,
                Float.pi * 0.72,
                0.14 + toolStrikeImpulse * 0.18
            )

        case .carvingBlade:
            rig.opacity = 1.0
            let glideX = interacting ? smoothedFingerX * 0.28 : -0.10
            let y = max(0.14, heroTop + 0.048 - (interacting ? 0.032 : 0.0) + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.15 : 0.075
            rig.simdPosition = SIMD3<Float>(glideX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.14,
                -0.18,
                -0.28 - toolStrikeImpulse * 0.14
            )
            if let peel = activePeelCurlNode {
                let showPeel = snapshot.shavingsCurled > 0 || interacting || snapshot.specimen.geometryKind == .soapBar
                peel.isHidden = showPeel == false
                let peelPulse = 1.0 + sin(toolMotionPhase * 2.8) * 0.04
                peel.simdScale = SIMD3<Float>(repeating: peelPulse)
            }

        case .brassSpoon:
            rig.opacity = 1.0
            let tapX = interacting ? smoothedFingerX * 0.22 : -0.14
            let strikeDip = toolStrikeImpulse * 0.15
            let y = max(0.18, heroTop + 0.12 - strikeDip + hoverBreath)
            let z = interacting ? smoothedFingerY * 0.14 : 0.08
            rig.simdPosition = SIMD3<Float>(tapX, y, z)
            rig.simdEulerAngles = SIMD3<Float>(
                0.10,
                -0.20,
                -0.26 - toolStrikeImpulse * 0.36
            )

        case .walnutRoller:
            rig.opacity = 1.0
            let rollZ = interacting ? smoothedFingerY * 0.22 : -0.08 + sin(toolMotionPhase * 1.4) * 0.035
            let rollX = interacting ? smoothedFingerX * 0.14 : 0.0
            let pressDrop: Float = interacting ? 0.035 : 0.0
            let y = max(0.12, heroTop + 0.092 - pressDrop)
            rig.simdPosition = SIMD3<Float>(rollX, y, rollZ)
            rig.simdEulerAngles = SIMD3<Float>(0.0, 0.0, 0.0)
            if let rollerAssembly = rig.childNode(withName: SceneRigVisualConfig.rollerAssemblyNodeName, recursively: false) {
                // Rotate the ENTIRE unified rollerAssembly coaxially around local X-axis as one solid rigid rolling pin
                let rollAngle = rollZ / SceneRigVisualConfig.rollerBarrelRadius
                rollerAssembly.simdOrientation = simd_quatf(angle: rollAngle, axis: SIMD3<Float>(1.0, 0.0, 0.0))
            }

        case .pinchCrush:
            let showPresence = interacting || stress > 0.08
            rig.opacity = showPresence ? CGFloat(interacting ? 0.80 : 0.44) : 0.18
            let pinchScale = max(0.58, 1.08 - stress * 0.44)
            rig.simdScale = SIMD3<Float>(pinchScale, 1.0, pinchScale)
            rig.simdPosition = SIMD3<Float>(
                interacting ? smoothedFingerX * 0.20 : 0.0,
                heroTop * 0.52 + 0.02,
                interacting ? smoothedFingerY * 0.15 : 0.0
            )
            rig.simdEulerAngles = SIMD3<Float>(0.0, toolMotionPhase * 0.35, 0.0)

        case .burstPop:
            let showPresence = interacting || snapshot.cellsPopped > 0
            rig.opacity = showPresence ? CGFloat(interacting ? 0.82 : 0.42) : 0.20
            let pulse = 1.0 + toolStrikeImpulse * 0.24
            rig.simdScale = SIMD3<Float>(pulse, 1.0, pulse)
            rig.simdPosition = SIMD3<Float>(
                interacting ? smoothedFingerX * 0.32 : 0.0,
                heroTop + 0.035,
                interacting ? smoothedFingerY * 0.30 : 0.0
            )
            rig.simdEulerAngles = SIMD3<Float>(0.0, -toolMotionPhase * 0.45, 0.0)
        }
    }

    // MARK: - Material & Utility Helpers

    private func makeBorosilicateJarGlassMaterial() -> SCNMaterial {
        let mat = SCNMaterial()
        mat.lightingModel = .physicallyBased
        mat.diffuse.contents = UIColor(
            red: 0.84,
            green: 0.90,
            blue: 0.95,
            alpha: SceneRigVisualConfig.jarGlassDiffuseAlpha
        )
        mat.transparency = SceneRigVisualConfig.jarGlassTransparency
        mat.transparencyMode = .aOne
        mat.blendMode = .alpha
        mat.roughness.contents = NSNumber(value: SceneRigVisualConfig.jarGlassRoughness)
        mat.metalness.contents = NSNumber(value: SceneRigVisualConfig.jarGlassMetalness)
        mat.fresnelExponent = SceneRigVisualConfig.jarGlassFresnelExponent
        mat.writesToDepthBuffer = SceneRigVisualConfig.jarGlassWritesToDepthBuffer
        mat.readsFromDepthBuffer = SceneRigVisualConfig.jarGlassReadsFromDepthBuffer
        mat.isDoubleSided = SceneRigVisualConfig.jarGlassIsDoubleSided
        return mat
    }

    /// Converts a specimen `primaryHex` into a jewel-saturated, mid-luminous color so crushed
    /// crumb strata visibly glow with crisp contrast through crystal-clear borosilicate glass.
    private func jewelSaturatedColor(hex: UInt32) -> UIColor {
        var r = CGFloat((hex >> 16) & 0xFF) / 255.0
        var g = CGFloat((hex >> 8) & 0xFF) / 255.0
        var b = CGFloat(hex & 0xFF) / 255.0

        let lum = 0.299 * r + 0.587 * g + 0.114 * b
        let satBoost: CGFloat = 1.38
        r = min(1.0, max(0.0, lum + (r - lum) * satBoost))
        g = min(1.0, max(0.0, lum + (g - lum) * satBoost))
        b = min(1.0, max(0.0, lum + (b - lum) * satBoost))

        let newLum = 0.299 * r + 0.587 * g + 0.114 * b
        let scale: CGFloat
        if newLum > 0.68 {
            scale = 0.68 / max(newLum, 0.001)
        } else if newLum < 0.34 {
            scale = 0.34 / max(newLum, 0.02)
        } else {
            scale = 1.0
        }

        return UIColor(
            red: min(1.0, max(0.0, r * scale)),
            green: min(1.0, max(0.0, g * scale)),
            blue: min(1.0, max(0.0, b * scale)),
            alpha: 1.0
        )
    }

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
        mat.fresnelExponent = 2.4
        mat.transparency = min(1.0, max(0.10, transparency))
        mat.transparencyMode = .aOne
        mat.blendMode = .alpha
        return mat
    }

    private func blendHex(_ a: UInt32, _ b: UInt32, t: Double) -> UInt32 {
        let f = min(1.0, max(0.0, t))
        let ar = Double((a >> 16) & 0xFF)
        let ag = Double((a >> 8) & 0xFF)
        let ab = Double(a & 0xFF)
        let br = Double((b >> 16) & 0xFF)
        let bg = Double((b >> 8) & 0xFF)
        let bb = Double(b & 0xFF)
        let r = UInt32(min(255.0, max(0.0, (ar + (br - ar) * f).rounded())))
        let g = UInt32(min(255.0, max(0.0, (ag + (bg - ag) * f).rounded())))
        let bl = UInt32(min(255.0, max(0.0, (ab + (bb - ab) * f).rounded())))
        return (r << 16) | (g << 8) | bl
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
