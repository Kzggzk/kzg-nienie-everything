# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — Evolution Log (`EVOLUTION_LOG.md`)

> **Governance**: Strict **Material-Only RSI (Recursive Self-Improvement)**. Every entry maps directly to concrete design constitutions, source modules, playable interactive prototypes, automated test gates, or real Xcode 26.3 CI + Simulator visual pixel audits. Never inflate counts with cosmetic churn or unverified claims.

---

## Master Mega-Wave Ledger (`R001` → `R192` · `v1.00` → `v2.92`)

| Mega-Wave | Iterations | Version & Build | Scope | Status | Verification Evidence |
| :--- | :---: | :---: | :--- | :---: | :--- |
| **Wave 1** | `R001–R032` | `v1.01–v1.32` (Build `32`) | Visual Constitution (`DESIGN.md`), Dual-Theme & Bilingual System, Pure UIKit Haptics, Web Audio Prototype, 34-Specimen Catalog & 6-Tool Fracture Physics, 44.1 kHz Stereo Binaural DSP, Procedural PBR, Full-Bleed SceneKit Stage, StoreKit 2 (`22 × \$0.99` + `\$4.99` Vault), App Shell + Widget + Icon + Metadata + **Checkpoint CI #1** | **Delivered & CI #1 PASSED** | **Real GitHub Actions `macos-15` Xcode 26.3 Run `52147140592`** (Commit `bcbd8762`, `16m37s`): **`175/175` PASS** (`161/161` unit + `7/7` iPhone 16 Pro UI + `7/7` iPad Pro 13" M4 UI), `0` compiler errors, `1` Swift 6 StoreKit warning, **`28` real Simulator PNGs** pixel-audited |
| **Wave 2+3** | `R033–R092` | `v1.33–v1.92` (Build `92`) | **100% CI #1 Pixel & Warning Remediation**: Pulled-Back Studio Macro Camera (`2.65/2.75`), Filmic HDR Exposure (`-0.35/-0.42`) & Grounded 14-Style / 4-Studio PBR Overhaul, `makeSpecimenInnerMaterial`, Pure-Swift Faceted Polyhedral Shards, 4-Mode `BinauralEQPreset` + Live Settings Spectrogram Pulse, Bilingual 34-Specimen Search, Zero-Truncation `<= 12`-Char EN / `<= 5`-Char ZH Pills, Endless Combo Flow (`freshContinuationState`), Zero-Warning `@MainActor @Sendable` StoreKit 2, Content-Hugging iPad Soundboard + **Checkpoint CI #2** | **Delivered & CI #2 PASSED** | **Real GitHub Actions `macos-15` Xcode 26.3 Run `52155177111`** (Commit `c3ce004e`, `17m53s`, first-try all-green): **`227/227` PASS** (`211/211` unit + `8/8` iPhone 16 Pro UI + `8/8` iPad Pro 13" M4 UI), **`0` compiler errors, `0` Swift/Clang warnings**, **`32/32` real Simulator PNGs** pixel-audited |
| **Wave 4 (Final)** | `R093–R192` | `v1.93–v2.92` (Build `192`) | **100% CI #2 Pixel Remediation + Flagship Expansion**: Transparent Borosilicate Satisfaction Jar with Glowing Crumb Strata, Unified `rollerAssembly` Walnut Roller Rig, Zero Duplicate `"∞ ∞"` Endless Flow Chrome, Deep Charcoal Midnight Slate & Warm Honey-Cedar Hinoki PBR, 4 Curated ASMR Playlists (`nienie://playlist/<id>` + Endless Chaining + HUD Pill + Vault Strip + iPad 2×2 Mixes), Monograph 2.0 Stereo L/R Poster, WidgetKit 2.0 6-Family Pips & Daily Playlist Link, Flagship `v2.92` Live HTML Prototype + Bilingual Metadata + **`252`-Test Red-Team Suite** | **Delivered (Staged for Final CI #3)** | `verify_project.py` (`9/9 PASS`, `0` warnings, `0` failures), **`252` deterministic XCTests** (`211` baseline + `41` Wave 4 tests incl. 500-tick fuzz & 16-way `withTaskGroup` stress), **`8` multi-device XCUITests (`32` real Simulator PNGs)**, targeting `0` errors & `0` Swift 6 warnings on `macos-15` Xcode 26.3 |

---

## Real Checkpoint CI #1 Audit Record (`v1.32` · Build `32` · 2026-12-27)

### Build Progression on Real `macos-15` Xcode 26.3 (`Build 17C529`, `iPhoneSimulator26.2.sdk`, `SWIFT_STRICT_CONCURRENCY=complete`)

1. **Run `52142593908`** (Commit `518f4619`): Caught 1 Swift type-checker timeout in `Shared/Engine/TactilePhysicsEngine.swift:799` (`computeTingleScore` 4-term `max()` sum) and 1 benign XcodeGen note (`knownRegions`). Fixed immediately by splitting terms into explicit `let` bindings and pruning `knownRegions` from `project.yml`.
2. **Run `52144362541`** (Commit `6ce1a43a`): `NieNieWidget.appex` + 17/18 app Swift files compiled with `0` warnings; caught 1 remaining strict type mismatch in `Sources/Audio/BinauralASMREngine.swift:1668` (`let dustBoost: Float` annotation). Fixed immediately.
3. **Run `52147140592`** (Commit `bcbd87624c4d18cc96b303ef618e2b1dd102af18`, Duration `16m37s`, **ALL GREEN**):
   - **Static Gate (`verify_project.py`)**: `9/9 PASS`, `0` failures.
   - **Unit Tests (`NieNieTests` on iPhone 16 Pro)**: **`161/161` PASSED**, `0` failures (`55.901s`).
   - **iPhone UI Tests (`NieNieUITests` on iPhone 16 Pro)**: **`7/7` PASSED**, `0` failures (`196.013s`, `14` PNGs at `1206×2622`).
   - **iPad UI Tests (`NieNieUITests` on iPad Pro 13-inch M4)**: **`7/7` PASSED**, `0` failures (`249.738s`, `14` PNGs at `2064×2752`).
   - **Total Automated Verification**: **`175/175` PASS**, `0` compiler errors, `28` real Simulator PNGs downloaded & visually inspected.

### Concrete Pixel-Audit #1 & Compiler Findings (6 Actionable Defects Remediated in Wave 3 `R033–R092`)

| # | Defect Category | Exact Evidence from Run `52147140592` | Root Cause | Wave 3 Material Fix (`v1.92`) |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **3D Camera Framing** | `iphone_01`, `iphone_03`, `iphone_05`, `iphone_06` | Macro camera zoomed too tight; Frozen Grape, Crystal Ice Cube, Lavender Soap, and Bubble Wrap clipped edge-to-edge off iPhone bounds. | Pulled default macro camera back (`distance = 2.65` iPhone / `2.75`, `33°` pitch, `38°` FOV) and normalized hero widths to `0.62–0.85` units so specimen + 3D tool + tray bevel + Satisfaction Jar breathe cleanly. |
| **2** | **PBR & HDR White Blowout** | `iphone_01`, `iphone_03`, `iphone_04`, `iphone_05`, `iphone_06`, `ipad_01`–`ipad_06` | Opaque outer `frostCoat` turned Frozen Grape into a white snowball; Crystal Ice looked solid opaque white; Light Mode Lavender Soap & Carrara Marble bleached near `#FFFFFF`; Raw Honeycomb clipped neon lemon-yellow; Bubble Wrap looked like a flat white mat on dark velvet. | Tightened filmic HDR (`exposureOffset = -0.35` Dark / `-0.42` Light, `bloomIntensity = 0.05`, `bloomThreshold = 1.45`, lower IBL & studio lumens); re-grounded all 14 `SpecimenSurfaceStyle`s & 4 studio slabs (4-grape jewel emerald cluster + 18 sparse micro-frost dots; true `0.36`-transparency beveled glacier ice with internal cleavage planes & 28 bubbles; deep roasted beeswax/amber honey; rich Provence violet marbled soap; smoky blue polymer domes; grey-veined `#C4C0B8` Carrara marble; warm `#9A7048` Hinoki). |
| **3** | **Boxy Shatter Shards & Particles** | `iphone_02`, `ipad_02` | Shatter fragments rendered as flat rectangular mahjong-tile boxes paired with oversized blurry white snow-blob spheres. | Built pure-Swift `makeFacetedShardGeometry(seed:size:)` octahedral/pyramidal polyhedral shards dual-textured with outer shell + new `ProceduralASMRTextures.makeSpecimenInnerMaterial(for:quality:)`, and shrank micro-frost/droplet particles to crisp `0.025–0.055` scales. |
| **4** | **Empty iPad Sidebar Bottom Void** | `ipad_01`, `ipad_04` | `iPadStudioSidebar` stretched to `maxHeight: .infinity`, leaving an empty dark void across the bottom half of the trailing rail on iPad Pro 13". | Converted `iPadStudioSidebar` to a sleek content-hugging `.topTrailing` floating glass stack enriched with a 3-bar Material Physical DNA card (Hardness / Brittleness / Wetness), 2×2 Binaural EQ Quick Switcher, and Endless Combo Flow toggle. |
| **5** | **Top Pill Text Ellipsis** | `iphone_04` | `"Raw Honeycomb"` (`13` chars) clipped to `"Raw Honey..."` inside the top specimen selector pill on iPhone 16 Pro. | Shortened all 34 specimens to strict `shortNameEN.count <= 12` (`"Raw Honeycomb"` → `"Honeycomb"`, etc.) and `shortNameZH.count <= 5`, enforced by new deterministic XCTests across all 34 items. |
| **6** | **Swift 6 Concurrency Warning** | `NieNieStoreManager.swift:67` | Passing non-`Sendable` `onVerifiedEntitlement` closure from `@MainActor` into `Task.detached` triggered 1 Swift 6 data-race warning. | Upgraded `startTransactionListener` callback to `@MainActor @Sendable (String) -> Void` with safe actor hopping — verified **`0` compiler warnings** in Checkpoint CI #2 Run `52155177111`. |

---

## Real Checkpoint CI #2 Audit Record (`v1.92` · Build `92` · 2026-12-27)

### First-Try All-Green Verification on Real `macos-15` Xcode 26.3 (`SWIFT_STRICT_CONCURRENCY=complete`)

- **Run `52155177111`** (Commit `c3ce004e0d3d78e0073ce3eccb8a5cac664fb08e`, Duration `17m53s`, **FIRST-TRY ALL GREEN**):
  - **Static Gate (`verify_project.py`)**: `9/9 PASS`, `0` failures.
  - **Compiler Errors / Warnings**: **`0` errors**, **`0` Swift / Clang warnings** (100% strict concurrency clean across all 4 targets).
  - **Unit Tests (`NieNieTests` on iPhone 16 Pro)**: **`211/211` PASSED**, `0` failures (`99.232s`).
  - **iPhone UI Tests (`NieNieUITests` on iPhone 16 Pro)**: **`8/8` PASSED**, `0` failures (`221.666s`, `16` PNGs at `1206×2622`).
  - **iPad UI Tests (`NieNieUITests` on iPad Pro 13-inch M4)**: **`8/8` PASSED**, `0` failures (`281.885s`, `16` PNGs at `2064×2752`).
  - **Total Automated Verification**: **`227/227` PASS**, **`32/32` real Simulator PNGs** downloaded & visually inspected.

### Concrete Pixel-Audit #2 Findings (4 Actionable Visual Defects Remediated in Wave 4 `R093–R192`)

| # | Defect Category | Exact Evidence from Run `52155177111` | Root Cause | Wave 4 Material Fix (`v2.92`) |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Opaque White Satisfaction Jar** | `iphone_01`, `03`, `04`, `05`, `06`, `15`, `ipad_03`, `04` | Rear-right cylindrical crumb jar rendered opaque matte white, completely concealing stacked colorful crushed crumb layers inside. | Rebuilt glass jar body as crystal-clear borosilicate glass (`transparency = 0.22`, `roughness = 0.04`, `fresnelExponent = 2.6`, `writesToDepthBuffer = false`, `renderingOrder = 20`) with thin specular glass lip rim + brushed antique-brass screw lid (`#B5945A`) and inset jewel-toned crushed crumb strata (`renderingOrder = 10`, granular roughness `0.62`); guarded by `NieNieSceneController.satisfactionJarIsTranslucentForTesting()`. |
| **2** | **Misaligned Walnut Roller Brass Collars** | `iphone_15_floral_foam_roller_dark_zh.png` | Walnut rolling pin barrel tilted diagonally while its two brass end-collars remained upright, visibly separating from the barrel ends. | Refactored roller hierarchy so wooden barrel cylinder, inner steel axle, left/right brass end collars, turned walnut handles, and brass pommel caps share ONE rigid parent `rollerAssembly` node coaxially aligned along local X; guarded by `NieNieSceneController.walnutRollerUsesUnifiedAssemblyForTesting()`. |
| **3** | **Duplicate `"∞ ∞"` Endless Flow Icon** | `iphone_11_binaural_settings_zh`, `ipad_01` | Localized `Settings.endlessFlowToggle` string prefixed a literal Unicode `"∞"` directly beside `Image(systemName: "infinity")`, rendering `"∞ ∞"`. | Stripped Unicode `"∞"` from `NieNieL10n.Settings.endlessFlowToggle` (both ZH and EN) and audited all `ContentView.swift` / `NieNieOverlaySheets.swift` Endless Flow controls so only one crisp SF Symbol renders; enforced by permanent regression XCTest. |
| **4** | **Pale Charcoal Midnight Slate Plinth** | `iphone_01`, `03`, `15` | `.midnightSlate` plinth reflected bright pale silver-grey under studio key lighting, reducing visual contrast against emerald grape, glacier ice, and mint Oasis floral foam. | Deepened `.midnightSlate` plinth PBR albedo to rich dark charcoal obsidian (`#1A1D24`–`#252A34`, `roughness = 0.68–0.82`) and warmed `.kyotoHinoki` timber to richer honey-cedar (`#9A6E44`–`#B4895A`, `roughness = 0.56–0.68`), preserving `<= 16` LRU cache entries (`< 42 MB`). |

---

## Mega-Wave 1 Delivered Entries (`R001` – `R032` · `v1.01` → `v1.32`)

- **`R001–R008` (`v1.01–v1.08`) — Design Constitution, Haptics & Live Prototype [Delivered]**: Authored `DESIGN.md` ("Obsidian & Frosted Crystal ASMR Studio", programmatic W3C WCAG 2.1 contrast `>= 4.5:1` / `>= 15.9:1` primary), `ROADMAP.md`, `EVOLUTION_LOG.md`, `NieNieTheme.swift`, `NieNieLocalization.swift` (12 bilingual namespaces), pure-UIKit `NieNieHapticsEngine.swift` (10 tactile patterns, zero `CoreHaptics`), and playable Web Audio `NieNie_Live_Preview.html`.
- **`R009–R016` (`v1.09–v1.16`) — Core Models, 34-Specimen Catalog, 6-Tool Physics & Persistence [Delivered]**: Built Foundation-only `NieNieModels.swift`, 34-specimen `NieNieCatalog.swift` (`12` Free + `22` `\$0.99` Pro + `\$4.99` Vault Pass, continuous Gregorian daily determinism), 6-tool `TactilePhysicsEngine.swift`, and atomic zero-cold-write `NieNiePersistence.swift` (`500`-record cap, `< 4 KB` widget snapshot, `CA92.1` only).
- **`R017–R024` (`v1.17–v1.24`) — 44.1 kHz Stereo Binaural DSP, Procedural PBR & SceneKit Stage [Delivered]**: Built lock-free `BinauralASMREngine.swift` (ITD + ILD + Ear-Proximity Shelf, 12 acoustic profiles, 4 studio ambiences, 24-band spectrum, deterministic `renderOfflineFrames`), `ProceduralASMRTextures.swift` (sRGB diffuse / linear normal & roughness, 14 styles, 5 crack buckets, `<= 16`-entry / `< 42 MB` LRU cache), and `NieNieSceneController.swift` / `NieNieSceneView.swift`.
- **`R025–R032` (`v1.25–v1.32`, Build `32`) — StoreKit 2, App Shell, Icon, Metadata & Checkpoint CI #1 [Delivered & Verified]**: Shipped `project.yml`, `NieNieStoreKit.storekit` (23 Non-Consumable SKUs), `NieNieStoreManager.swift`, `NieNieViewModel.swift`, `ContentView.swift`, `NieNieOverlaySheets.swift`, `NieNieCardRenderer.swift` (`1080×1350` PNG + Markdown), `NieNieWidget`, opaque RGB `1024×1024` `AppIcon-1024.png`, bilingual `metadata/`, `verify_project.py`, `ios-ci.yml`, `161` unit tests, and `7` multi-device UI tests — verified **175/175 PASS** in Run `52147140592`.

---

## Mega-Wave 2 & 3 Detailed Material Entries (`R033` – `R092` · `v1.33` → `v1.92` · Build `92`) — Verified in Run `52155177111`

### Track E — Photorealistic PBR Materials & Inner-Flesh Shaders (`R033–R042` · Delivered 2026-12-27)
- **`R033–R036` (`v1.33–v1.36`) — Grounded 14-Style Specimen Albedos (`Sources/Scene3D/ProceduralASMRTextures.swift`) [Delivered]**:
  - Overhauled `.frostedFruit` (deep jewel emerald/ruby/indigo with `14–22%` localized crisp micro-frost stipples and waxy `0.22–0.38` roughness), `.crystalIce` (see-through dark-glacier `#2C5A6E` at `transparency = 0.36`, `roughness = 0.04`, `fresnelExponent = 3.2`, `writesToDepthBuffer = false`, dual-edge Voronoi internal cleavage lightning), `.honeycombWax` (roasted golden beeswax `#A86512` + dark glossy amber honey recesses `#5E2906`), `.artisanSoap` (saturated Provence violet `#6B4B96`–`#4E3275` marbled swirls), and `.glossyPolymer` (smoky cool blue translucent bubble domes at `transparency = 0.62`, `roughness = 0.09`).
- **`R037–R039` (`v1.37–v1.39`) — Grounded 4-Studio Surface Calibration (`Sources/Scene3D/ProceduralASMRTextures.swift`) [Delivered]**:
  - Grounded `.carraraMarble` (`#C4C0B8` base with `#7C7872` / `#5F5C58` organic grey mineral veins, zero `#FFFFFF` blowout), `.kyotoHinoki` (`#9A7048`–`#7B5432` warm cypress planks, zero neon-yellow glare), `.midnightSlate` (honed `#1C1E23`–`#121418`), and `.velvetBooth` (plush matte `#1B1820`–`#141118`).
- **`R040–R042` (`v1.40–v1.42`) — Dual-Tone Voronoi Fissures & Inner-Flesh Material Helper (`Sources/Scene3D/ProceduralASMRTextures.swift`) [Delivered]**:
  - Upgraded `crackBucket 1...4` overlays with dark interior shadow + crisp specular highlight bevels for unmistakable crack legibility at macro studio distance.
  - Added `ProceduralASMRTextures.makeSpecimenInnerMaterial(for:quality:)` driving wet juicy/crystalline interior shard faces while keeping the `OSAllocatedUnfairLock` LRU cache strictly bounded (`<= 16` entries, `< 42 MB`).

### Track F — 3D Studio Framing, Filmic HDR, Faceted Polyhedral Shards & Tool Rigging (`R043–R054` · Delivered 2026-12-27)
- **`R043–R045` (`v1.43–v1.45`) — Gallery Macro Camera Framing (`Sources/Scene3D/NieNieSceneController.swift`, `NieNieSceneView.swift`) [Delivered]**:
  - Pulled default studio camera back to `distance = 2.65` (iPhone) / `2.75` (`pitch = 33°`, `fieldOfView = 38°`) and bounded every hero specimen width cleanly within `0.62–0.85` world units so specimen, 3D tool, studio tray bevel, and Satisfaction Jar compose without edge clipping.
- **`R046–R048` (`v1.46–v1.48`) — Clip-Free Filmic HDR & Lighting Rig (`Sources/Scene3D/NieNieSceneController.swift`) [Delivered]**:
  - Tuned `wantsHDR = true`, `wantsExposureAdaptation = false`, `exposureOffset = -0.35` (Dark) / `-0.42` (Light), `bloomIntensity = 0.05`, `bloomThreshold = 1.45`, reduced `lightingEnvironment.intensity` (`0.24` Dark / `0.30` Light), and balanced ambient/key/fill/rim lumens across all 4 studios × 2 themes.
- **`R049–R051` (`v1.49–v1.51`) — Bespoke Hero Geometry Remediation (`Sources/Scene3D/NieNieSceneController.swift`) [Delivered]**:
  - Replaced `.frostedGrape` white frost coat with a 4-grape emerald Shine Muscat cluster + woody stem + 18 sparse translucent micro-frost crystals; rebuilt `.crystalCube` as beveled translucent cocktail ice (`chamferRadius = 0.045`) with 2 angled internal stress planes + 28 suspended sparkling bubbles; sculpted concave carving channels & spiral curls on `.soapBar`; framed 5×5 shadowed hemispherical domes on `.bubbleSheet`.
- **`R052–R054` (`v1.52–v1.54`) — Faceted Polyhedral Shards & Crisp Micro-Particles (`Sources/Scene3D/NieNieSceneController.swift`) [Delivered]**:
  - Built pure-Swift `makeFacetedShardGeometry(seed:size:)` octahedral/pyramidal flat-shaded cleavage shards textured with both outer shell and `makeSpecimenInnerMaterial`, tightened frost/mist particle size (`0.025–0.055`), and framed Damascus Knife / Carving Blade / Brass Spoon / Walnut Roller cleanly inside viewport bounds.

### Track G — Binaural Acoustic EQ Studio, Endless Combo Flow & Bilingual Search (`R055–R076` · Delivered 2026-12-27)
- **`R055–R066` (`v1.55–v1.66`) — 4-Mode `BinauralEQPreset` & Live Demo Spectrogram (`Sources/Audio/BinauralASMREngine.swift`) [Delivered]**:
  - Added `BinauralEQPreset` (`.standardMacro`, `.ultraCloseWhisper`, `.subZeroCrisp`, `.deepRelaxBass`) with bilingual metadata, `currentEQPreset`, and lock-free real-time audio-thread EQ shaping in `setEQPreset(_:)`.
  - Added `triggerDemoSpectrogramPulse(profile:pan:)` populating non-zero binaural L/R levels and 24-band spectrum both live (when opening Settings / Preview) and deterministically offline in tests.
- **`R067–R073` (`v1.67–v1.73`) — Zero-Truncation Catalog, Bilingual Search & Changelog (`Shared/Data/NieNieCatalog.swift`) [Delivered]**:
  - Audited all 34 specimens so EVERY `shortNameEN.count <= 12` and `shortNameZH.count <= 5`, permanently resolving `"Raw Honey..."` top-pill truncation.
  - Implemented `NieNieCatalog.searchSpecimens(query:family:freeOnly:proOnly:)` across ZH/EN names, subtitles, ASMR notes, and primary tools; expanded `defaultChangelog()` newest-first across `1.92`, `1.72`, `1.52`, `1.32`, and `1.00`.
- **`R074–R076` (`v1.74–v1.76`) — Endless Flow Combo Chain Helper (`Shared/Engine/TactilePhysicsEngine.swift`) [Delivered]**:
  - Added `TactilePhysicsEngine.freshContinuationState(for:tool:carryingCombo:)` preserving `comboCount` cleanly clamped to `0...999` while resetting stress, fracture, cracks, slices, curls, and popped cells.

### Track H — Zero-Warning StoreKit 2, iPad Soundboard, Vault Search & Checkpoint CI #2 (`R077–R092` · Delivered & Verified 2026-12-27)
- **`R077–R079` (`v1.77–v1.79`) — Swift 6 Concurrency-Clean StoreKit 2 (`Sources/Services/NieNieStoreManager.swift`) [Delivered]**:
  - Converted `startTransactionListener(onVerifiedEntitlement:)` to `@MainActor @Sendable (String) -> Void` with safe actor hopping, eliminating the sole compiler warning from CI #1 Run `52147140592`.
- **`R080–R083` (`v1.80–v1.83`) — ViewModel Wave 3 Orchestration (`Sources/ViewModels/NieNieViewModel.swift`) [Delivered]**:
  - Added `eqPreset`, `endlessFlowEnabled`, `vaultSearchQuery`, `initialVaultFilterRaw`, `setEQPreset(_:)`, `setEndlessFlowEnabled(_:)`, `resetWithComboCarry()`, live spectrogram pulse on `presentSheet(.audioGraphicsSettings)`, and `--uitest-eq=` / `--uitest-vault-filter=pro` launch argument routing.
- **`R084–R086` (`v1.84–v1.86`) — Content-Hugging iPad Soundboard, Vault Search & Settings EQ (`Sources/Views/ContentView.swift`, `NieNieOverlaySheets.swift`, `NieNieLocalization.swift`) [Delivered]**:
  - Replaced full-height empty-bottom iPad sidebar with a content-hugging `.topTrailing` floating glass Soundboard featuring Material Physical DNA 3-bar readout, 2×2 Binaural EQ Quick Switcher, and Endless Combo Flow toggle.
  - Added live bilingual Vault search (`vault.search.field`), Pro 22 tab launch filter support, Settings 4-mode Binaural EQ selector (`settings.eq.*`), and Endless Auto-Refill toggle (`settings.endless.toggle`) with complete bilingual localization.
- **`R087–R092` (`v1.87–v1.92` · Build `92`) — Checkpoint CI #2 PASSED (`Run 52155177111`, Commit `c3ce004e`) [Delivered & Verified]**:
  - Verified **`227/227` PASS** (`211/211` `NieNieTests` + `8/8` iPhone 16 Pro UI + `8/8` iPad Pro 13" M4 UI), **`0` errors, `0` Swift/Clang warnings**, and **`32/32` real Simulator PNGs**.

---

## Mega-Wave 4 Detailed Material Entries (`R093` – `R192` · `v1.93` → `v2.92` · Build `192`)

### Track I — 3D Visual Audit #2 Polish & Deeper Studio PBR (`R093–R116` · Delivered 2026-12-27)
- **`R093–R100` (`v1.93–v2.00`) — Crystal-Clear Borosilicate Satisfaction Jar (`Sources/Scene3D/NieNieSceneController.swift`) [Delivered]**:
  - Replaced opaque white jar body with translucent borosilicate glass (`transparency = 0.22`, `roughness = 0.04`, `fresnelExponent = 2.6`, `writesToDepthBuffer = false`, `renderingOrder = 20`), thin specular glass lip rim, and brushed antique-brass screw lid (`#B5945A`).
  - Rendered inset crushed specimen strata (`renderingOrder = 10`, granular roughness `0.62`) visibly glowing through the glass; added `NieNieSceneController.satisfactionJarIsTranslucentForTesting()`.
- **`R101–R108` (`v2.01–v2.08`) — Single-Parent Coaxial Walnut Rolling Pin (`Sources/Scene3D/NieNieSceneController.swift`) [Delivered]**:
  - Refactored barrel cylinder, inner steel axle, left/right brass end collars, turned walnut handles, and brass pommel caps under one rigid `rollerAssembly` parent node so tilt/roll transforms move cohesively with zero collar separation; added `NieNieSceneController.walnutRollerUsesUnifiedAssemblyForTesting()`.
- **`R109–R116` (`v2.09–v2.16`) — Deep Obsidian Slate Plinth & Warm Honey-Cedar Hinoki (`Sources/Scene3D/ProceduralASMRTextures.swift`) [Delivered]**:
  - Deepened `.midnightSlate` plinth to dark charcoal obsidian (`#1A1D24`–`#252A34`, `roughness = 0.68–0.82`) and warmed `.kyotoHinoki` timber to honey-cedar (`#9A6E44`–`#B4895A`, `roughness = 0.56–0.68`); enhanced jewel micro-facet luster on candied hawthorn, Kohakutou crystal, and rose quartz geode within the strict `<= 16`-entry / `< 42 MB` LRU ceiling.

### Track J — Curated ASMR Playlists, Endless Chaining & Duplicate-Infinity Fix (`R117–R140` · Delivered 2026-12-27)
- **`R117–R124` (`v2.17–v2.24`) — `ASMRPlaylistPreset` & 192-Round Changelog (`Shared/Data/NieNieCatalog.swift`) [Delivered]**:
  - Added Foundation-only `ASMRPlaylistPreset` (`.frostChill`, `.sweetHoney`, `.deepSleep`, `.bladeMaster`), each curating 5 valid specimens starting with a Free flagship item, distinct `accentHex` & `symbolName`, `preferredEQRawValue`, `deepLinkURL` (`nienie://playlist/<rawValue>`), `NieNieCatalog.playlist(for:)`, and deterministic UTC `NieNieCatalog.dailyFeaturedPlaylist(on:)`.
  - Expanded `NieNieCatalog.defaultChangelog()` to 8 newest-first bilingual entries spanning the entire `R001–R192` arc (`2.92`, `2.60`, `2.28`, `1.92`, `1.72`, `1.52`, `1.32`, `1.00`).
- **`R125–R132` (`v2.25–v2.32`) — ViewModel Playlist Lifecycle & Entitlement Guard (`Sources/ViewModels/NieNieViewModel.swift`) [Delivered]**:
  - Implemented `activePlaylist`, `playlistCursorIndex`, `startPlaylist(_:)`, `advancePlaylistNext()`, `stopPlaylist()`, shatter auto-advance chaining inside Endless Flow, `nienie://playlist/<rawValue>` deep-link routing, `--uitest-playlist=<rawValue>` launch arg parsing, and strict Pro entitlement gating (never auto-unlocks locked Pro items without entitlement).
- **`R133–R140` (`v2.33–v2.40`) — Localization Fix & Playlist Chrome (`Sources/DesignSystem/NieNieLocalization.swift`, `Sources/Views/ContentView.swift`, `NieNieOverlaySheets.swift`) [Delivered]**:
  - Stripped duplicate Unicode `"∞"` from `NieNieL10n.Settings.endlessFlowToggle` (both ZH and EN) and audited all Endless Flow chrome so SF Symbol `infinity` renders cleanly once.
  - Added `NieNieL10n.Playlist.*` and `NieNieL10n.Monograph.*`, floating active playlist pill (`hud.playlist.next`, `hud.playlist.stop`), iPad Soundboard 2×2 ASMR Mixes (`ipad.playlist.<rawValue>`), and Vault horizontal playlists strip (`vault.playlists.strip`, `vault.playlist.<rawValue>`).

### Track K — Monograph 2.0 Stereo L/R Poster & WidgetKit 2.0 (`R141–R164` · Delivered 2026-12-27)
- **`R141–R152` (`v2.41–v2.52`) — Monograph 2.0 Poster & Markdown (`Sources/Services/NieNieCardRenderer.swift`, `Sources/Views/NieNieOverlaySheets.swift`) [Delivered]**:
  - Added defaulted `eqPreset: BinauralEQPreset = .standardMacro` & `stereoBalance: Double = 0.0` parameters to `renderSessionCardPNG` / `renderSessionCardImage` and `eqPreset` to `renderSingleSessionMarkdown`; rendered calibrated `L ───●─── R` Binaural Stereo Balance Meter + active EQ Preset pill on the `1080×1350` CoreGraphics poster and wired live telemetry in `ExportCardSheet`.
- **`R153–R164` (`v2.53–v2.64`) — WidgetKit 2.0 6-Family Pips & Daily Playlist Deep Link (`Widget/NieNieWidget.swift`) [Delivered]**:
  - Added 6-Family Tactile Collection mini-pips and daily featured ASMR Playlist `Link(destination: featured.deepLinkURL)` quick-launch pill to `.systemLarge` while keeping strict `Shared/`-only isolation across all 6 Home & Lock Screen widget families.

### Track L — Metadata, `v2.92` Live HTML Prototype, 252-Test Suite & Final Release Staging (`R165–R192` · Delivered 2026-12-27)
- **`R165–R174` (`v2.65–v2.74`) — Bilingual App Store Metadata & Flagship `v2.92` Live Preview (`metadata/`, `NieNie_Live_Preview.html`) [Delivered]**:
  - Finalized all 6 `en-US` / `zh-Hans` metadata files within Apple character limits and upgraded `NieNie_Live_Preview.html` to `v2.92` parity (real `BiquadFilterNode` 4-mode EQ, 4 ASMR playlists with auto-advance, clean single-icon Endless Flow, 34-specimen bilingual Vault Search + 5s Pro trial, Oasis Floral Foam + Walnut Roller, and translucent multi-strata Satisfaction Jar; verified `node --check` 0 errors).
- **`R175–R192` (`v2.75–v2.92` · Build `192`) — Versioning, 252-Test Red-Team Suite & Final CI Staging (`project.yml`, `Tests/`) [Delivered — Staged for Final CI #3]**:
  - Bumped `project.yml` to `MARKETING_VERSION: "2.92"` and `CURRENT_PROJECT_VERSION: "192"`.
  - Expanded `Tests/NieNieTests/NieNieTests.swift` from `211` to **`252` deterministic XCTests** (`+41` Wave 4 tests `testWave4_01`–`testWave4_41` covering `ASMRPlaylistPreset`, ViewModel playlist lifecycle & deep links, visual audit & localization regression guards, Monograph 2.0 L/R balance & EQ diffing, 500-tick randomized multi-tool/34-specimen physics fuzzing, 16-way `withTaskGroup` Swift 6 concurrency stress, and 23-SKU StoreKit 2 catalog invariants).
  - Hardened `Tests/NieNieUITests/NieNieUITests.swift` (`8` multi-device UI tests = `32` real Simulator PNGs) to additionally verify `vault.playlists.strip` inside the Pro Vault sheet (`test08_FloralFoamRollerAndProVaultGrid`).
  - Verified `python3 scripts/verify_project.py` **9/9 PASS, 0 warnings, 0 failures** across all 20 Swift files and staged **Final Checkpoint CI (`v2.92`, Build `192`)**.

