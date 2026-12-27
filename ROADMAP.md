# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — 192-Iteration Material-Only RSI Roadmap (`v1.00` → `v2.92`)

> **Mission**: Craft the definitive, zero-ad, offline-first 3D tactile ASMR simulator for iPhone and iPad — featuring **34 bespoke physical specimens** (**12 Free** + **22 Optional `\$0.99` Pro** / **`\$4.99` All-Access Vault**), **6 interactive tactile tools** (`捏碎 / 切片 / 刻刀 / 敲裂 / 滚压 / 爆破`), **true 44.1 kHz stereo binaural acoustics** (real-time ITD + ILD + ear-proximity high-shelf panning synced to finger position), and **4 gallery-lit acoustic studio surfaces**.

---

## Governance & Real Xcode 26.3 CI Checkpoint Architecture

Every single iteration (`R001` → `R192`, `MARKETING_VERSION 1.00` → `2.92`, `CURRENT_PROJECT_VERSION 1` → `192`) adheres to **Strict Material-Only RSI (Recursive Self-Improvement)**: zero cosmetic churn, zero speculative metrics, and 4 real remote `macos-15` Xcode 26.3 CI + Multi-Device Simulator Visual Pixel Audits:

| Checkpoint | Target Range | Release Tag & Build | CI / Simulator Verification Gate |
| :--- | :---: | :---: | :--- |
| **Checkpoint CI #1** | `R001–R032` | `v1.32` (Build `32`) | Full 4-target build (`NieNieEverything`, `NieNieWidget`, `NieNieTests`, `NieNieUITests`), Swift 6 strict concurrency `0` warnings, iPhone 16 Pro & iPad Pro 13" M4 UI suite + **Real Simulator Pixel Audit #1** |
| **Checkpoint CI #2** | `R033–R072` | `v1.72` (Build `72`) | 3D Photorealism Overhaul resolving 100% of CI #1 pixel-audit defects, bespoke procedural 34-specimen geometries, translucent fracture propagation + **Real Simulator Pixel Audit #2** |
| **Checkpoint CI #3** | `R073–R112` | `v2.12` (Build `112`) | Binaural ASMR Acoustics 2.0 (ITD/ILD/room-tail DSP verification across all 12 profiles), dual-finger pinch physics, slow-mo shatter camera + **Real Simulator Pixel Audit #3** |
| **Checkpoint CI #4** | `R113–R192` | `v2.92` (Build `192`) | iPad 13" Soundboard 2.0, WidgetKit 2.0, Monograph 2.0, StoreKit 2 hardening, WCAG AA + 1,000-tick fuzz soak, **Real Simulator Pixel Audit #4** + Apple-Signed Release `arm64` `.ipa` (`codesign --verify --deep --strict` + `CA92.1`) |

---

## Mega-Wave 1 (`R001–R032` · `v1.00` → `v1.32` · Build `32`) — Visual Constitution, Core Engines, 34-Specimen Vault & Launch Baseline

### Design Constitution, Haptics & Live Playable Prototype (`R001–R008`)
- **R001 (`v1.01`)**: Ratify 7-section `DESIGN.md` ("Obsidian & Frosted Crystal ASMR Studio") with Dual-Theme tokens (`Studio Obsidian Dark` × `Carrara Atelier Light`), W3C WCAG 2.1 programmatic contrast matrix, and anti-slop bans.
- **R002 (`v1.02`)**: Establish 192-iteration `ROADMAP.md` and Material-Only `EVOLUTION_LOG.md` tracking all 5 mega-waves and 4 CI pixel-audit gates.
- **R003 (`v1.03`)**: Implement Swift 6 strict-concurrency `NieNieTheme.swift` (`Color(nienieHex:alpha:)`, `NieNieThemeMode`, `NieNiePalette`, `NieNieTypography`, `NieNieSpring`).
- **R004 (`v1.04`)**: Build tactile glass chrome primitives (`NieNieGlassCard`, `.nienieGlassCard`, `NieNieGoldPill`, `NieNieHairlineDivider`, `NieNieCategoryBadge`).
- **R005 (`v1.05`)**: Implement complete bilingual Simplified Chinese × English localization architecture (`NieNieLanguage`, `EnvironmentValues.nienieLanguage`, `NieNieL10n` across 12 structured namespaces with short non-truncating HUD labels).
- **R006 (`v1.06`)**: Build pure-UIKit multi-phase `NieNieHapticsEngine.swift` (10 tactile patterns across all 6 tools, foreground + Low Power Mode safety gates, per-event cooldown floors, zero audio-session XPC contention).
- **R007 (`v1.07`)**: Deliver standalone interactive Web Audio live prototype (`NieNie_Live_Preview.html`) featuring real `StereoPannerNode` finger-tracking binaural synthesis across all 12 physical acoustic profiles and 24-band live FFT spectrogram.
- **R008 (`v1.08`)**: Complete interactive 6-tool canvas simulation, falling 3D-shaded shards/curls, full 34-specimen Vault drawer (12 Free + 22 `\$0.99` Pro with 5s live trial), Dual-Theme + ZH/EN switches, and `node --check` JS verification.

### Foundation Models, 34-Specimen Catalog & 6-Tool Fracture Physics (`R009–R016`)
- **R009 (`v1.09`)**: Define Foundation-only `Sendable` core enums (`SpecimenFamily`, `TactileTool`, `AcousticProfile`, `SpecimenGeometryKind`, `StudioEnvironment`, `GraphicsQualityTier`).
- **R010 (`v1.10`)**: Define `ASMRSpecimen`, `TactileSessionState`, `TactileImpulseEvent`, `CompletedCrushRecord`, `NieNieAudioSettings`, `NieNiePreferences`, `NieNieVaultEntitlements`, `NieNieAchievement` (16 milestones), and `< 4 KB` `NieNieWidgetSnapshot`.
- **R011 (`v1.11`)**: Populate `NieNieCatalog.swift` with **12 Free flagship specimens** (Frozen Emerald Grape through Kinetic Sand Brick) and calibrated physical/visual constants.
- **R012 (`v1.12`)**: Populate **22 Premium `\$0.99` Pro specimens** (`com.kzg.nienie.item.<id>`) across all 6 families plus `com.kzg.nienie.vault.all` (`\$4.99`) and continuous Gregorian daily-featured determinism.
- **R013 (`v1.13`)**: Build `TactilePhysicsEngine.swift` pinch-to-shatter (`applyPinchForce`) and Damascus slicing (`applyKnifeSlice`) with finite/clamped guards and slow-mo shatter windowing.
- **R014 (`v1.14`)**: Implement artisan carving curls (`applyCarvingStroke`), brass spoon radial cracks (`applyBrassTap`), walnut roller wave-front sweeps (`applyRollerSweep`), and indexed dome popping (`applyCellPop`).
- **R015 (`v1.15`)**: Implement frame stepping (`stepFrame`: slow-mo decay, elastic relaxation, 5.0s Pro trial countdown) and `computeTingleScore` (`0...100`).
- **R016 (`v1.16`)**: Implement atomic zero-cold-write JSON persistence (`NieNiePersistence.swift`, `500`-record cap, `CA92.1` privacy clean, widget snapshot writer).

### Real-Time Stereo Binaural DSP & Procedural PBR Material Synthesis (`R017–R024`)
- **R017 (`v1.17`)**: Build lock-free 44.1 kHz stereo `BinauralASMREngine` (`AVAudioEngine` + `AVAudioSourceNode`, `os_unfair_lock_trylock` state swap, zero audio-thread allocations, Simulator headless guard, music coexistence).
- **R018 (`v1.18`)**: Implement real binaural spatializer: constant-power ILD panning, sub-millisecond `ITD` delay line (`<= 24` samples), and ear-proximity high-shelf presence boost (`3.5–11 kHz`).
- **R019 (`v1.19`)**: Synthesize all 12 physical `AcousticProfile` models (crystal ice modals, frozen fruit dual-stage frost+juice transient, sugar glass sparkle, wet honeycomb squelch, powdery chalk, flaky crust, soap shear, kinetic sand hiss, crisp botanical knock, Poisson floral foam cloud, membrane bubble pop, porcelain mineral chime).
- **R020 (`v1.20`)**: Add 4 subtle studio room-tone beds, continuous drag-friction synthesis (`updateContinuousFriction`), 24-band `ASMRSpectrumSnapshot`, and deterministic `renderOfflineFrames` CI verifier.
- **R021 (`v1.21`)**: Build `ProceduralASMRTextures.swift` with strict `CGColorSpace.sRGB` diffuse tagging, linear normal/roughness maps, grounded albedos, and bounded `<= 16`-entry LRU cache (`< 42 MB`).
- **R022 (`v1.22`)**: Implement 4 studio surface PBR presets (`midnightSlate`, `kyotoHinoki`, `carraraMarble`, `velvetBooth`) and 3 tool materials (`damascusSteel`, `antiqueBrass`, `oiledWalnut`).
- **R023 (`v1.23`)**: Implement 14 physical specimen surface shaders and dynamic 5-bucket fracture fissure overlay (`crackIntensity` `0...4`) drawing live cracks directly onto 3D geometry.
- **R024 (`v1.24`)**: Build full-bleed SceneKit `NieNieSceneController` with calibrated HDR studio camera, gesture ray-projection (`fingerX`/`fingerY`), 3D shard/curl/frost particle pools, and 3-tier thermal FPS governance.

### StoreKit 2, App Shell, Icon, Metadata & Checkpoint CI #1 (`R025–R032`)
- **R025 (`v1.25`)**: Configure `project.yml` (4 targets, iOS `17.0+`, Universal, Swift 6 strict concurrency), `PrivacyInfo.xcprivacy` (`CA92.1` only), `Info.plist`, minimal entitlements, and `NieNieStoreKit.storekit` (22 × `\$0.99` + 1 × `\$4.99`).
- **R026 (`v1.26`)**: Implement StoreKit 2 `NieNieStoreManager` (product loading, purchase verification, transaction listener, Restore Purchases, entitlement sync, 5s free tactile preview gating).
- **R027 (`v1.27`)**: Build `NieNieViewModel` orchestrating physics, binaural audio, 3D scene impulses, haptics, persistence, achievements, and keyboard shortcuts.
- **R028 (`v1.28`)**: Build full-bleed iPhone HUD + iPad Pro 13" Studio Soundboard (`ContentView` + `NieNieStudioSidebar`), 6-tool dock, live 24-band spectrogram strip, and 34-specimen Vault drawer.
- **R029 (`v1.29`)**: Build Acoustics & Studio Drawer, Settings & Thermal Control sheet, Achievements showcase, `1080×1350` Session Monograph PNG export card, and `NieNieWidget` Daily Specimen widget.
- **R030 (`v1.30`)**: Craft museum-grade `1024×1024` opaque RGB App Icon (`AppIcon-1024.png`, frosted emerald grape + fractured crystal ice cube on `#0E0D10`) and complete bilingual `en-US` / `zh-Hans` App Store metadata & privacy/support pages.
- **R031 (`v1.31`)**: Implement `verify_project.py`, `.github/workflows/ios-ci.yml`, `NieNieTests` deterministic unit suite, and multi-device `NieNieUITests` screenshot capture harness.
- **R032 (`v1.32` · Build `32`)**: **Checkpoint CI #1** — Run real `macos-15` Xcode 26.3 build + iPhone 16 Pro & iPad Pro 13" M4 UI tests, download all real Simulator PNGs, and execute **Visual Pixel Audit #1**.

---

## Mega-Wave 2 (`R033–R072` · `v1.33` → `v1.72` · Build `72`) — 3D Photorealism Overhaul, Bespoke 34-Specimen Geometry & Dynamic Tool Choreography

- **R033–R040 (`v1.33–v1.40`)**: Remediate 100% of Checkpoint CI #1 Simulator visual findings — HDR exposure offset tuning, specular glare suppression, studio backdrop contrast calibration, and `112pt` top scrim legibility across all 4 studios × 2 themes.
- **R041–R052 (`v1.41–v1.52`)**: Upgrade all 34 `SpecimenGeometryKind` meshes to bespoke multi-part procedural SceneKit geometry (frosted grape translucent bloom + woody stem, layered honeycomb hex cavity, sculpted hawthorn bamboo skewer, blistered baguette score marks, 16-dome bubble sheet, hollow eggshell celadon bowl, faceted rose quartz cluster, engraved crimson wax seal, porous dry Oasis brick).
- **R053–R062 (`v1.53–v1.62`)**: Animate physical 3D tools directly in the viewport (Damascus knife bevel reflection & slice plane, curling soap ribbons with real spiral mesh extrusion, swinging antique brass spoon contact shadow, rotating oiled walnut roller with contact indentation, glowing pinch pressure ring).
- **R063–R071 (`v1.63–v1.71`)**: Sub-surface frost dust scatter, juicy frozen fruit inner-pulp reveal on cleave, persistent studio slab crumb/shard accumulation with clean sweep-away on Respawn, and zero-truncation bilingual HUD polish.
- **R072 (`v1.72` · Build `72`)**: **Checkpoint CI #2** — Remote Xcode 26.3 CI + expanded unit/UI suite + **Real Multi-Device Simulator Pixel Audit #2**.

---

## Mega-Wave 3 (`R073–R112` · `v1.73` → `v2.12` · Build `112`) — Binaural ASMR Acoustics 2.0, Multi-Touch Physics & Slow-Mo Shatter Cinematography

- **R073–R084 (`v1.73–v1.84`)**: Binaural Acoustics 2.0 — refined HRTF-inspired pinna high-shelf curve (`3.5–12 kHz`), wetness-modulated sticky resonance for honeycomb/frozen fruit/wet clay, multi-tap micro-delay early reflections bespoke to each of the 4 studio surfaces (Slate / Hinoki / Carrara / Velvet Booth).
- **R085–R094 (`v1.85–v1.94`)**: Continuous velocity-coupled micro-grain friction DSP for slow vs fast knife strokes, feathered soap curls, and kinetic sand compression cascades; deterministic spectral-centroid & stereo-separation unit verification tests.
- **R095–R104 (`v1.95–v2.04`)**: Multi-touch pinch gesture physics (true two-finger inward squeeze + single-finger press fallback for accessibility), localized tap-coordinate crack origin on specimen mesh, and dynamic `0.25x` Slow-Mo Shatter orbital camera + subtle depth-of-field rack focus.
- **R105–R111 (`v2.05–v2.11`)**: Live 24-band Stereo L/R split spectrogram mode, headphone-optimized Ear-Proximity preset curves (`Close-Mic Whisper`, `Gallery Natural`, `Sleep Soft`), and audio route-change resilience hardening.
- **R112 (`v2.12` · Build `112`)**: **Checkpoint CI #3** — Remote Xcode 26.3 CI + acoustics/physics regression matrix + **Real Multi-Device Simulator Pixel Audit #3**.

---

## Mega-Wave 4 (`R113–R152` · `v2.13` → `v2.52` · Build `152`) — iPad Pro 13" Soundboard 2.0, WidgetKit 2.0, Monograph 2.0 & Sensory Routines

- **R113–R124 (`v2.13–v2.24`)**: iPad Pro 13" M4 Studio Soundboard 2.0 — live 2D stereo panning radar pad, multi-specimen studio playlist tray (chain 3–5 specimens back-to-back for uninterrupted bedtime ASMR), and full hardware keyboard ritual bindings (`Space`, `1–6`, `⌘1–4`, `⌘V`, `⌘M`, `⌘S`, `↑/↓`).
- **R125–R134 (`v2.25–v2.34`)**: WidgetKit 2.0 — Home Screen `.systemSmall`, `.systemMedium`, `.systemLarge` Daily Featured Specimen widgets + Lock Screen `.accessoryCircular`, `.accessoryRectangular`, `.accessoryInline` Tingle Streak & Vault Progress gauges with `nienie://specimen/<id>` deep links (`< 12 MB`, strict `Widget/` + `Shared/` isolation).
- **R135–R144 (`v2.35–v2.44`)**: Publication-Grade Session Monograph 2.0 — `1080×1350` CoreGraphics PNG export embedding the 24-band Acoustic Frequency Signature plot, Stereo Panning Heatmap, Specimen Physical Profile radar (Hardness × Brittleness × Wetness × Tingle), and 1-tap Markdown journal share.
- **R145–R152 (`v2.45–v2.52`)**: 16-Milestone Achievement Vault visual medallions, favorite specimen pinning, and 3 curated zero-talking ASMR sensory routines (*Sub-Zero Frost Trio*, *Kyoto Soap & Sand Calm*, *Pâtisserie Sugar Crack*).

---

## Mega-Wave 5 (`R153–R192` · `v2.53` → `v2.92` · Build `192`) — StoreKit 2 Hardening, Red-Team WCAG/Thermal Soak & App Store Sign-Off

- **R153–R164 (`v2.53–v2.64`)**: StoreKit 2 edge-case hardening (interrupted purchases, Ask-to-Buy pending state, family sharing sync, offline cached entitlement continuity, clean 5s trial expiry sheet with instant switch back to any of the 12 Free specimens).
- **R165–R174 (`v2.65–v2.74`)**: Red-Team Automated Audits — programmatic W3C WCAG 2.1 contrast unit tests across all `NieNiePalette` token pairs, 1,000-tick multi-specimen/6-tool physics soak tests, extreme NaN/Inf/negative-dt fuzzing, and LRU memory ceiling assertions (`< 42 MB`, `<= 16` texture sets).
- **R175–R184 (`v2.75–v2.84`)**: Accessibility & Localization polish — VoiceOver descriptive tactile announcements, Reduce Motion spring softening, Dynamic Type audit across `375pt` SE to iPad Pro 13", and bilingual metadata / legal page finalization.
- **R185–R191 (`v2.85–v2.91`)**: Bump `MARKETING_VERSION: "2.92"` (`CURRENT_PROJECT_VERSION: "192"`), synchronize `NieNie_Live_Preview.html` to `v2.92` parity, complete bilingual release notes & review guide, and run `verify_project.py` full gate (`0` defects).
- **R192 (`v2.92` · Build `192`)**: **Final Checkpoint CI #4 & Release Sign-Off** — Full `macos-15` Xcode 26.3 CI green run, **Real Multi-Device Simulator Pixel Audit #4** (`0` truncation/overlap/contrast defects), Apple-Signed Release `arm64` `.ipa` (`codesign --verify --deep --strict` + `CA92.1` privacy audit verified), ready for explicit owner approval before TestFlight/App Store upload.
