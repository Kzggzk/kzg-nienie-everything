# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — 192-Iteration Material-Only RSI Roadmap (`v1.00` → `v2.92`)

> **Mission**: Craft the definitive, zero-ad, offline-first 3D tactile ASMR simulator for iPhone and iPad — featuring **34 bespoke physical specimens** (**12 Free** + **22 Optional `\$0.99` Pro** / **`\$4.99` All-Access Vault**), **6 interactive tactile tools** (`捏碎 / 切片 / 刻刀 / 敲裂 / 滚压 / 爆破`), **true 44.1 kHz stereo binaural acoustics** (real-time ITD + ILD + ear-proximity high-shelf panning + 4 acoustic EQ studio modes synced to finger position), and **4 gallery-lit acoustic studio surfaces**.

---

## Governance & Real Xcode 26.3 CI Checkpoint Architecture

Every single iteration (`R001` → `R192`, `MARKETING_VERSION 1.00` → `2.92`, `CURRENT_PROJECT_VERSION 1` → `192`) adheres to **Strict Material-Only RSI (Recursive Self-Improvement)**: zero cosmetic churn, zero speculative metrics, and 4 real remote `macos-15` Xcode 26.3 CI + Multi-Device Simulator Visual Pixel Audits:

| Checkpoint | Target Range | Release Tag & Build | Status | CI / Simulator Verification Gate |
| :--- | :---: | :---: | :---: | :--- |
| **Checkpoint CI #1** | `R001–R032` | `v1.32` (Build `32`) | **PASSED (Run `52147140592`)** | Full 4-target build (`NieNieEverything`, `NieNieWidget`, `NieNieTests`, `NieNieUITests`), **`175/175` tests PASS** (`161` unit + `7` iPhone 16 Pro UI + `7` iPad Pro 13" M4 UI), **`28` real Simulator PNGs** audited in **Pixel Audit #1** (surfaced 5 pixel/layout defects + 1 Swift 6 StoreKit warning) |
| **Checkpoint CI #2** | `R033–R092` | `v1.92` (Build `92`) | **Ready for CI #2** | 100% remediation of CI #1 pixel & compiler findings: pulled-back studio macro camera, filmic HDR + grounded PBR overhauls across 14 styles & 4 studios, faceted polyhedral inner-flesh shatter shards, 4-mode `BinauralEQPreset`, Endless Combo Flow, live bilingual Vault search, content-hugging iPad Soundboard, `0` Swift 6 warnings, **`211` deterministic XCTests** (`161` baseline + `50` new Wave 3 tests) + **`8` UI tests (`32` real Simulator PNGs)** + **Pixel Audit #2** |
| **Checkpoint CI #3** | `R093–R142` | `v2.42` (Build `142`) | **Planned** | Dual-finger pinch physics, localized tap-coordinate crack origin, slow-mo orbital rack-focus camera, studio playlist tray, WidgetKit 2.0 Lock Screen gauges, Session Monograph 2.0 radar plots + **Real Simulator Pixel Audit #3** |
| **Checkpoint CI #4** | `R143–R192` | `v2.92` (Build `192`) | **Planned** | StoreKit 2 edge-case hardening, Red-Team WCAG AA + 1,000-tick fuzz soak, VoiceOver/Reduce Motion polish, **Real Simulator Pixel Audit #4** + Apple-Signed Release `arm64` `.ipa` (`codesign --verify --deep --strict` + `CA92.1`) |

---

## Mega-Wave 1 (`R001–R032` · `v1.00` → `v1.32` · Build `32`) — DELIVERED & CI #1 VERIFIED (`Run 52147140592`)

### Design Constitution, Haptics & Live Playable Prototype (`R001–R008`)
- **R001 (`v1.01`)**: Ratified 7-section `DESIGN.md` ("Obsidian & Frosted Crystal ASMR Studio") with Dual-Theme tokens (`Studio Obsidian Dark` × `Carrara Atelier Light`), W3C WCAG 2.1 programmatic contrast matrix, and anti-slop bans.
- **R002 (`v1.02`)**: Established 192-iteration `ROADMAP.md` and Material-Only `EVOLUTION_LOG.md` tracking all mega-waves and 4 CI pixel-audit gates.
- **R003 (`v1.03`)**: Implemented Swift 6 strict-concurrency `NieNieTheme.swift` (`Color(nienieHex:alpha:)`, `NieNieThemeMode`, `NieNiePalette`, `NieNieTypography`, `NieNieSpring`).
- **R004 (`v1.04`)**: Built tactile glass chrome primitives (`NieNieGlassCard`, `.nienieGlassCard`, `NieNieGoldPill`, `NieNieHairlineDivider`, `NieNieCategoryBadge`).
- **R005 (`v1.05`)**: Implemented complete bilingual Simplified Chinese × English localization architecture (`NieNieLanguage`, `EnvironmentValues.nienieLanguage`, `NieNieL10n` across 12 structured namespaces).
- **R006 (`v1.06`)**: Built pure-UIKit multi-phase `NieNieHapticsEngine.swift` (10 tactile patterns across all 6 tools, foreground + Low Power Mode safety gates, per-event cooldown floors, zero audio-session XPC contention).
- **R007 (`v1.07`)**: Delivered standalone interactive Web Audio live prototype (`NieNie_Live_Preview.html`) featuring real `StereoPannerNode` finger-tracking binaural synthesis across all 12 physical acoustic profiles and 24-band live FFT spectrogram.
- **R008 (`v1.08`)**: Completed interactive 6-tool canvas simulation, falling 3D-shaded shards/curls, full 34-specimen Vault drawer (12 Free + 22 `\$0.99` Pro with 5s live trial), Dual-Theme + ZH/EN switches, and `node --check` JS verification.

### Foundation Models, 34-Specimen Catalog & 6-Tool Fracture Physics (`R009–R016`)
- **R009 (`v1.09`)**: Defined Foundation-only `Sendable` core enums (`SpecimenFamily`, `TactileTool`, `AcousticProfile`, `SpecimenGeometryKind`, `StudioEnvironment`, `GraphicsQualityTier`).
- **R010 (`v1.10`)**: Defined `ASMRSpecimen`, `TactileSessionState`, `TactileImpulseEvent`, `CompletedCrushRecord`, `NieNieAudioSettings`, `NieNiePreferences`, `NieNieVaultEntitlements`, `NieNieAchievement` (16 milestones), and `< 4 KB` `NieNieWidgetSnapshot`.
- **R011 (`v1.11`)**: Populated `NieNieCatalog.swift` with **12 Free flagship specimens** (`frozen_grape` through `kinetic_sand_brick`) and calibrated physical/visual constants.
- **R012 (`v1.12`)**: Populated **22 Premium `\$0.99` Pro specimens** (`com.kzg.nienie.item.<id>`) across all 6 families plus `com.kzg.nienie.vault.all` (`\$4.99`) and continuous Gregorian daily-featured determinism.
- **R013 (`v1.13`)**: Built `TactilePhysicsEngine.swift` pinch-to-shatter (`applyPinchForce`) and Damascus slicing (`applyKnifeSlice`) with finite/clamped guards and slow-mo shatter windowing.
- **R014 (`v1.14`)**: Implemented artisan carving curls (`applyCarvingStroke`), brass spoon radial cracks (`applyBrassTap`), walnut roller wave-front sweeps (`applyRollerSweep`), and indexed dome popping (`applyCellPop`).
- **R015 (`v1.15`)**: Implemented frame stepping (`stepFrame`: slow-mo decay, elastic relaxation, 5.0s Pro trial countdown) and `computeTingleScore` (`0...100`).
- **R016 (`v1.16`)**: Implemented atomic zero-cold-write JSON persistence (`NieNiePersistence.swift`, `500`-record cap, `CA92.1` privacy clean, widget snapshot writer).

### Real-Time Stereo Binaural DSP & Procedural PBR Material Synthesis (`R017–R024`)
- **R017 (`v1.17`)**: Built lock-free 44.1 kHz stereo `BinauralASMREngine` (`AVAudioEngine` + `AVAudioSourceNode`, `os_unfair_lock_trylock` state swap, zero audio-thread allocations, Simulator headless guard, music coexistence).
- **R018 (`v1.18`)**: Implemented real binaural spatializer: constant-power ILD panning, sub-millisecond `ITD` delay line (`<= 24` samples), and ear-proximity high-shelf presence boost (`3.5–11 kHz`).
- **R019 (`v1.19`)**: Synthesized all 12 physical `AcousticProfile` models (crystal ice modals, frozen fruit dual-stage frost+juice transient, sugar glass sparkle, wet honeycomb squelch, powdery chalk, flaky crust, soap shear, kinetic sand hiss, crisp botanical knock, Poisson floral foam cloud, membrane bubble pop, porcelain mineral chime).
- **R020 (`v1.20`)**: Added 4 subtle studio room-tone beds, continuous drag-friction synthesis (`updateContinuousFriction`), 24-band `ASMRSpectrumSnapshot`, and deterministic `renderOfflineFrames` CI verifier.
- **R021 (`v1.21`)**: Built `ProceduralASMRTextures.swift` with strict `CGColorSpace.sRGB` diffuse tagging, linear normal/roughness maps, and bounded `<= 16`-entry LRU cache (`< 42 MB`).
- **R022 (`v1.22`)**: Implemented 4 studio surface PBR presets (`midnightSlate`, `kyotoHinoki`, `carraraMarble`, `velvetBooth`) and 3 tool materials (`damascusSteel`, `antiqueBrass`, `oiledWalnut`).
- **R023 (`v1.23`)**: Implemented 14 physical specimen surface shaders and dynamic 5-bucket fracture fissure overlay (`crackIntensity` `0...4`) drawing live cracks directly onto 3D geometry.
- **R024 (`v1.24`)**: Built full-bleed SceneKit `NieNieSceneController` with HDR studio camera, gesture ray-projection (`fingerX`/`fingerY`), 3D shard/curl/frost particle pools, and 3-tier thermal FPS governance.

### StoreKit 2, App Shell, Icon, Metadata & Checkpoint CI #1 (`R025–R032`)
- **R025 (`v1.25`)**: Configured `project.yml` (4 targets, iOS `17.0+`, Universal, Swift 6 strict concurrency), `PrivacyInfo.xcprivacy` (`CA92.1` only), `Info.plist`, minimal entitlements, and `NieNieStoreKit.storekit` (22 × `\$0.99` + 1 × `\$4.99`).
- **R026 (`v1.26`)**: Implemented StoreKit 2 `NieNieStoreManager` (product loading, purchase verification, transaction listener, Restore Purchases, entitlement sync, 5s free tactile preview gating).
- **R027 (`v1.27`)**: Built `NieNieViewModel` orchestrating physics, binaural audio, 3D scene impulses, haptics, persistence, achievements, and keyboard shortcuts.
- **R028 (`v1.28`)**: Built full-bleed iPhone HUD + iPad Pro 13" Studio Soundboard (`ContentView`), 6-tool dock, live 24-band spectrogram strip, and 34-specimen Vault drawer.
- **R029 (`v1.29`)**: Built Acoustics & Studio Drawer, Settings & Thermal Control sheet, Achievements showcase, `1080×1350` Session Monograph PNG export card, and `NieNieWidget` Daily Specimen widget.
- **R030 (`v1.30`)**: Crafted museum-grade `1024×1024` opaque RGB App Icon (`AppIcon-1024.png`) and complete bilingual `en-US` / `zh-Hans` App Store metadata & privacy/support pages.
- **R031 (`v1.31`)**: Shipped `verify_project.py`, `.github/workflows/ios-ci.yml`, `161`-test `NieNieTests`, and 7-test multi-device `NieNieUITests`.
- **R032 (`v1.32` · Build `32`) — Checkpoint CI #1 PASSED (`Run 52147140592`, Commit `bcbd8762`, `16m37s`)**:
  - **Real CI Outcome**: `175/175` tests PASS (`161/161` `NieNieTests` + `7/7` iPhone 16 Pro UI + `7/7` iPad Pro 13" M4 UI), `0` compiler errors, `28` real Simulator PNGs downloaded (`14` iPhone `1206×2622` + `14` iPad `2064×2752`).
  - **Real Pixel Audit #1 & Compiler Findings Fed Directly Into Wave 3 (`R033–R092`)**:
    1. *Camera zoomed too close* — Frozen Grape, Crystal Ice Cube, Lavender Soap, and Bubble Wrap clipped viewport edges on iPhone.
    2. *Severe white frost / ice / soap / marble blowout & neon-yellow honeycomb clipping* — opaque outer frost coat washed out emerald grape, ice cube looked solid white, Light Mode marble/soap bleached near `#FFFFFF`, honeycomb clipped neon yellow, bubble wrap read as flat white mat.
    3. *Boxy rectangular shatter shards & oversized snow-blob particles* — `iphone_02` shards looked like flat mahjong tiles paired with oversized blurry white spheres.
    4. *Empty iPad Pro 13" sidebar bottom half* — `iPadStudioSidebar` stretched to `maxHeight: .infinity`, leaving an empty dark void in `ipad_01` and `ipad_04`.
    5. *`"Raw Honey..."` top pill ellipsis clipping* — 13-char `shortNameEN` truncated inside the top pill on iPhone 16 Pro (`iphone_04`).
    6. *1 Swift 6 strict-concurrency warning* — `Sources/Services/NieNieStoreManager.swift:67` passing non-`Sendable` `onVerifiedEntitlement` closure to `Task.detached`.

---

## Mega-Wave 2 & 3 Consolidated (`R033–R092` · `v1.33` → `v1.92` · Build `92`) — Photorealism Overhaul, Faceted Fracture, Binaural EQ Studio, Endless Flow & Checkpoint CI #2

### Photorealistic PBR Material & Inner-Flesh Overhaul (`R033–R042` · `v1.33–v1.42`)
- **R033–R036 (`v1.33–v1.36`)**: Grounded all 14 `SpecimenSurfaceStyle` procedural PBR albedos in `ProceduralASMRTextures.swift` — rich jewel-like Shine Muscat emerald (`#2C6E31`–`#3F883B`) with sparse `14–22%` crisp micro-frost stipples; genuine translucent dark-glacier cocktail ice (`#2C5A6E`, `transparency = 0.36`, `roughness = 0.04`, `fresnelExponent = 3.2`, `writesToDepthBuffer = false`); deep roasted golden beeswax (`#A86512`) + burnt-amber wildflower honey (`#5E2906`); saturated Provence lavender marbled soap (`#6B4B96`–`#4E3275`); smoky cool translucent polymer bubble domes (`#3B586E`, `transparency = 0.62`).
- **R037–R039 (`v1.37–v1.39`)**: Re-calibrated all 4 studio surface PBR slabs — sculptural warm-cool Carrara marble (`#C4C0B8` with `#7C7872` / `#5F5C58` organic grey mineral veining, zero `#FFFFFF` blowout), grounded warm Kyoto Hinoki cypress (`#9A7048`–`#7B5432`, zero neon-yellow glare), honed charcoal Midnight Slate (`#1C1E23`), and plush matte charcoal-plum Velvet Booth (`#1B1820`).
- **R040–R042 (`v1.40–v1.42`)**: Upgraded Voronoi fracture fissures (`crackBucket 1...4`) to dual-tone dark shadow + crisp specular bevel veins, and introduced `ProceduralASMRTextures.makeSpecimenInnerMaterial(for:quality:)` revealing realistic wet juicy/crystalline interiors on fractured shards within the strict `<= 16`-entry / `< 42 MB` LRU ceiling.

### 3D SceneKit Framing, Filmic HDR, Faceted Polyhedral Shards & Tool Rigging (`R043–R054` · `v1.43–v1.54`)
- **R043–R045 (`v1.43–v1.45`)**: Pulled default studio macro camera back to `distance = 2.65` (iPhone) / `2.75` (`pitch = 33°`, `fieldOfView = 38°`) and normalized hero bounding widths to `0.62–0.85` world units so specimen + 3D tool + tray bevel + Satisfaction Jar sit in an unclipped gallery composition.
- **R046–R048 (`v1.46–v1.48`)**: Calibrated filmic HDR exposure (`exposureOffset = -0.35` Dark / `-0.42` Light, `bloomIntensity = 0.05`, `bloomThreshold = 1.45`), lowered `lightingEnvironment.intensity` (`0.24` Dark / `0.30` Light), and tightened studio key/fill/rim/ambient lumens to completely eliminate white clipping across all 4 studios × 2 themes.
- **R049–R051 (`v1.49–v1.51`)**: Re-sculpted hero geometries flagged by Pixel Audit #1 — removed opaque white `frostCoat` on `.frostedGrape` in favor of a 4-grape Shine Muscat cluster + woody stem + 18 sparse micro-frost crystals; rebuilt `.crystalCube` as beveled translucent cocktail ice with internal stress-cleavage planes + 28 suspended air bubbles; refined `.soapBar` concave carving channels + spiral curls and framed 5×5 shadowed `.bubbleSheet`.
- **R052–R054 (`v1.52–v1.54`)**: Replaced boxy shatter debris with pure-Swift `makeFacetedShardGeometry(seed:size:)` octahedral/pyramidal polyhedral shards dual-textured with outer shell + `makeSpecimenInnerMaterial`, reduced frost mist/droplet particles to crisp `0.025–0.055` scales, and proportioned all 3D studio tools cleanly inside the frame.

### Binaural Acoustic EQ Studio & Live Spectrogram Telemetry (`R055–R066` · `v1.55–v1.66`)
- **R055–R060 (`v1.55–v1.60`)**: Implemented 4-mode `BinauralEQPreset` (`standardMacro` / 微距棚拍, `ultraCloseWhisper` / 贴耳耳语, `subZeroCrisp` / 极寒清脆, `deepRelaxBass` / 低频助眠) with lock-free real-time audio-thread DSP shaping (`currentEQPreset`, `setEQPreset(_:)`).
- **R061–R066 (`v1.61–v1.66`)**: Added `BinauralASMREngine.triggerDemoSpectrogramPulse(profile:pan:)` driving immediate live L/R ear meters and 24-band spectrum telemetry both in live Settings/Preview sessions and offline unit verification.

### Zero-Truncation Catalog, Bilingual Search & Endless Combo Flow (`R067–R076` · `v1.67–v1.76`)
- **R067–R070 (`v1.67–v1.70`)**: Audited and tightened all 34 specimen short names to strict `shortNameEN.count <= 12` and `shortNameZH.count <= 5` (e.g. `"Raw Honeycomb"` → `"Honeycomb"`), guaranteeing zero ellipsis clipping in top HUD pills.
- **R071–R073 (`v1.71–v1.73`)**: Implemented case-insensitive bilingual `NieNieCatalog.searchSpecimens(query:family:freeOnly:proOnly:)` matching ZH/EN names, short names, subtitles, ASMR notes, and primary tools, and expanded newest-first `defaultChangelog()` (`1.92`, `1.72`, `1.52`, `1.32`, `1.00`).
- **R074–R076 (`v1.74–v1.76`)**: Implemented `TactilePhysicsEngine.freshContinuationState(for:tool:carryingCombo:)` carrying clamped combo chains (`0...999`) seamlessly into fresh unbroken specimens while resetting stress, cracks, slices, curls, and popped cells.

### Zero-Warning StoreKit 2, iPad Soundboard 2.0, Vault Search & Checkpoint CI #2 (`R077–R092` · `v1.77–v1.92`)
- **R077–R079 (`v1.77–v1.79`)**: Fixed the sole Swift 6 strict-concurrency warning in `NieNieStoreManager.startTransactionListener` (`@MainActor @Sendable` verified entitlement callback), achieving `0` Swift warnings across all 4 targets.
- **R080–R083 (`v1.80–v1.83`)**: Extended `NieNieViewModel` with `eqPreset`, `endlessFlowEnabled`, `vaultSearchQuery`, `initialVaultFilterRaw`, `setEQPreset(_:)`, `setEndlessFlowEnabled(_:)`, `resetWithComboCarry()`, live Settings spectrogram pulse on open, and `--uitest-eq` / `--uitest-vault-filter=pro` test hooks.
- **R084–R086 (`v1.84–v1.86`)**: Rebuilt `iPadStudioSidebar` as a sleek content-hugging `.topTrailing` floating glass stack (eliminating empty lower dark void) enriched with a 3-bar Material Physical DNA card, 2×2 Binaural EQ Quick Switcher, and Endless Combo Flow toggle; added live bilingual Vault search (`vault.search.field`), Pro 22 grid filter support, and Settings EQ/Endless controls (`settings.eq.*`, `settings.endless.toggle`) with full bilingual `NieNieLocalization` coverage.
- **R087–R092 (`v1.87–v1.92` · Build `92`)**: Bumped `project.yml` to `MARKETING_VERSION: "1.92"` / `CURRENT_PROJECT_VERSION: "92"`, expanded `NieNieTests` from `161` to **`211` deterministic XCTests** (`+50` Wave 3 cases), added 8th multi-device XCUITest (`test08_FloralFoamRollerAndProVaultGrid`) bringing real Simulator captures to **`16` PNGs/device (`32` total PNGs)**, verified `0` failures in `verify_project.py`, and staged **Checkpoint CI #2 (`v1.92`, Build `92`)**.

---

## Mega-Wave 4 (`R093–R142` · `v1.93` → `v2.42` · Build `142`) — Multi-Touch Pinch Physics, Slow-Mo Cinematography, Studio Playlists, WidgetKit 2.0 & Monograph 2.0

- **R093–R104 (`v1.93–v2.04`)**: True two-finger inward pinch physics with single-finger accessibility fallback, localized tap-coordinate crack origin on specimen mesh, and dynamic `0.25x` Slow-Mo Shatter orbital camera + subtle depth-of-field rack focus.
- **R105–R116 (`v2.05–v2.16`)**: iPad Pro 13" M4 live 2D stereo panning radar pad, multi-specimen bedtime ASMR playlist tray (chain 3–5 specimens back-to-back with Endless Flow), and hardware keyboard ritual bindings (`Space`, `1–6`, `⌘1–4`, `⌘V`, `⌘M`, `⌘S`, `↑/↓`).
- **R117–R128 (`v2.17–v2.28`)**: WidgetKit 2.0 — Home Screen `.systemSmall` / `.systemMedium` / `.systemLarge` Daily Featured Specimen widgets + Lock Screen `.accessoryCircular` / `.accessoryRectangular` / `.accessoryInline` Tingle Streak & Vault Progress gauges (`nienie://specimen/<id>` deep links, `< 12 MB`, strict `Widget/` + `Shared/` isolation).
- **R129–R141 (`v2.29–v2.41`)**: Publication-Grade Session Monograph 2.0 (`1080×1350` PNG embedding 24-band Acoustic Frequency Signature, Stereo Panning Heatmap, Physical DNA radar) + 3 curated zero-talking ASMR sensory routines (*Sub-Zero Frost Trio*, *Kyoto Soap & Sand Calm*, *Pâtisserie Sugar Crack*).
- **R142 (`v2.42` · Build `142`)**: **Checkpoint CI #3** — Remote Xcode 26.3 CI + acoustics/physics/widget regression suite + **Real Multi-Device Simulator Pixel Audit #3**.

---

## Mega-Wave 5 (`R143–R192` · `v2.43` → `v2.92` · Build `192`) — StoreKit 2 Hardening, Red-Team WCAG/Thermal Soak & App Store Sign-Off

- **R143–R158 (`v2.43–v2.58`)**: StoreKit 2 edge-case hardening (interrupted purchases, Ask-to-Buy pending state, Family Sharing sync, offline cached entitlement continuity, graceful 5s trial expiry switch-back to any of the 12 Free specimens).
- **R159–R174 (`v2.59–v2.74`)**: Red-Team Automated Audits — programmatic W3C WCAG 2.1 contrast assertions across all `NieNiePalette` token pairs, 1,000-tick multi-specimen/6-tool physics soak tests, extreme NaN/Inf/negative-dt fuzzing, and strict LRU memory ceiling assertions (`< 42 MB`, `<= 16` texture sets).
- **R175–R184 (`v2.75–v2.84`)**: Accessibility & Localization polish — VoiceOver descriptive tactile announcements, Reduce Motion spring softening, Dynamic Type verification across `375pt` SE to iPad Pro 13", and finalized bilingual metadata & legal documentation.
- **R185–R191 (`v2.85–v2.91`)**: Bump `MARKETING_VERSION: "2.92"` (`CURRENT_PROJECT_VERSION: "192"`), synchronize `NieNie_Live_Preview.html` to `v2.92` parity, complete bilingual release notes & review guide, and run `verify_project.py` full gate (`0` defects).
- **R192 (`v2.92` · Build `192`)**: **Final Checkpoint CI #4 & Release Sign-Off** — Full `macos-15` Xcode 26.3 CI green run, **Real Multi-Device Simulator Pixel Audit #4** (`0` truncation/overlap/contrast defects), Apple-Signed Release `arm64` `.ipa` (`codesign --verify --deep --strict` + `CA92.1` privacy audit verified), ready for explicit owner approval before TestFlight/App Store upload.
