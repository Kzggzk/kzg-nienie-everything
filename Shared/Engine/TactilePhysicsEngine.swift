import Foundation

// MARK: - Multi-Tool Tactile Fracture Physics Engine (Foundation-Only, Deterministic, NaN-Proof)

public enum TactilePhysicsEngine: Sendable {
    public static let proTrialPreviewSeconds: Double = 5.0
    public static let shatterSlowMoSeconds: Double = 0.85

    // MARK: - Numeric Hygiene & Formatting

    public static func finite(_ value: Double, fallback: Double = 0.0) -> Double {
        let safeFallback = fallback.isFinite ? fallback : 0.0
        return value.isFinite ? value : safeFallback
    }

    public static func clamped(
        _ value: Double,
        min lower: Double,
        max upper: Double,
        fallback: Double? = nil
    ) -> Double {
        let lo = lower.isFinite ? lower : 0.0
        let hi = upper.isFinite ? max(lo, upper) : max(lo, 1.0)
        let fb: Double
        if let provided = fallback, provided.isFinite {
            fb = Swift.min(hi, Swift.max(lo, provided))
        } else {
            fb = lo
        }
        guard value.isFinite else { return fb }
        return Swift.min(hi, Swift.max(lo, value))
    }

    public static func formatDuration(_ seconds: Double) -> String {
        let safeSeconds = max(0.0, finite(seconds, fallback: 0.0))
        let total = Int(safeSeconds.rounded(.down))
        let minutes = total / 60
        let remainder = total % 60
        let paddedRemainder = remainder < 10 ? "0\(remainder)" : "\(remainder)"
        return "\(minutes):\(paddedRemainder)"
    }

    public static func formatScore(_ score: Int) -> String {
        let safe = Swift.min(100, Swift.max(0, score))
        return "\(safe)"
    }

    public static func formatPriceUSD(_ price: Double) -> String {
        let safe = max(0.0, finite(price, fallback: 0.0))
        return String(format: "$%.2f", locale: Locale(identifier: "en_US_POSIX"), safe)
    }

    // MARK: - Endless ASMR Flow Combo Chain

    /// Creates a crisp, unbroken specimen state while carrying forward the active Endless Flow
    /// combo chain clamped cleanly to `0...999`.
    public static func freshContinuationState(
        for specimen: ASMRSpecimen,
        tool: TactileTool,
        carryingCombo previousCombo: Int
    ) -> TactileSessionState {
        var next = TactileSessionState.fresh(
            for: specimen,
            tool: tool,
            trialSecondsRemaining: nil
        )
        next.comboCount = Swift.min(999, Swift.max(0, previousCombo))
        next.stressFraction = 0.0
        next.fractureProgress = 0.0
        next.crackCount = 0
        next.slicesCompleted = 0
        next.shavingsCurled = 0
        next.cellsPopped = 0
        next.isDestroyed = false
        next.tingleScore = 0
        next.peakDecibelNorm = 0.0
        next.elapsedSeconds = 0.0
        next.slowMoRemainingSeconds = 0.0
        next.sliceStrokeAccumulator = 0.0
        next.carveDistanceAccumulator = 0.0
        next.rollerWaveAccumulator = 0.0
        next.tapDamageAccumulator = 0.0
        return next
    }

    // MARK: - 1. Pinch & Crush Physics

    public static func applyPinchForce(
        state: TactileSessionState,
        pressureDelta: Double,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .pinchCrush

        let pan = clamped(fingerX, min: -1.0, max: 1.0, fallback: next.lastFingerX)
        let posY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerX = pan
        next.lastFingerY = posY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        let safeDelta = clamped(pressureDelta, min: 0.0, max: 1.5, fallback: 0.0)
        guard safeDelta > 0.0001 else {
            return (next, [])
        }

        let resistanceScale = 1.26 - (0.56 * specimen.hardness)
        let effectiveDelta = safeDelta * resistanceScale
        let prevStress = next.stressFraction
        let newStress = min(1.0, prevStress + effectiveDelta)
        next.stressFraction = newStress
        next.fractureProgress = max(next.fractureProgress, newStress)

        var events: [TactileImpulseEvent] = []

        // Emit subtle sub-zero / shell tension stress ticks along early build-up bands.
        let prevBand = Int(floor(prevStress / 0.11))
        let newBand = Int(floor(newStress / 0.11))
        if newBand > prevBand && newStress < 0.96 {
            let tickIntensity = clamped(0.22 + (newStress * 0.45), min: 0.15, max: 0.72)
            let tickPitch = clamped((specimen.brittleness - 0.5) * 0.35 + (newStress * 0.18), min: -0.5, max: 0.5)
            events.append(
                TactileImpulseEvent(
                    kind: .stressTick,
                    intensity: tickIntensity,
                    pan: pan,
                    pitchOffset: tickPitch,
                    shardSpawnCount: newStress > 0.4 ? 1 : 0,
                    dustBurstCount: Int((1.0 + (1.0 - specimen.wetness) * 2.5).rounded())
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, tickIntensity * 0.75)
        }

        // Progressive hairline & structural micro-cracks at 0.35, 0.55, 0.72.
        let microThresholds = [0.35, 0.55, 0.72]
        for (index, threshold) in microThresholds.enumerated() {
            if prevStress < threshold && newStress >= threshold {
                next.crackCount += 1
                next.comboCount += 1
                let crackIntensity = clamped(0.48 + Double(index) * 0.12 + specimen.brittleness * 0.14, min: 0.40, max: 0.88)
                let shardCount = max(2, Int((2.0 + specimen.brittleness * 4.0).rounded()))
                let dustCount = max(3, Int((4.0 + (1.0 - specimen.wetness) * 5.0).rounded()))
                events.append(
                    TactileImpulseEvent(
                        kind: .microCrack,
                        intensity: crackIntensity,
                        pan: pan,
                        pitchOffset: clamped(Double(index) * 0.08 - 0.05, min: -0.5, max: 0.5),
                        shardSpawnCount: shardCount,
                        dustBurstCount: dustCount
                    )
                )
                next.peakDecibelNorm = max(next.peakDecibelNorm, crackIntensity)
            }
        }

        // Major pre-shatter structural fissure at 0.86.
        if prevStress < 0.86 && newStress >= 0.86 && newStress < 1.0 {
            next.crackCount += 1
            next.comboCount += 1
            let majorIntensity = clamped(0.76 + specimen.brittleness * 0.16, min: 0.72, max: 0.94)
            let shardCount = max(5, Int((5.0 + specimen.brittleness * 6.0).rounded()))
            let dustCount = max(8, Int((8.0 + (1.0 - specimen.wetness) * 9.0).rounded()))
            events.append(
                TactileImpulseEvent(
                    kind: .majorCrack,
                    intensity: majorIntensity,
                    pan: pan,
                    pitchOffset: clamped((specimen.hardness - 0.5) * 0.25, min: -0.5, max: 0.5),
                    shardSpawnCount: shardCount,
                    dustBurstCount: dustCount
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, majorIntensity)
        }

        // Dramatic shatter at full tension!
        if newStress >= 0.9999 {
            next.stressFraction = 1.0
            next.fractureProgress = 1.0
            next.isDestroyed = true
            next.crackCount += 2
            next.comboCount += 2
            next.slowMoRemainingSeconds = shatterSlowMoSeconds
            if next.totalCells > 1 {
                next.poppedMask = Array(repeating: true, count: next.totalCells)
                next.cellsPopped = next.totalCells
            }
            let shatterIntensity = clamped(0.92 + specimen.brittleness * 0.08, min: 0.90, max: 1.0)
            let shards = max(16, Int((16.0 + specimen.brittleness * 18.0).rounded()))
            let dust = max(14, Int((14.0 + (1.0 - specimen.wetness * 0.6) * 18.0).rounded()))
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: shatterIntensity,
                    pan: pan,
                    pitchOffset: clamped((specimen.brittleness - 0.5) * 0.2, min: -0.4, max: 0.4),
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = 1.0
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - 2. Damascus Hinoki Knife Slice Physics

    public static func applyKnifeSlice(
        state: TactileSessionState,
        strokeProgressDelta: Double,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .hinokiKnife

        let pan = clamped(fingerX, min: -1.0, max: 1.0, fallback: next.lastFingerX)
        let posY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerX = pan
        next.lastFingerY = posY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        let safeDelta = clamped(strokeProgressDelta, min: 0.0, max: 2.0, fallback: 0.0)
        guard safeDelta > 0.0001 else {
            return (next, [])
        }

        let targetSlices = max(4, min(12, specimen.defaultSliceCount))
        let bladeGain = 1.06 - (0.06 * specimen.hardness)
        let prevAccum = next.sliceStrokeAccumulator
        var accum = prevAccum + (safeDelta * bladeGain)

        var events: [TactileImpulseEvent] = []

        // Intermediate blade shear whisper while gliding through the specimen.
        if prevAccum < 0.42 && accum >= 0.42 && accum < 1.0 {
            let tickIntensity = clamped(0.32 + specimen.hardness * 0.28, min: 0.25, max: 0.65)
            events.append(
                TactileImpulseEvent(
                    kind: .stressTick,
                    intensity: tickIntensity,
                    pan: pan,
                    pitchOffset: clamped((specimen.hardness - 0.5) * 0.30, min: -0.4, max: 0.4),
                    shardSpawnCount: 1,
                    dustBurstCount: max(1, Int((2.0 + (1.0 - specimen.wetness) * 3.0).rounded()))
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, tickIntensity)
        }

        // Complete one or more crisp slices cleanly.
        var safetyIterations = 0
        while accum >= 0.9999 && next.slicesCompleted < targetSlices && safetyIterations < targetSlices {
            safetyIterations += 1
            accum = max(0.0, accum - 1.0)
            next.slicesCompleted += 1
            next.comboCount += 1

            let sliceRatio = Double(next.slicesCompleted) / Double(targetSlices)
            next.fractureProgress = min(1.0, sliceRatio)
            next.stressFraction = max(next.stressFraction, sliceRatio * 0.88)

            // Sweep stereo pan slightly across the cutting board if fingerX is centered.
            let slicePan: Double
            if abs(pan) > 0.05 {
                slicePan = pan
            } else {
                let normalizedPos = (Double(next.slicesCompleted - 1) / Double(max(1, targetSlices - 1))) * 1.4 - 0.7
                slicePan = clamped(normalizedPos, min: -1.0, max: 1.0)
            }

            let sliceIntensity = clamped(0.64 + specimen.hardness * 0.20 + sliceRatio * 0.12, min: 0.55, max: 0.96)
            let pitch = clamped(-0.18 + sliceRatio * 0.36, min: -0.4, max: 0.4)
            let shards = max(3, Int((3.0 + specimen.brittleness * 5.0).rounded()))
            let dust = max(4, Int((4.0 + (1.0 - specimen.wetness * 0.5) * 8.0).rounded()))

            events.append(
                TactileImpulseEvent(
                    kind: .sliceComplete,
                    intensity: sliceIntensity,
                    pan: slicePan,
                    pitchOffset: pitch,
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, sliceIntensity)
        }

        next.sliceStrokeAccumulator = next.slicesCompleted >= targetSlices ? 0.0 : accum

        if next.slicesCompleted >= targetSlices {
            next.isDestroyed = true
            next.fractureProgress = 1.0
            next.stressFraction = 1.0
            next.slowMoRemainingSeconds = 0.65
            next.comboCount += 1
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: 0.88,
                    pan: pan,
                    pitchOffset: 0.12,
                    shardSpawnCount: max(10, targetSlices * 2),
                    dustBurstCount: max(10, Int((12.0 + (1.0 - specimen.wetness) * 10.0).rounded()))
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, 0.92)
        } else {
            let partial = (Double(next.slicesCompleted) + min(0.95, accum)) / Double(targetSlices)
            next.fractureProgress = max(next.fractureProgress, min(0.99, partial))
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - 3. Artisan Carving Blade Physics (Soap, Wax, Chalk, Clay Curls)

    public static func applyCarvingStroke(
        state: TactileSessionState,
        dragDistance: Double,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .carvingBlade

        let pan = clamped(fingerX, min: -1.0, max: 1.0, fallback: next.lastFingerX)
        let posY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerX = pan
        next.lastFingerY = posY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        let safeDistance = clamped(dragDistance, min: 0.0, max: 2.0, fallback: 0.0)
        guard safeDistance > 0.0001 else {
            return (next, [])
        }

        let targetCurls = specimen.targetCarvingCurls
        let carveGain = 1.08 - (0.08 * specimen.hardness)
        let prevAccum = next.carveDistanceAccumulator
        var accum = prevAccum + (safeDistance * carveGain)

        var events: [TactileImpulseEvent] = []

        // Continuous silky micro-scrape whisper during blade glide.
        if prevAccum < 0.45 && accum >= 0.45 && accum < 1.0 {
            let scrapeIntensity = clamped(0.30 + (1.0 - specimen.wetness) * 0.24, min: 0.22, max: 0.62)
            events.append(
                TactileImpulseEvent(
                    kind: .stressTick,
                    intensity: scrapeIntensity,
                    pan: pan,
                    pitchOffset: clamped(0.10 + (posY * 0.15), min: -0.4, max: 0.4),
                    shardSpawnCount: 1,
                    dustBurstCount: max(2, Int((3.0 + (1.0 - specimen.wetness) * 4.0).rounded()))
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, scrapeIntensity)
        }

        var safetyIterations = 0
        while accum >= 0.9999 && next.shavingsCurled < targetCurls && safetyIterations < targetCurls {
            safetyIterations += 1
            accum = max(0.0, accum - 1.0)
            next.shavingsCurled += 1
            next.comboCount += 1

            let ratio = Double(next.shavingsCurled) / Double(targetCurls)
            next.fractureProgress = min(1.0, ratio)
            next.stressFraction = max(next.stressFraction, ratio * 0.80)

            let curlIntensity = clamped(0.56 + ratio * 0.24 + (1.0 - specimen.wetness) * 0.10, min: 0.50, max: 0.92)
            let pitch = clamped(-0.14 + ratio * 0.34, min: -0.4, max: 0.4)
            let shards = max(2, Int((2.0 + specimen.brittleness * 4.0).rounded()))
            let dust = max(4, Int((5.0 + (1.0 - specimen.wetness) * 6.0).rounded()))

            events.append(
                TactileImpulseEvent(
                    kind: .carveCurl,
                    intensity: curlIntensity,
                    pan: pan,
                    pitchOffset: pitch,
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, curlIntensity)
        }

        next.carveDistanceAccumulator = next.shavingsCurled >= targetCurls ? 0.0 : accum

        if next.shavingsCurled >= targetCurls {
            next.isDestroyed = true
            next.fractureProgress = 1.0
            next.stressFraction = 1.0
            next.slowMoRemainingSeconds = 0.60
            next.comboCount += 1
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: 0.85,
                    pan: pan,
                    pitchOffset: 0.16,
                    shardSpawnCount: max(12, targetCurls + 4),
                    dustBurstCount: max(12, Int((14.0 + (1.0 - specimen.wetness) * 10.0).rounded()))
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, 0.90)
        } else {
            let partial = (Double(next.shavingsCurled) + min(0.95, accum)) / Double(targetCurls)
            next.fractureProgress = max(next.fractureProgress, min(0.99, partial))
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - 4. Antique Brass Spoon Tap Physics (Spiderweb Shell Cracking)

    public static func applyBrassTap(
        state: TactileSessionState,
        impactStrength: Double,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .brassSpoon

        let pan = clamped(fingerX, min: -1.0, max: 1.0, fallback: next.lastFingerX)
        let posY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerX = pan
        next.lastFingerY = posY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        let safeImpact = clamped(impactStrength, min: 0.05, max: 1.5, fallback: 0.75)
        let prevDamage = next.tapDamageAccumulator
        let damageDelta = safeImpact * (0.20 + (0.26 * specimen.brittleness)) / (0.62 + (0.52 * specimen.hardness))
        let newDamage = min(1.0, prevDamage + damageDelta)

        next.tapDamageAccumulator = newDamage
        next.crackCount += 1
        next.comboCount += 1
        next.stressFraction = max(next.stressFraction, newDamage)
        next.fractureProgress = max(next.fractureProgress, newDamage)

        var events: [TactileImpulseEvent] = []

        // Primary resonant brass strike impulse.
        let tapIntensity = clamped(0.50 + safeImpact * 0.34, min: 0.45, max: 0.95)
        let tapPitch = clamped((specimen.hardness - 0.5) * 0.38 + (Double(next.crackCount % 5) * 0.04 - 0.08), min: -0.5, max: 0.5)
        events.append(
            TactileImpulseEvent(
                kind: .brassTap,
                intensity: tapIntensity,
                pan: pan,
                pitchOffset: tapPitch,
                shardSpawnCount: max(2, Int((1.5 + specimen.brittleness * 3.5).rounded())),
                dustBurstCount: max(3, Int((3.0 + (1.0 - specimen.wetness) * 5.0).rounded()))
            )
        )
        next.peakDecibelNorm = max(next.peakDecibelNorm, tapIntensity)

        // Spreading spiderweb fracture milestones.
        if prevDamage < 0.40 && newDamage >= 0.40 && newDamage < 1.0 {
            events.append(
                TactileImpulseEvent(
                    kind: .microCrack,
                    intensity: clamped(0.62 + specimen.brittleness * 0.16, min: 0.55, max: 0.86),
                    pan: pan,
                    pitchOffset: 0.08,
                    shardSpawnCount: 4,
                    dustBurstCount: 6
                )
            )
        } else if prevDamage < 0.72 && newDamage >= 0.72 && newDamage < 1.0 {
            events.append(
                TactileImpulseEvent(
                    kind: .majorCrack,
                    intensity: clamped(0.78 + specimen.brittleness * 0.14, min: 0.72, max: 0.95),
                    pan: pan,
                    pitchOffset: 0.14,
                    shardSpawnCount: 8,
                    dustBurstCount: 11
                )
            )
        }

        // Complete shell fracture breakthrough.
        if newDamage >= 0.9999 {
            next.isDestroyed = true
            next.stressFraction = 1.0
            next.fractureProgress = 1.0
            next.slowMoRemainingSeconds = shatterSlowMoSeconds
            next.comboCount += 2
            let shards = max(18, Int((18.0 + specimen.brittleness * 18.0).rounded()))
            let dust = max(14, Int((14.0 + (1.0 - specimen.wetness * 0.5) * 16.0).rounded()))
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: 0.96,
                    pan: pan,
                    pitchOffset: clamped((specimen.brittleness - 0.4) * 0.25, min: -0.4, max: 0.4),
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = 1.0
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - 5. Oiled Walnut Roller Sweep Physics (Wave-Front Crackle Cascade)

    public static func applyRollerSweep(
        state: TactileSessionState,
        sweepDelta: Double,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .walnutRoller

        let pan = clamped(fingerX, min: -1.0, max: 1.0, fallback: next.lastFingerX)
        let posY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerX = pan
        next.lastFingerY = posY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        let safeDelta = clamped(sweepDelta, min: 0.0, max: 1.5, fallback: 0.0)
        guard safeDelta > 0.0001 else {
            return (next, [])
        }

        let rollerGain = 1.14 - (0.22 * specimen.hardness)
        let prevWave = next.rollerWaveAccumulator
        let newWave = min(1.0, prevWave + (safeDelta * rollerGain))
        next.rollerWaveAccumulator = newWave
        next.fractureProgress = max(next.fractureProgress, newWave)
        next.stressFraction = max(next.stressFraction, newWave)

        var events: [TactileImpulseEvent] = []

        let prevBand = Int(floor(prevWave / 0.14))
        let newBand = Int(floor(newWave / 0.14))
        let burstCount = max(newBand - prevBand, (safeDelta * rollerGain >= 0.07 ? 1 : 0))
        let clampedBursts = min(4, max(0, burstCount))

        for idx in 0..<clampedBursts {
            next.crackCount += 1
            next.comboCount += 1

            // For multi-cell specimens like Bubble Wrap or Frozen Berries, pop cells beneath the roller wave-front.
            if next.totalCells > 1 && next.cellsPopped < next.totalCells {
                if let unpoppedIndex = next.poppedMask.firstIndex(of: false) {
                    next.poppedMask[unpoppedIndex] = true
                    next.cellsPopped += 1
                }
            }

            let sweepPan = clamped(pan + Double(idx) * 0.12 - Double(clampedBursts - 1) * 0.06, min: -1.0, max: 1.0)
            let burstIntensity = clamped(0.54 + newWave * 0.30 + specimen.brittleness * 0.12, min: 0.48, max: 0.94)
            let shards = max(3, Int((3.0 + specimen.brittleness * 6.0).rounded()))
            let dust = max(6, Int((6.0 + (1.0 - specimen.wetness) * 10.0).rounded()))

            events.append(
                TactileImpulseEvent(
                    kind: .rollerCrush,
                    intensity: burstIntensity,
                    pan: sweepPan,
                    pitchOffset: clamped((Double(idx) * 0.07) - 0.10 + (specimen.brittleness - 0.5) * 0.2, min: -0.45, max: 0.45),
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, burstIntensity)
        }

        if newWave >= 0.9999 {
            next.isDestroyed = true
            next.fractureProgress = 1.0
            next.stressFraction = 1.0
            next.slowMoRemainingSeconds = 0.75
            next.comboCount += 2
            if next.totalCells > 1 {
                next.poppedMask = Array(repeating: true, count: next.totalCells)
                next.cellsPopped = next.totalCells
            }
            let shards = max(16, Int((16.0 + specimen.brittleness * 16.0).rounded()))
            let dust = max(16, Int((16.0 + (1.0 - specimen.wetness * 0.5) * 18.0).rounded()))
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: 0.94,
                    pan: pan,
                    pitchOffset: 0.06,
                    shardSpawnCount: shards,
                    dustBurstCount: dust
                )
            )
            next.peakDecibelNorm = 1.0
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - 6. Multi-Cell Stereo Pop & Burst Physics

    public static func applyCellPop(
        state: TactileSessionState,
        cellIndex: Int,
        fingerX: Double,
        fingerY: Double,
        specimen: ASMRSpecimen
    ) -> (state: TactileSessionState, events: [TactileImpulseEvent]) {
        var next = normalizedState(state, for: specimen)
        next.activeTool = .burstPop

        let safeFingerX = clamped(fingerX, min: -1.0, max: 1.0, fallback: 0.0)
        let safeFingerY = clamped(fingerY, min: -1.0, max: 1.0, fallback: next.lastFingerY)
        next.lastFingerY = safeFingerY

        guard next.isDestroyed == false, next.isTrialExpired == false else {
            return (next, [])
        }

        // Single-cell solid specimens still respond crisply to Pop & Burst over 4 escalating bursts.
        if next.totalCells <= 1 {
            next.lastFingerX = safeFingerX
            let newProgress = min(1.0, next.fractureProgress + 0.26)
            next.fractureProgress = newProgress
            next.stressFraction = max(next.stressFraction, newProgress)
            next.crackCount += 1
            next.comboCount += 1

            var events: [TactileImpulseEvent] = [
                TactileImpulseEvent(
                    kind: .cellPop,
                    intensity: clamped(0.62 + newProgress * 0.28, min: 0.55, max: 0.92),
                    pan: safeFingerX,
                    pitchOffset: clamped(-0.15 + newProgress * 0.32, min: -0.4, max: 0.4),
                    shardSpawnCount: 3,
                    dustBurstCount: 5
                )
            ]
            next.peakDecibelNorm = max(next.peakDecibelNorm, 0.78)

            if newProgress >= 0.9999 {
                next.poppedMask = [true]
                next.cellsPopped = 1
                next.isDestroyed = true
                next.fractureProgress = 1.0
                next.stressFraction = 1.0
                next.slowMoRemainingSeconds = 0.65
                events.append(
                    TactileImpulseEvent(
                        kind: .shatter,
                        intensity: 0.90,
                        pan: safeFingerX,
                        pitchOffset: 0.14,
                        shardSpawnCount: 16,
                        dustBurstCount: 14
                    )
                )
                next.peakDecibelNorm = 0.96
            }

            next.tingleScore = computeTingleScore(state: next, specimen: specimen)
            return (next, events)
        }

        // Multi-cell specimen matrix (e.g. 25-cell Bubble Wrap, 19-cell Honeycomb, 16-cell Blueberries, 12-cell Lotus Pod).
        guard cellIndex >= 0 && cellIndex < next.poppedMask.count else {
            return (next, [])
        }
        guard next.poppedMask[cellIndex] == false else {
            return (next, [])
        }

        next.poppedMask[cellIndex] = true
        next.cellsPopped = next.poppedMask.filter { $0 }.count
        next.comboCount += 1

        let columns = max(1, Int(ceil(sqrt(Double(next.totalCells)))))
        let col = cellIndex % columns
        let gridPan = columns > 1 ? ((Double(col) / Double(columns - 1)) * 2.0) - 1.0 : 0.0
        let resolvedPan: Double
        if abs(safeFingerX) > 0.001 {
            resolvedPan = clamped((gridPan * 0.65) + (safeFingerX * 0.35), min: -1.0, max: 1.0)
        } else {
            resolvedPan = clamped(gridPan, min: -1.0, max: 1.0)
        }
        next.lastFingerX = resolvedPan

        let ratio = Double(next.cellsPopped) / Double(next.totalCells)
        next.fractureProgress = min(1.0, ratio)
        next.stressFraction = max(next.stressFraction, ratio)

        let popIntensity = clamped(0.68 + ratio * 0.24, min: 0.62, max: 0.94)
        let pitchWave = Double((cellIndex * 7) % 11) / 10.0
        let pitchOffset = clamped((pitchWave * 0.36) - 0.18 + (ratio * 0.12), min: -0.45, max: 0.45)

        var events: [TactileImpulseEvent] = [
            TactileImpulseEvent(
                kind: .cellPop,
                intensity: popIntensity,
                pan: resolvedPan,
                pitchOffset: pitchOffset,
                shardSpawnCount: max(2, Int((2.0 + specimen.brittleness * 3.0).rounded())),
                dustBurstCount: max(3, Int((3.0 + specimen.wetness * 4.0).rounded()))
            )
        ]
        next.peakDecibelNorm = max(next.peakDecibelNorm, popIntensity)

        if next.cellsPopped >= next.totalCells {
            next.isDestroyed = true
            next.fractureProgress = 1.0
            next.stressFraction = 1.0
            next.slowMoRemainingSeconds = 0.65
            next.comboCount += 2
            events.append(
                TactileImpulseEvent(
                    kind: .shatter,
                    intensity: 0.90,
                    pan: resolvedPan,
                    pitchOffset: 0.18,
                    shardSpawnCount: max(14, next.totalCells),
                    dustBurstCount: 14
                )
            )
            next.peakDecibelNorm = max(next.peakDecibelNorm, 0.95)
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return (next, events)
    }

    // MARK: - Continuous Frame Step

    public static func stepFrame(
        state: TactileSessionState,
        dt: Double,
        specimen: ASMRSpecimen
    ) -> TactileSessionState {
        var next = normalizedState(state, for: specimen)
        let safeDT = clamped(dt, min: 0.0, max: 0.25, fallback: 0.0)
        guard safeDT > 0.0 else { return next }

        if next.isDestroyed == false && next.isTrialExpired == false {
            next.elapsedSeconds += safeDT
        }

        if next.slowMoRemainingSeconds > 0.0 {
            next.slowMoRemainingSeconds = max(0.0, next.slowMoRemainingSeconds - safeDT)
        }

        if let remaining = next.trialSecondsRemaining {
            let updatedRemaining = max(0.0, finite(remaining, fallback: 0.0) - safeDT)
            next.trialSecondsRemaining = updatedRemaining
        }

        if next.isDestroyed == false {
            next.peakDecibelNorm = max(0.0, next.peakDecibelNorm - (safeDT * 0.42))

            // Non-brittle, compliant materials (slime, wet clay, honeycomb, soap) exhibit subtle elastic stress relaxation.
            if specimen.brittleness < 0.72 {
                let elasticFloor = next.fractureProgress * 0.45
                if next.stressFraction > elasticFloor {
                    let relaxationRate = (0.72 - specimen.brittleness) * 0.16
                    next.stressFraction = max(elasticFloor, next.stressFraction - (safeDT * relaxationRate))
                }
            }
        }

        next.tingleScore = computeTingleScore(state: next, specimen: specimen)
        return next
    }

    // MARK: - ASMR Tingle Score (0...100)

    public static func computeTingleScore(
        state: TactileSessionState,
        specimen: ASMRSpecimen
    ) -> Int {
        let progress = clamped(state.fractureProgress, min: 0.0, max: 1.0)
        let stress = clamped(state.stressFraction, min: 0.0, max: 1.0)
        let hasActivity = progress > 0.001
            || stress > 0.001
            || state.comboCount > 0
            || state.crackCount > 0
            || state.slicesCompleted > 0
            || state.shavingsCurled > 0
            || state.cellsPopped > 0

        guard hasActivity else { return 0 }

        let progressPoints = max(progress, stress * 0.85) * 44.0
        let destroyBonus = state.isDestroyed ? 10.0 : 0.0

        let comboNorm = min(1.0, Double(max(0, state.comboCount)) / 12.0)
        let comboPoints = comboNorm * 22.0

        let cracksCount: Int = Swift.max(0, state.crackCount)
        let slicesWeight: Int = Swift.max(0, state.slicesCompleted) * 2
        let curlsWeight: Int = Swift.max(0, state.shavingsCurled) * 2
        let popsCount: Int = Swift.max(0, state.cellsPopped)
        let eventSumA: Int = cracksCount + slicesWeight
        let eventSumB: Int = curlsWeight + popsCount
        let tactileEvents: Double = Double(eventSumA + eventSumB)
        let richnessNorm = min(1.0, tactileEvents / 14.0)
        let richnessPoints = richnessNorm * 16.0

        let stereoEngagement = min(1.0, abs(clamped(state.lastFingerX, min: -1.0, max: 1.0))) * 3.5
        let peakAudioPoints = clamped(state.peakDecibelNorm, min: 0.0, max: 1.0) * 4.5
        let materialSynergy = specimen.supportedTools.contains(state.activeTool) ? 2.0 : 0.0

        let scoreA: Double = progressPoints + destroyBonus
        let scoreB: Double = comboPoints + richnessPoints
        let scoreC: Double = stereoEngagement + peakAudioPoints + materialSynergy
        let total: Double = scoreA + scoreB + scoreC
        return Swift.min(100, Swift.max(0, Int(total.rounded())))
    }

    // MARK: - Private Normalization

    private static func normalizedState(
        _ state: TactileSessionState,
        for specimen: ASMRSpecimen
    ) -> TactileSessionState {
        var copy = state
        let desiredCells = min(TactileSessionState.maxPoppedMaskCells, max(1, specimen.popCellCount))
        if copy.totalCells != desiredCells || copy.poppedMask.count != desiredCells {
            var resizedMask = Array(copy.poppedMask.prefix(desiredCells))
            if resizedMask.count < desiredCells {
                resizedMask.append(contentsOf: repeatElement(false, count: desiredCells - resizedMask.count))
            }
            copy.totalCells = desiredCells
            copy.poppedMask = resizedMask
            copy.cellsPopped = resizedMask.filter { $0 }.count
        }
        copy.stressFraction = clamped(copy.stressFraction, min: 0.0, max: 1.0)
        copy.fractureProgress = clamped(copy.fractureProgress, min: 0.0, max: 1.0)
        copy.peakDecibelNorm = clamped(copy.peakDecibelNorm, min: 0.0, max: 1.0)
        copy.elapsedSeconds = max(0.0, finite(copy.elapsedSeconds))
        copy.slowMoRemainingSeconds = max(0.0, finite(copy.slowMoRemainingSeconds))
        copy.sliceStrokeAccumulator = max(0.0, finite(copy.sliceStrokeAccumulator))
        copy.carveDistanceAccumulator = max(0.0, finite(copy.carveDistanceAccumulator))
        copy.rollerWaveAccumulator = max(0.0, finite(copy.rollerWaveAccumulator))
        copy.tapDamageAccumulator = max(0.0, finite(copy.tapDamageAccumulator))
        return copy
    }
}
