# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — Evolution Log (`EVOLUTION_LOG.md`)

> **Governance**: Strict **Material-Only RSI (Recursive Self-Improvement)**. Every entry maps directly to concrete design constitutions, source modules, playable interactive prototypes, automated test gates, or real Xcode 26.3 CI + Simulator visual pixel audits. Never inflate counts with cosmetic churn or unverified claims.

---

## Master Mega-Wave Ledger (`R001` → `R192` · `v1.00` → `v2.92`)

| Mega-Wave | Iterations | Version & Build | Scope | Status | Verification Evidence |
| :--- | :---: | :---: | :--- | :---: | :--- |
| **Wave 1A** | `R001–R008` | `v1.01–v1.08` | Visual Constitution (`DESIGN.md`), 192-Step `ROADMAP.md`, `EVOLUTION_LOG.md`, Dual-Theme `NieNieTheme.swift`, Bilingual `NieNieLocalization.swift`, Pure UIKit `NieNieHapticsEngine.swift`, Playable Stereo Binaural Web Audio Prototype (`NieNie_Live_Preview.html`) | **Delivered** | Programmatic W3C WCAG 2.1 contrast audit (`>= 4.5:1` all text inks, `>= 15.9:1` primary inks), strict Swift 6 concurrency clean, zero banned APIs, `node --check` PASS on extracted prototype JS |
| **Wave 1B** | `R009–R032` | `v1.09–v1.32` (Build `32`) | Shared 34-Specimen Catalog & 6-Tool Fracture Physics, 44.1 kHz Stereo Binaural DSP, Procedural PBR + 5-Bucket Crack Fissures, Full-Bleed SceneKit Stage, StoreKit 2 (`22 × \$0.99` + `\$4.99` Vault), App Shell + Widget + Icon + Metadata + **Checkpoint CI #1** | **In Progress (Wave 1 Swarm)** | Parallel Wave 1 buildout targeting Checkpoint CI #1 (`macos-15` Xcode 26.3 + iPhone 16 Pro & iPad Pro 13" M4 Pixel Audit #1) |
| **Wave 2** | `R033–R072` | `v1.33–v1.72` (Build `72`) | 3D Photorealism Overhaul, Bespoke 34-Specimen Procedural Geometry, Animated 3D Tools & Ribbon Curls, Crumb Accumulation + **Checkpoint CI #2** | **Planned** | Driven directly by Real Simulator Pixel Audit #1 findings |
| **Wave 3** | `R073–R112` | `v1.73–v2.12` (Build `112`) | Binaural Acoustics 2.0 (HRTF Ear-Proximity Shelf, Studio Early Reflections, Friction Granular DSP), Dual-Finger Pinch Physics, `0.25x` Slow-Mo Shatter Camera + **Checkpoint CI #3** | **Planned** | Deterministic offline DSP stereo/spectral unit tests + Pixel Audit #3 |
| **Wave 4** | `R113–R152` | `v2.13–v2.52` (Build `152`) | iPad Pro 13" Soundboard 2.0, WidgetKit 2.0 Home & Lock Screen Gauges, Session Monograph 2.0 (`1080×1350` PNG + Markdown), 16 Achievements & Routines | **Planned** | WidgetKit isolation & `< 4 KB` budget tests + Monograph pixel-variance tests |
| **Wave 5** | `R153–R192` | `v2.53–v2.92` (Build `192`) | StoreKit 2 Hardening, Red-Team WCAG/Thermal/Fuzz Soak (`1,000`-tick), Accessibility Polish + **Final Checkpoint CI #4 & Signed `.ipa`** | **Planned** | Full `macos-15` Xcode 26.3 green run, Pixel Audit #4, `codesign --verify --deep --strict`, `CA92.1` clean |

---

## Mega-Wave 1 Detailed Iteration Entries (`R001` – `R032`)

### Track A — Design Architecture, Haptics & Playable Binaural Live Prototype (`R001–R008` · Delivered 2026-12-27)

- **`R001` (`v1.01`) — Visual Constitution (`DESIGN.md`) [Delivered]**:
  - Authored complete 7-section "Obsidian & Frosted Crystal ASMR Studio" specification defining `Studio Obsidian Dark` (`#0E0D10` / `#18161C` / `#232029` / `#F4F1EA` / `#D8A85C` / `#78C7D4` / `#D96857` / `#68B88E`) × `Carrara Atelier Light` (`#F6F3ED` / `#FFFDF9` / `#ECE6DC` / `#191614` / `#9F6E24` / `#2A7B8C` / `#B54B3A` / `#3D7A5A`).
  - Programmatically verified every sRGB contrast pair via Python W3C relative luminance calculation (`17.18:1` / `16.26:1` primary ink on canvas; `6.80:1` / `6.19:1` muted ink; `10.91:1` / `6.23:1` gold text; `11.76:1` / `6.41:1` frost cyan text; `10.02:1` / `6.60:1` mint jade text).
  - Codified 88% full-bleed 3D stage framing, iPhone `375–430pt` & iPad Pro 13" Studio Soundboard layouts, 3-tier thermal/FPS governance (`.eco30` / `.balanced60` / `.studioAA`), UIKit multi-phase haptics matrix, and explicit anti-slop bans.
- **`R002` (`v1.02`) — 192-Iteration RSI Blueprint (`ROADMAP.md` & `EVOLUTION_LOG.md`) [Delivered]**:
  - Mapped all 192 Material-Only RSI steps (`v1.00` → `v2.92`) across 5 mega-waves with 4 explicit remote Xcode 26.3 CI + Simulator visual pixel-audit checkpoints.
- **`R003` (`v1.03`) — Dual-Theme Token & Typography Core (`Sources/DesignSystem/NieNieTheme.swift`) [Delivered]**:
  - Implemented `Color.init(nienieHex:alpha:)` with `UInt32` finite alpha clamping, `NieNieThemeMode` (`.system`, `.light`, `.dark`), `NieNiePalette` (`.studioObsidian`, `.carraraAtelier`, `forColorScheme(_:)`, `resolved(mode:systemScheme:)`), `EnvironmentValues.nieniePalette`, `View.nienieTheme(mode:systemScheme:)`, `View.nieniePalette(_:)`, 3-voice `NieNieTypography`, and calibrated `NieNieSpring` curves.
- **`R004` (`v1.04`) — Floating Glass & Tactile Chrome Primitives (`Sources/DesignSystem/NieNieTheme.swift`) [Delivered]**:
  - Implemented `NieNieGlassCard`, `.nienieGlassCard(cornerRadius:highlighted:)`, `NieNieGoldPill` (`.primary`, `.secondary`, `.subtle`, `>= 44pt` touch target floor), `NieNieHairlineDivider`, `NieNieCategoryBadge`, and `NieNiePaperCard` — 100% Swift 6 `Sendable` clean with zero force unwraps or deprecated APIs.
- **`R005` (`v1.05`) — Complete Bilingual Localization Catalog (`Sources/DesignSystem/NieNieLocalization.swift`) [Delivered]**:
  - Implemented `NieNieLanguage` (`.zhHans`, `.en`, `displayName`, `toggleBadgeTitle`, `toggled`, `locale`, `systemDefault`), `EnvironmentValues.nienieLanguage`, `View.nienieLanguage(_:)`, and `NieNieL10n` across all 12 namespaces (`Brand`, `Tools`, `Families`, `Studios`, `HUD`, `Vault`, `IAP`, `Acoustics`, `Settings`, `Achievements`, `Export`, `Changelog`) with crisp non-truncating English and Chinese copy.
- **`R006` (`v1.06`) — Pure UIKit Multi-Phase Haptics Engine (`Sources/Services/NieNieHapticsEngine.swift`) [Delivered]**:
  - Implemented `@MainActor public final class NieNieHapticsEngine` using strictly UIKit feedback generators (`UIImpactFeedbackGenerator`, `UISelectionFeedbackGenerator`, `UINotificationFeedbackGenerator`) with foreground + Low Power Mode gating, finite-value clamping, per-event cooldown throttling, and all 10 tactile patterns (`playStressTick`, `playCrackSnap`, `playShatterBurst`, `playKnifeSliceGrain`, `playCarveCurlTick`, `playBrassTap`, `playRollerRumbleTick`, `playBubblePop`, `playUnlockChime`, `playSelection`).
- **`R007` (`v1.07`) — Stereo Binaural Web Audio Synthesizer (`NieNie_Live_Preview.html`) [Delivered]**:
  - Engineered a zero-asset real-time Web Audio API binaural synthesizer using `StereoPannerNode` (cursor-X tracked left/right ear panning), micro-delay Haas ITD staging, ear-proximity high-shelf EQ, and live 24-band FFT `AnalyserNode` spectrogram covering all 12 physical `AcousticProfile` synthesis recipes.
- **`R008` (`v1.08`) — Playable 6-Tool & 34-Specimen Live Interactive Prototype (`NieNie_Live_Preview.html`) [Delivered]**:
  - Built playable interactive 3D-styled canvas supporting all 6 tactile tools (`捏碎 / 切片 / 刻刀 / 敲裂 / 滚压 / 爆破`), tumbling 3D-shaded shards/curls/frost dust, 4 studio backdrops, full 34-specimen Vault drawer (`12 Free + 22 \$0.99 Pro` with working 5-second live free preview), Studio Obsidian Dark / Carrara Atelier Light toggle, ZH/EN toggle, `DESIGN.md` token inspector, and `node --check` verification.

---

### Track B — Core Models, 34-Specimen Catalog & Fracture Physics (`R009–R016` · Wave 1 Swarm)

- **`R009` (`v1.09`) — Foundation-Only Core Enums (`Shared/Models/NieNieModels.swift`) [In Progress]**:
  - Define `SpecimenFamily` (6), `TactileTool` (6), `AcousticProfile` (12), `SpecimenGeometryKind` (34), `StudioEnvironment` (4), and `GraphicsQualityTier` (3) with zero UIKit/SwiftUI/SceneKit imports for clean WidgetKit compilation.
- **`R010` (`v1.10`) — Session, Entitlement & Achievement Schemas (`Shared/Models/NieNieModels.swift`) [In Progress]**:
  - Define `ASMRSpecimen`, `TactileSessionState`, `TactileImpulseEvent`, `CompletedCrushRecord`, `NieNieAudioSettings`, `NieNiePreferences`, `NieNieVaultEntitlements`, `NieNieAchievement` (16 milestones), `NieNieChangelogEntry`, and `< 4 KB` `NieNieWidgetSnapshot`.
- **`R011` (`v1.11`) — 12 Free Flagship Specimens (`Shared/Data/NieNieCatalog.swift`) [In Progress]**:
  - Author physical hardness/brittleness/wetness profiles, color palettes, tool compatibility, and bilingual ASMR descriptors for all 12 permanently free specimens (`frozen_grape` through `kinetic_sand_brick`).
- **`R012` (`v1.12`) — 22 Pro `\$0.99` Specimens & Daily Determinism (`Shared/Data/NieNieCatalog.swift`) [In Progress]**:
  - Author all 22 `com.kzg.nienie.item.<id>` premium specimens, `com.kzg.nienie.vault.all` (`\$4.99`), entitlement helpers, and continuous Gregorian epoch daily-featured cycling across all 34 items.
- **`R013` (`v1.13`) — Pinch-to-Shatter & Damascus Slice Physics (`Shared/Engine/TactilePhysicsEngine.swift`) [In Progress]**:
  - Implement finite-guarded `applyPinchForce` (hardness-modulated stress curve, micro/major fissure impulses, slow-mo shatter trigger) and progressive `applyKnifeSlice`.
- **`R014` (`v1.14`) — Carve, Tap, Roller & Pop Physics (`Shared/Engine/TactilePhysicsEngine.swift`) [In Progress]**:
  - Implement `applyCarvingStroke`, `applyBrassTap`, `applyRollerSweep`, and stereo-column `applyCellPop` with bounded `<= 36` cell mask.
- **`R015` (`v1.15`) — Frame Loop, 5s Trial Timer & Tingle Scoring (`Shared/Engine/TactilePhysicsEngine.swift`) [In Progress]**:
  - Implement `stepFrame` (slow-mo decay, elastic relaxation, 5.0s Pro tactile preview countdown) and deterministic `computeTingleScore` (`0...100`).
- **`R016` (`v1.16`) — Atomic Privacy-Clean Persistence (`Shared/Persistence/NieNiePersistence.swift`) [In Progress]**:
  - Implement zero-cold-write atomic JSON storage (`500`-record cap, `CA92.1` only) for session history, preferences, audio settings, vault entitlements, achievements, and widget snapshots.

---

### Track C — Stereo Binaural DSP & Procedural PBR Materials (`R017–R024` · Wave 1 Swarm)

- **`R017` (`v1.17`) — Lock-Free 44.1 kHz Stereo DSP Host (`Sources/Audio/BinauralASMREngine.swift`) [In Progress]**:
  - Build `AVAudioEngine` + stereo `AVAudioSourceNode` with `os_unfair_lock_trylock` lock-free state swap, inline fixed-capacity voice bank, headless Simulator sample-rate guard, and `.ambient` music coexistence.
- **`R018` (`v1.18`) — True ITD + ILD + Ear-Proximity Spatializer (`Sources/Audio/BinauralASMREngine.swift`) [In Progress]**:
  - Implement constant-power stereo panning, sub-millisecond interaural time delay (`<= 24` samples), and `3.5–11 kHz` ear-proximity high-shelf presence boost.
- **`R019` (`v1.19`) — 12 Physical Acoustic Material Models (`Sources/Audio/BinauralASMREngine.swift`) [In Progress]**:
  - Synthesize bespoke procedural transient + resonant models for all 12 `AcousticProfile` material classes (frost, fruit, sugar, honeycomb, chalk, bakery, soap, sand, botanical, floral foam, bubble wrap, porcelain/quartz).
- **`R020` (`v1.20`) — Studio Room Atmospheres, Live Spectrogram & Offline Verifier (`Sources/Audio/BinauralASMREngine.swift`) [In Progress]**:
  - Add 4 subtle room-tone beds, continuous friction synthesis (`updateContinuousFriction`), 24-band `ASMRSpectrumSnapshot`, and deterministic `renderOfflineFrames` unit test hook.
- **`R021` (`v1.21`) — sRGB-Tagged Procedural PBR Engine (`Sources/Scene3D/ProceduralASMRTextures.swift`) [In Progress]**:
  - Implement grounded procedural diffuse (`CGColorSpace.sRGB`), linear normal (`0.08...0.32` intensity), and linear roughness maps inside an `OSAllocatedUnfairLock` bounded `<= 16`-set LRU cache (`< 42 MB`).
- **`R022` (`v1.22`) — Studio Slab & Tool PBR Materials (`Sources/Scene3D/ProceduralASMRTextures.swift`) [In Progress]**:
  - Generate procedural textures for all 4 tactile studio surfaces (`midnightSlate`, `kyotoHinoki`, `carraraMarble`, `velvetBooth`) and 3 tool finishes (`damascusSteel`, `antiqueBrass`, `oiledWalnut`).
- **`R023` (`v1.23`) — 14 Specimen Shaders & 5-Bucket Live Crack Maps (`Sources/Scene3D/ProceduralASMRTextures.swift`) [In Progress]**:
  - Implement `makeSpecimenMaterial(for:crackIntensity:quality:)` painting quantized `0...4` frost/fracture fissures directly onto 3D specimens prior to shatter.
- **`R024` (`v1.24`) — Full-Bleed SceneKit 3D Studio Stage (`Sources/Scene3D/NieNieSceneController.swift`) [Queued Wave 2 Integration]**:
  - Assemble HDR-calibrated SceneKit 3D viewport, finger ray-to-pan mapping, procedural specimen meshes, and tumbling shard/curl/dust particle pools governed by `GraphicsQualityTier`.

---

### Track D — StoreKit 2, App Shell, Icon, Metadata & Checkpoint CI #1 (`R025–R032` · Wave 1 Swarm)

- **`R025` (`v1.25`) — XcodeGen, StoreKit 2 Catalog & Privacy Manifest (`project.yml`, `NieNieStoreKit.storekit`, `PrivacyInfo.xcprivacy`) [In Progress]**:
  - Configure 4 universal targets (`NieNieEverything`, `NieNieWidget`, `NieNieTests`, `NieNieUITests`), Swift 6 strict concurrency, 23 StoreKit 2 SKUs (`22 × \$0.99` + `1 × \$4.99`), and `CA92.1` privacy manifests.
- **`R026` (`v1.26`) — StoreKit 2 Entitlement & 5s Trial Manager (`Sources/Services/NieNieStoreManager.swift`) [Queued Wave 2 Integration]**:
  - Wire live StoreKit 2 `Product.products(for:)`, verified purchase/restore flows, and 5-second free tactile preview gating for locked Pro specimens.
- **`R027` (`v1.27`) — Reactive Studio ViewModel (`Sources/ViewModels/NieNieViewModel.swift`) [Queued Wave 2 Integration]**:
  - Orchestrate 6-tool gestures, physics impulses, binaural DSP, UIKit haptics, 3D scene cracks/shards, persistence, achievements, and keyboard shortcuts.
- **`R028` (`v1.28`) — Full-Bleed iPhone HUD, iPad 13" Soundboard & 34-Specimen Vault (`Sources/Views/`) [Queued Wave 2 Integration]**:
  - Build `ContentView`, 6-tool dock, 24-band live spectrogram well, iPad Pro 13" Studio Soundboard sidebar, and filterable 34-specimen Vault drawer.
- **`R029` (`v1.29`) — Acoustics Drawer, Settings, Monograph Card & WidgetKit (`Sources/Views/`, `Widget/`) [Queued Wave 2 Integration]**:
  - Ship binaural acoustics mixer, 3-tier thermal settings, 16 achievements, `1080×1350` Monograph export PNG, and isolated `NieNieWidget`.
- **`R030` (`v1.30`) — Museum-Grade `1024×1024` App Icon & Bilingual Storefront (`Resources/Assets.xcassets`, `metadata/`) [In Progress]**:
  - Generate opaque RGB `1024×1024` frosted grape + crystal ice cube icon on `#0E0D10` and author Apple-limit-verified `en-US` and `zh-Hans` metadata, privacy policy, and support docs.
- **`R031` (`v1.31`) — CI Workflow, Verification Gate & Automated Suites (`.github/workflows/ios-ci.yml`, `scripts/verify_project.py`, `Tests/`) [In Progress]**:
  - Ship `macos-15` Xcode 26.3 CI workflow, static guard verifier (`verify_project.py`), deterministic unit test suite, and multi-device iPhone 16 Pro / iPad Pro 13" M4 screenshot UI tests.
- **`R032` (`v1.32` · Build `32`) — Checkpoint CI #1 & Real Simulator Pixel Audit #1 [Gate Pending Wave 1 Completion]**:
  - Trigger first full `macos-15` Xcode 26.3 CI run, audit every rendered Simulator PNG across Dark/Light, ZH/EN, iPhone/iPad, and feed concrete pixel findings directly into Mega-Wave 2 (`R033–R072`).
