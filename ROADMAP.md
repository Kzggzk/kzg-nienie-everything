# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — 192-Iteration Material-Only RSI Roadmap (`v1.00` → `v2.92`)

> **Mission**: Craft the definitive, zero-ad, offline-first 3D tactile ASMR simulator for iPhone and iPad — featuring **34 bespoke physical specimens** (**12 Free** + **22 Optional `\$0.99` Pro** / **`\$4.99` All-Access Vault**), **6 interactive tactile tools** (`捏碎 / 切片 / 刻刀 / 敲裂 / 滚压 / 爆破`), **true 44.1 kHz stereo binaural acoustics** (real-time ITD + ILD + ear-proximity high-shelf panning + 4 acoustic EQ studio modes synced to finger position), and **4 gallery-lit acoustic studio surfaces**.

---

## Governance & Real Xcode 26.3 CI Checkpoint Architecture

Every single iteration (`R001` → `R192`, `MARKETING_VERSION 1.00` → `2.92`, `CURRENT_PROJECT_VERSION 1` → `192`) adheres to **Strict Material-Only RSI (Recursive Self-Improvement)**: zero cosmetic churn, zero speculative metrics, and 4 real remote `macos-15` Xcode 26.3 CI + Multi-Device Simulator Visual Pixel Audits:

| Checkpoint | Target Range | Release Tag & Build | Status | CI / Simulator Verification Gate |
| :--- | :---: | :---: | :---: | :--- |
| **Checkpoint CI #1** | `R001–R032` | `v1.32` (Build `32`) | **PASSED (Run `52147140592`)** | Full 4-target build (`NieNieEverything`, `NieNieWidget`, `NieNieTests`, `NieNieUITests`), **`175/175` tests PASS** (`161` unit + `7` iPhone 16 Pro UI + `7` iPad Pro 13" M4 UI), **`28` real Simulator PNGs** audited in **Pixel Audit #1** (surfaced 5 pixel/layout defects + 1 Swift 6 StoreKit warning) |
| **Checkpoint CI #2** | `R033–R092` | `v1.92` (Build `92`) | **PASSED (Run `52155177111`)** | Commit `c3ce004e`, `17m53s` first-try green: **`227/227` tests PASS** (`211/211` unit + `8/8` iPhone 16 Pro UI + `8/8` iPad Pro 13" M4 UI), **`0` compiler errors, `0` Swift/Clang warnings**, **`32/32` real Simulator PNGs** audited in **Pixel Audit #2** (surfaced 4 surgical polish targets: opaque white Satisfaction Jar, misaligned Walnut Roller brass collars, duplicate `"∞ ∞"` Endless Flow icon, pale charcoal slate plinth) |
| **Checkpoint CI #3 (Final Wave 4)** | `R093–R192` | `v2.92` (Build `192`) | **Delivered — Staged for Final CI & Release Gate** | 100% remediation of Pixel Audit #2 findings (borosilicate transparent Satisfaction Jar with glowing crumb strata, unified `rollerAssembly` Walnut Roller rig, zero duplicate `"∞ ∞"` Endless Flow chrome, deep charcoal obsidian plinth & warm Hinoki cedar) + 4 Curated ASMR Playlists (`nienie://playlist/<id>`), Monograph 2.0 Stereo L/R Poster, WidgetKit 2.0 6-Family Pips + Daily Playlist Deep Link, Flagship `v2.92` Live HTML Prototype, **`252` deterministic XCTests** (`211` baseline + `41` Wave 4 tests incl. 500-tick fuzz & 16-way concurrency stress) + **`8` multi-device UI tests (`32` real Simulator PNGs)** |

---

## Mega-Wave 1 (`R001–R032` · `v1.00` → `v1.32` · Build `32`) — DELIVERED & CI #1 VERIFIED (`Run 52147140592`)

### Design Constitution, Haptics & Live Playable Prototype (`R001–R008`)
- **R001 (`v1.01`)**: Ratified 7-section `DESIGN.md` ("Obsidian & Frosted Crystal ASMR Studio") with Dual-Theme tokens (`Studio Obsidian Dark` × `Carrara Atelier Light`), W3C WCAG 2.1 programmatic contrast matrix, and anti-slop bans.
- **R002 (`v1.02`)**: Established 192-iteration `ROADMAP.md` and Material-Only `EVOLUTION_LOG.md` tracking all mega-waves and real Xcode 26.3 CI pixel-audit gates.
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

## Mega-Wave 2 & 3 Consolidated (`R033–R092` · `v1.33` → `v1.92` · Build `92`) — DELIVERED & CI #2 VERIFIED (`Run 52155177111`)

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

### Zero-Warning StoreKit 2, iPad Soundboard 2.0, Vault Search & Checkpoint CI #2 (`R077–R092` · `v1.77–v1.92` · Build `92`)
- **R077–R079 (`v1.77–v1.79`)**: Fixed the sole Swift 6 strict-concurrency warning in `NieNieStoreManager.startTransactionListener` (`@MainActor @Sendable` verified entitlement callback), achieving `0` Swift warnings across all 4 targets.
- **R080–R083 (`v1.80–v1.83`)**: Extended `NieNieViewModel` with `eqPreset`, `endlessFlowEnabled`, `vaultSearchQuery`, `initialVaultFilterRaw`, `setEQPreset(_:)`, `setEndlessFlowEnabled(_:)`, `resetWithComboCarry()`, live Settings spectrogram pulse on open, and `--uitest-eq` / `--uitest-vault-filter=pro` test hooks.
- **R084–R086 (`v1.84–v1.86`)**: Rebuilt `iPadStudioSidebar` as a sleek content-hugging `.topTrailing` floating glass stack (eliminating empty lower dark void) enriched with a 3-bar Material Physical DNA card, 2×2 Binaural EQ Quick Switcher, and Endless Combo Flow toggle; added live bilingual Vault search (`vault.search.field`), Pro 22 grid filter support, and Settings EQ/Endless controls (`settings.eq.*`, `settings.endless.toggle`) with full bilingual `NieNieLocalization` coverage.
- **R087–R092 (`v1.87–v1.92` · Build `92`) — Checkpoint CI #2 PASSED (`Run 52155177111`, Commit `c3ce004e`, `17m53s`, FIRST-TRY ALL-GREEN)**:
  - **Real CI Outcome**: **`227/227` tests PASS** (`211/211` `NieNieTests` + `8/8` iPhone 16 Pro UI + `8/8` iPad Pro 13" M4 UI), **`0` compiler errors, `0` Swift/Clang warnings**, **`32/32` real Simulator PNGs** downloaded & visually inspected (`16` iPhone `1206×2622` + `16` iPad `2064×2752`).
  - **Real Pixel Audit #2 Findings Fed Directly Into Wave 4 (`R093–R192`)**:
    1. *Opaque white rear Satisfaction Jar* (`iphone_01`, `03`, `04`, `05`, `06`, `15`, `ipad_03`, `04`) — cylindrical crumb jar rendered opaque white, obscuring crushed specimen strata inside.
    2. *Misaligned Walnut Roller brass collars* (`iphone_15_floral_foam_roller_dark_zh.png`) — roller cylinder tilted diagonally while its two brass end-discs stayed upright and separated from the barrel.
    3. *Duplicate `"∞ ∞"` Endless Flow icon* (`iphone_11`, `ipad_01`) — Unicode `"∞"` prefix in localized label rendered next to SF Symbol `Image(systemName: "infinity")`.
    4. *Pale charcoal Midnight Slate plinth* (`iphone_01`, `03`, `15`) — slate plinth read light silver-grey under key light, muting emerald grape / ice / mint floral foam contrast.

---

## Mega-Wave 4 Consolidated (`R093–R192` · `v1.93` → `v2.92` · Build `192`) — DELIVERED (Pixel Audit #2 Remediation, Curated ASMR Playlists, Monograph 2.0, WidgetKit 2.0 & 252-Test Suite)

### 3D Photorealism & Pixel Audit #2 Remediation (`R093–R116` · `v1.93–v2.16`)
- **R093–R100 (`v1.93–v2.00`)**: Rebuilt the rear Satisfaction Jar in `NieNieSceneController.swift` as crystal-clear borosilicate glass (`transparency = 0.22`, `roughness = 0.04`, `fresnelExponent = 2.6`, `writesToDepthBuffer = false`, `renderingOrder = 20`) topped with a specular glass lip ring and brushed antique-brass screw lid (`#B5945A`), revealing glowing multi-strata crushed crumb layers (`renderingOrder = 10`, granular roughness `0.62`) visibly stacked inside; exposed `NieNieSceneController.satisfactionJarIsTranslucentForTesting()`.
- **R101–R108 (`v2.01–v2.08`)**: Refactored the Walnut Rolling Pin into a single rigid parent `rollerAssembly` node coaxially locking the wooden barrel cylinder, steel axle rod, left/right brass end collars, turned walnut handles, and brass pommel caps along local X so roll/pitch/yaw transforms move as one solid artisan tool with zero disc separation; exposed `NieNieSceneController.walnutRollerUsesUnifiedAssemblyForTesting()`.
- **R109–R116 (`v2.09–v2.16`)**: Deepened `.midnightSlate` plinth PBR albedo in `ProceduralASMRTextures.swift` to rich dark charcoal obsidian (`#1A1D24`–`#252A34`, `roughness = 0.68–0.82`) for dramatic studio specimen pop, warmed `.kyotoHinoki` timber to honey-cedar (`#9A6E44`–`#B4895A`), and enriched jewel micro-facet luster on candied hawthorn, Kohakutou crystal, and rose quartz geode while strictly preserving `<= 16` LRU cache entries (`< 42 MB`) and `normalIntensity ∈ [0.08, 0.32]`.

### 4 Curated ASMR Playlists, Endless Chaining & Deep-Link Architecture (`R117–R140` · `v2.17–v2.40`)
- **R117–R124 (`v2.17–v2.24`)**: Added Foundation-only `ASMRPlaylistPreset` (`frostChill` / 极寒冰感连捏, `sweetHoney` / 糖壳蜜语, `deepSleep` / 低频助眠专场, `bladeMaster` / 刀法切皂专场) in `Shared/Data/NieNieCatalog.swift` with 5 curated specimens each (first specimen always Free), distinct accent hexes & SF Symbols, preferred `BinauralEQPreset` mapping, force-unwrap-free `nienie://playlist/<rawValue>` deep links, `NieNieCatalog.playlist(for:)`, deterministic UTC `NieNieCatalog.dailyFeaturedPlaylist(on:)`, and complete 8-entry newest-first `defaultChangelog()` (`2.92` → `1.00`).
- **R125–R132 (`v2.25–v2.32`)**: Wired playlist lifecycle in `NieNieViewModel.swift` (`activePlaylist`, `playlistCursorIndex`, `startPlaylist(_:)`, `advancePlaylistNext()`, `stopPlaylist()`): auto-enables Endless Flow, applies the playlist's preferred Binaural EQ preset, selects the first unlocked specimen without ever bypassing Pro StoreKit entitlements, chains unlocked playlist tracks circularly on shatter while carrying `comboCount`, supports `nienie://playlist/<id>` deep links & `--uitest-playlist=<rawValue>` launch arguments, and clears `activePlaylist` cleanly on manual unrelated specimen selection.
- **R133–R140 (`v2.33–v2.40`)**: Permanently eliminated the duplicate `"∞ ∞"` Endless Flow icon bug across `NieNieLocalization.swift` and `ContentView.swift` (stripped Unicode `"∞"` from `Settings.endlessFlowToggle` and HUD chrome), added `NieNieL10n.Playlist.*` and `NieNieL10n.Monograph.*` bilingual namespaces, built the sleek active playlist floating HUD pill (`hud.playlist.next` / `hud.playlist.stop`), iPad Soundboard 2×2 ASMR Mixes launcher (`ipad.playlist.<rawValue>`), and Vault horizontal playlists strip (`vault.playlists.strip`, `vault.playlist.<rawValue>`).

### Monograph 2.0 Stereo L/R Poster & WidgetKit 2.0 (`R141–R164` · `v2.41–v2.64`)
- **R141–R152 (`v2.41–v2.52`)**: Upgraded `NieNieCardRenderer.swift` to **Monograph 2.0**: added backward-compatible `eqPreset: BinauralEQPreset = .standardMacro` and `stereoBalance: Double = 0.0` parameters to `renderSessionCardPNG` / `renderSessionCardImage` and `eqPreset` to `renderSingleSessionMarkdown`; rendered a calibrated `L ───●─── R` Binaural Stereo Balance Meter + active bilingual EQ Preset badge onto the `1080×1350` CoreGraphics poster and wired live telemetry from `ExportCardSheet`.
- **R153–R164 (`v2.53–v2.64`)**: Upgraded `Widget/NieNieWidget.swift` to **WidgetKit 2.0** (strictly `Shared/`-only isolation, zero `Sources/` imports): enriched `.systemLarge` with a 6-Family Tactile Collection mini-pip bar (`SpecimenFamily.allCases`) and a daily featured ASMR Playlist `Link(destination: featured.deepLinkURL)` quick-launch bar while preserving zero-overflow layouts across all 6 Home & Lock Screen widget families.

### Bilingual Metadata, Flagship `v2.92` Live HTML Prototype, 252-Test Red-Team Suite & Release Readiness (`R165–R192` · `v2.65–v2.92` · Build `192`)
- **R165–R174 (`v2.65–v2.74`)**: Updated all 6 bilingual App Store metadata files (`en-US` & `zh-Hans`: `promotional_text.txt`, `description.txt`, `release_notes.txt`) within strict Apple character caps and upgraded the standalone zero-CDN `NieNie_Live_Preview.html` prototype to `v2.92` parity (live Web Audio `BiquadFilterNode` 4-mode EQ presets, 4 curated ASMR playlists with auto-advance, clean single-icon Endless Flow, bilingual 34-specimen Vault Search + 5s Pro trial, Floral Foam + Walnut Roller, and translucent multi-strata Satisfaction Jar).
- **R175–R191 (`v2.75–v2.91`)**: Bumped `project.yml` to `MARKETING_VERSION: "2.92"` and `CURRENT_PROJECT_VERSION: "192"`; expanded `Tests/NieNieTests/NieNieTests.swift` from `211` to **`252` deterministic XCTests** (`+41` Wave 4 tests covering `ASMRPlaylistPreset`, playlist lifecycle & entitlement boundaries, anti-`"∞ ∞"` & 3D audit regression guards, Monograph 2.0 L/R balance & EQ poster diffing, 500-tick randomized multi-tool/34-specimen physics fuzzing, 16-way `withTaskGroup` Swift 6 concurrency stress, and 23-SKU StoreKit 2 catalog invariants); verified `vault.playlists.strip` in `Tests/NieNieUITests/NieNieUITests.swift` (`8` multi-device UI tests = `32` real Simulator PNGs); verified `python3 scripts/verify_project.py` **9/9 PASS, 0 warnings, 0 failures**.
- **R192 (`v2.92` · Build `192`)**: **Final Checkpoint CI & Release Sign-Off (Staged)** — Ready for final `macos-15` Xcode 26.3 CI run (`268/268` automated tests: `252` unit + `8` iPhone UI + `8` iPad UI), final `32`-PNG visual pixel audit, and Apple-Signed Release `arm64` `.ipa` (`codesign --verify --deep --strict`, `CA92.1` clean) pending explicit owner approval before TestFlight/App Store submission.

