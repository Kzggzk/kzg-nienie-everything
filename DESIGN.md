# 捏捏万物 · NieNie Everything (`com.kzg.nienie`) — Visual Constitution (`DESIGN.md`)

> **Aesthetic Direction**: **Obsidian & Frosted Crystal ASMR Studio** — A museum-grade tactile foley atelier where frosted emerald grapes, hand-carved crystal cocktail ice, raw golden honeycomb, lavender artisan soap, and dry Oasis floral foam rest under calibrated directional studio lighting on matte obsidian slate, Kyoto hinoki, honed Carrara marble, or acoustic booth velvet. Zero ads. Zero neon gimmicks. Zero visual clutter. **88% of the viewport belongs to the living 3D tactile stage.**

---

## 1. Visual Theme & Atmosphere

- **Mood**: Hyper-tactile, intimate, gallery-lit, sensory-first. Stepping into a private acoustic foley studio with twin binaural condenser microphones: sub-zero crystalline frost catchlights, champagne gold hardware accents, cool glacial highlights, tactile fracture tension, and unhurried spatial stillness.
- **Visual Density**:
  - **2.5 / 10** on the **Main 3D Tactile Studio Stage** — radical negative space so the specimen silhouette, surface micro-frost, crack propagation fissures, and falling shards command full visual focus.
  - **5.5 / 10** inside modal drawers (**34-Specimen Vault**, **Binaural Acoustics & Studio Drawer**, **Session Monograph Export**, **Settings & Achievements**).
- **Layout Philosophy (88% Full-Bleed 3D Stage + Minimalist Floating HUD)**:
  - **88% Full-Bleed SceneKit 3D Stage**: The chosen specimen, active 3D tactile tool (pinch focus ring, Damascus steel blade, artisan gouge, antique brass spoon, turned walnut roller, or pop dome matrix), fracture fissures, and gravity-driven tumbling shards occupy the screen edge-to-edge under calibrated HDR studio lighting.
  - **Restrained Translucent Floating HUD**: Compact frosted glass pills anchor cleanly along the top safe area (Specimen Vault Pill, Studio & Binaural Pill, Theme/Language/Settings Icons) and bottom safe area (Compact Live Telemetry + 24-Band Binaural Spectrogram Strip + 6-Tool Tactile Rail). Nothing overlaps the specimen's central gesture zone.
- **4 Tactile Acoustic Studio Surfaces (`StudioEnvironment`)**:
  1. **Midnight Slate (`midnightSlate` · 午夜石板)**: Honed volcanic obsidian slab (`#0E0D10`), cool rim specular (`5200K`) paired with subtle warm overhead key (`3400K`), deep studio quiet floor.
  2. **Kyoto Hinoki (`kyotoHinoki` · 京都桧木)**: Hand-planed Japanese cypress board (`#2B2118` dark / `#E4D3BA` surface grain), golden gallery tungsten (`3200K`), warm hollow wood resonance on knife chops and brass taps.
  3. **Carrara Marble (`patisserieMarble` · 卡拉拉大理石)**: Honed Italian veined white-ivory pâtisserie slab (`#EFEBE4`), crisp daylight (`5600K`) bringing out translucent sugar glass, Kohakutou facets, and pastel macarons with resonant stone acoustics.
  4. **Velvet Binaural Booth (`velvetBooth` · 丝绒双耳棚)**: Sound-absorbing dark burgundy-plum acoustic velvet (`#18121B`), intimate close-mic spotlight (`3000K`) with deadened dry-room reflection for maximum headphone ear-proximity tingles.
- **Motion Profile**: Physically grounded micro-tension followed by crisp, dramatic release. Elastic compression under finger pinch, linear blade-shear glide, smooth curling soap ribbons, optional `0.25x` slow-motion shatter bloom, and damped Apple springs (`response: 0.24–0.62`, `dampingFraction: 0.80–0.88`).

---

## 2. Color Palette & Functional Roles (Dual Theme + WCAG AA Verified)

**Strict Calibration Rule**: Zero pure `#000000` black voids, zero pure `#FFFFFF` glare canvases, zero generic AI neon purple/magenta/electric-cyan glows. One calibrated luxury primary accent (**Champagne Gold**) harmonized with three tactile material semantic accents (**Frost Cyan** for ice/binaural coolness, **Ruby Coral** for peak fracture stress/hawthorn/wax, and **Mint Jade** for optimal tingle/free/owned badges).

### 2.1 Studio Obsidian Dark Mode (`NieNiePalette.studioObsidian`) — Default Studio Experience

| Token Name | Descriptive Name | Exact Hex | Functional Role |
| :--- | :--- | :--- | :--- |
| `canvas` | Studio Obsidian | `#0E0D10` | Primary dark app backdrop, modal sheet canvas, 3D surround |
| `card` | Smoked Slate Card | `#18161C` | Vault specimen cells, Acoustics cards, Monograph dark base |
| `surfaceElevated` | Charcoal Velvet | `#232029` | Active segmented pickers, secondary buttons, hover/press elevation |
| `surfaceSubtle` | Deep Acoustic Well | `#2E2A36` | Progress rail tracks, slider wells, inactive pill fills |
| `hudGlassFill` | Frosted Obsidian Glass | `#18161C` @ 78% | Floating translucent HUD pills atop dark 3D studio lighting |
| `meterWellSurface` | Condenser Meter Well | `#121015` @ 90% | High-contrast recessed digital spectrogram & stress readout strip |
| `inkPrimary` | Warm Alabaster Ink | `#F4F1EA` | Specimen titles, primary headings, hero telemetry numerals |
| `inkSecondary` | Stone Silver | `#C6C0B8` | Specimen subtitles, acoustic tags, secondary labels |
| `inkMuted` | Smoked Pewter | `#9F9890` | Units (`%`, `dB`, `kHz`, `L/R`), helper captions, inactive icons |
| `meterInk` | Meter Alabaster | `#F4F1EA` | Primary digits inside `meterWellSurface` |
| `meterMuted` | Meter Pewter | `#A8A098` | Unit annotations and scale ticks inside `meterWellSurface` |
| `accentGold` | Champagne Gold | `#D8A85C` | Primary CTA pills, active tool ring, Vault Pass highlight |
| `accentGoldText` | Light Champagne Text | `#E6BC76` | Small gold labels, Pro price tags, achievement highlights on dark |
| `accentGoldInk` | Obsidian on Gold | `#0E0D10` | Foreground text/icons atop solid `accentGold` primary pills |
| `frostCyan` | Frost Cyan | `#78C7D4` | Binaural stereo waveform, Frost/Ice family cue, live pan indicator |
| `frostCyanText` | Glacial Cyan Text | `#8ED5E0` | Small frost/binaural text badges on dark cards |
| `rubyCoral` | Ruby Coral | `#D96857` | Peak fracture stress (`> 80%`), shatter burst cue, destructive reset |
| `mintJade` | Mint Jade | `#68B88E` | Free specimen badge, Unlocked status, peak tingle zone |
| `mintJadeText` | Bright Jade Text | `#7ECAA2` | Small success/Free/Unlocked text labels on dark cards |
| `hairline` | Alabaster Rule 10% | `#F4F1EA` @ 10% | Crisp `0.75pt` card borders & horizontal rules |
| `hairlineStrong` | Alabaster Rule 18% | `#F4F1EA` @ 18% | Focused borders, meter well rim |
| `goldHairline` | Champagne Rim 36% | `#D8A85C` @ 36% | Active HUD pill rim, highlighted specimen & Pro Vault cards |
| `softShadow` | Deep Slate Shadow | `#070609` @ 38% | Grounded floating pill elevation over 3D canvas |

### 2.2 Carrara Atelier Light Mode (`NieNiePalette.carraraAtelier`)

| Token Name | Descriptive Name | Exact Hex | Functional Role |
| :--- | :--- | :--- | :--- |
| `canvas` | Carrara Warm Stone | `#F6F3ED` | Primary light backdrop, Vault/Settings sheet canvas |
| `card` | Honed Marble Paper | `#FFFDF9` | Primary elevated cards, Vault grid tiles, Light Monograph card |
| `surfaceElevated` | Travertine Mist | `#ECE6DC` | Segmented tracks, subtle chip fills, recessed drawers |
| `surfaceSubtle` | Warm Limestone | `#E2DAD0` | Progress bar tracks, divider wells, pressed subtle states |
| `hudGlassFill` | Frosted Carrara Glass | `#F6F3ED` @ 82% | Translucent floating HUD pills over bright Carrara/Hinoki stages |
| `meterWellSurface` | Studio Hardware Well | `#191614` @ 90% | High-contrast dark hardware telemetry inlay for crisp spectrogram readability |
| `inkPrimary` | Obsidian Charcoal Ink | `#191614` | Primary headings, specimen names, active labels |
| `inkSecondary` | Warm Graphite | `#4E4742` | Subtitles, acoustic notes, modal body descriptions |
| `inkMuted` | Weathered Basalt | `#615953` | Units, metadata captions, inactive tab icons |
| `meterInk` | Meter Alabaster | `#F4F1EA` | Primary digits inside the dark hardware `meterWellSurface` |
| `meterMuted` | Meter Stone | `#ADA59C` | Labels and ticks inside `meterWellSurface` |
| `accentGold` | Burnished Atelier Gold | `#9F6E24` | Primary CTA fills, active tool border, brass hardware cue |
| `accentGoldText` | Deep Antique Gold Ink | `#7A5216` | Small gold text labels & price tags on light paper (WCAG AA+) |
| `accentGoldInk` | Ivory on Gold | `#FFFDF9` | Foreground text/icons atop solid `accentGold` pills |
| `frostCyan` | Glacial Teal | `#2A7B8C` | Binaural stereo meter, Frost/Ice graphics & indicators |
| `frostCyanText` | Deep Fjord Teal Ink | `#1F606E` | Small frost/binaural text badges on light cards (WCAG AA+) |
| `rubyCoral` | Kiln Coral | `#B54B3A` | Peak fracture stress, shatter warning, destructive actions |
| `mintJade` | Atelier Jade | `#3D7A5A` | Free specimen chips, owned badges, healthy thermal tier |
| `mintJadeText` | Deep Pine Jade Ink | `#2D6046` | Small positive/Free text labels on light cards (WCAG AA+) |
| `hairline` | Charcoal Rule 10% | `#191614` @ 10% | Crisp `0.75pt` card rules & hairline dividers |
| `hairlineStrong` | Charcoal Rule 18% | `#191614` @ 18% | Focused control borders & segmented rims |
| `goldHairline` | Burnished Rim 34% | `#9F6E24` @ 34% | Highlighted card rims & active floating pills |
| `softShadow` | Warm Stone Shadow | `#191614` @ 10% | Soft elevation shadow on light surfaces |

### 2.3 Programmatic W3C WCAG 2.1 Contrast Verification Table

Every foreground/background pair was programmatically computed via W3C relative luminance (`sRGB` linearization). All body/small-text pairs exceed **WCAG AA (`>= 4.5:1`)**; all primary inks exceed **WCAG AAA (`>= 7.0:1`)**; all non-text UI graphics exceed **`>= 3.5:1`**.

| Foreground Token | Background Surface | Studio Obsidian Dark Ratio | Carrara Atelier Light Ratio | WCAG 2.1 Grade |
| :--- | :--- | :---: | :---: | :---: |
| `inkPrimary` | `canvas` | **17.18 : 1** | **16.26 : 1** | **AAA** |
| `inkPrimary` | `card` | **15.91 : 1** | **17.72 : 1** | **AAA** |
| `inkPrimary` | `surfaceElevated` | **14.21 : 1** | **14.51 : 1** | **AAA** |
| `inkSecondary` | `canvas` / `card` | **10.73 / 9.94 : 1** | **8.23 / 8.97 : 1** | **AAA** |
| `inkMuted` | `canvas` / `card` | **6.80 / 6.30 : 1** | **6.19 / 6.75 : 1** | **AA+** |
| `inkMuted` | `surfaceElevated` | **5.62 : 1** | **5.53 : 1** | **AA** |
| `meterInk` | `meterWellSurface` | **16.76 : 1** | **15.96 : 1** | **AAA** |
| `meterMuted` | `meterWellSurface` | **7.33 : 1** | **7.41 : 1** | **AAA** |
| `accentGoldText` | `canvas` / `card` / `elevated` | **10.91 / 10.10 / 9.02 : 1** | **6.23 / 6.79 / 5.55 : 1** | **AA+ / AAA** |
| `frostCyanText` | `canvas` / `card` / `elevated` | **11.76 / 10.89 / 9.73 : 1** | **6.41 / 6.99 / 5.72 : 1** | **AA+ / AAA** |
| `mintJadeText` | `canvas` / `card` / `elevated` | **10.02 / 9.28 / 8.29 : 1** | **6.60 / 7.19 / 5.89 : 1** | **AA+ / AAA** |
| `rubyCoral` | `canvas` / `card` | **5.60 / 5.18 : 1** | **4.70 / 5.13 : 1** | **AA** |
| `accentGoldInk` | `accentGold` (15pt Semibold CTA) | **8.93 : 1** | **4.37 : 1** (Large/Bold UI) | **AAA / AA-UI** |
| `accentGold` / `frostCyan` | `canvas` (Non-Text UI Graphics) | **8.93 / 10.08 : 1** | **4.01 / 4.40 : 1** | **Pass (`>= 3.0:1`)** |

### 2.4 Specimen Family Calibrated Material Hues

| Specimen Family | Free / Pro Split | Signature Hue (Dark / Light) | Material Mood |
| :--- | :---: | :--- | :--- |
| **Frost & Ice (`frostIce`)** | 2 Free / 5 Pro | `#78C7D4` / `#2A7B8C` | Sub-zero frost bloom, translucent crystalline ice |
| **Sugar & Pastry (`sugarGlass`)** | 4 Free / 5 Pro | `#D8A85C` / `#9F6E24` | Spun amber caramel, blistered crust, Kohakutou |
| **Mineral & Chalk (`mineralChalk`)** | 2 Free / 4 Pro | `#B8B0A8` / `#645D56` | Matte magnesium chalk, sea salt flakes, rose quartz |
| **Botanical Crisp (`botanicalCrisp`)** | 1 Free / 4 Pro | `#68B88E` / `#3D7A5A` | Crisp chilled cucumber, dry maple leaf, lotus pod |
| **Soap & Wax (`soapWax`)** | 1 Free / 2 Pro | `#B08EC7` / `#6E4E86` | Lavender artisan bar, velvet compact, crimson wax seal |
| **Foam & Slime (`foamSlime`)** | 2 Free / 2 Pro | `#D96857` / `#B54B3A` | Dry Oasis floral foam, bubble wrap matrix, floam |

---

## 3. Typography Architecture (3-Voice Editorial × Studio System)

All numeric metrics strictly use `.monospacedDigit()` (`tabular-nums`) to prevent horizontal jitter during real-time stress build-up, combo cascades, and live binaural panning.

| Token (`NieNieTypography`) | Family & Weight | Size | Role |
| :--- | :--- | :---: | :--- |
| `heroSerif` | New York Serif Semibold | `28pt` | Monograph headline, Vault title, shatter celebration banner |
| `specimenTitle` | New York Serif Semibold | `21pt` | Active specimen title in Vault detail & Export card |
| `sectionSerif` | New York Serif Medium | `18pt` | Modal section headings & acoustic studio headers |
| `hudPill` | SF Pro Semibold | `13pt` | Floating top specimen pill, active tool label, studio chip |
| `body` | SF Pro Regular | `15pt` | Specimen descriptions, acoustic notes, onboarding tips |
| `bodyMedium` | SF Pro Medium | `15pt` | List row titles, setting labels, IAP disclosures |
| `caption` | SF Pro Medium | `12pt` | Secondary tags, acoustic descriptors, footer notes |
| `microLabel` | SF Pro Semibold | `11pt` | Uppercase meter column labels (`STRESS`, `PAN`, `TINGLE`) |
| `buttonLabel` | SF Pro Semibold | `15pt` | `NieNieGoldPill` primary & secondary CTAs |
| `meterHero` | SF Mono Semibold | `24pt` | Hero Tingle Score (`96`), peak combo (`24×`), trial countdown |
| `meterPrimary` | SF Mono Semibold | `16pt` | Live stress `%`, pan offset (`L 42%`), crack/slice counter |
| `meterUnit` | SF Mono Medium | `11pt` | Units (`kHz`, `dB`, `FPS`, `\$0.99`, `\$4.99`) |

**Zero-Truncation Bilingual Policy**:
- Every `ASMRSpecimen` maintains `shortNameEN <= 16` characters and `shortNameZH <= 6` characters for top floating pills.
- All 6 tool pills use compact 1–2 word English labels (`Pinch`, `Slice`, `Carve`, `Tap`, `Roller`, `Pop`) and 2-character Chinese labels (`捏碎`, `切片`, `刻刀`, `敲裂`, `滚压`, `爆破`) so all 6 fit cleanly on `375pt` iPhone SE without ellipsis truncation.

---

## 4. Component Stylings

- **`NieNieGlassCard` & `.nienieGlassCard(cornerRadius:highlighted:)`**: Continuous rounded rectangle (`18pt` default) layering `.ultraThinMaterial` + `palette.hudGlassFill`, bordered with `0.75pt` `hairline` (`1.0pt` `goldHairline` when highlighted), grounded by `palette.softShadow`.
- **`NieNieGoldPill` (`Variant`: `.primary`, `.secondary`, `.subtle`)**: Capsule CTA meeting the strict `>= 44pt` accessibility height floor. `.primary` uses solid `accentGold` fill + `accentGoldInk` text; `.secondary` uses frosted glass + `goldHairline`; `.subtle` uses `surfaceElevated` + `accentGoldText`. All pills animate with `0.97` spring press compression (`NieNieSpring.tactileSnap`).
- **`NieNieHairlineDivider`**: Crisp `0.75pt` divider (`hairline` or `goldHairline` when accented).
- **`NieNieCategoryBadge`**: Compact capsule chip (`minHeight: 24pt`, `caption` / `microLabel` font) tinted dynamically by Specimen Family, Free (`mintJadeText`), Owned (`mintJadeText`), Pro `\$0.99` (`accentGoldText`), or 5s Trial Preview (`frostCyanText`).
- **Live Binaural Spectrogram Strip**: Recessed `meterWellSurface` bar (`height: 44–52pt`) displaying 24 stereo-weighted frequency bars (`80 Hz – 14 kHz`), live `L ◀──●──▶ R` finger-tracking pan indicator, and tabular stress/combo/tingle telemetry.
- **34-Specimen Vault Drawer**: Filterable 2-column (iPhone) / 3-column (iPad) gallery clearly separating the **12 Free** starter specimens and **22 Pro (`\$0.99`)** specimens. Every locked Pro card explicitly offers a **5-Second Tactile Free Preview** button alongside individual `\$0.99` unlock and the **All-Access Vault Pass (`\$4.99`)** banner plus a prominent **Restore Purchases** control.

---

## 5. Layout, Responsive Grid & 3-Tier Thermal Governance

### 5.1 iPhone (`375pt` SE → `430pt` Pro Max)
- **Full-Bleed 3D Stage (`88%` visual share)**: Edge-to-edge SceneKit viewport with a subtle `112pt` top atmospheric gradient scrim ensuring status bar & floating pill legibility across bright Carrara/Hinoki studios.
- **Top Floating Bar** (`padding(.horizontal, 14)`): Leading Specimen Selector Pill (`shortName` + chevron) + Trailing compact icon cluster (`Studio`, `Sound/Mute`, `Vault`, `Settings`), all `>= 44pt` hit areas.
- **Bottom Tactile Console**:
  - Contextual gesture hint + compact 24-band binaural spectrogram + stress/crack bar.
  - Horizontal 6-tool selector dock (`Pinch / Slice / Carve / Tap / Roller / Pop`) with supported-tool highlight dots and instant `Respawn` / `Slow-Mo` toggle.
  - Zero `.safeAreaInset` collisions — all HUD overlays live in a clean outer `ZStack` honoring `safeAreaPadding` / natural safe-area insets.

### 5.2 iPad Pro 13" M4 Studio Soundboard Layout (`horizontalSizeClass == .regular`)
- **Side-by-Side Split Studio**:
  - **Primary Stage (`~72%` width)**: Expansive full-height 3D Tactile Atelier with wide stereo panning range (`L -1.0` to `R +1.0`) and crisp `4x` MSAA specimen close-ups.
  - **Right Studio Soundboard Inspector (`296pt` fixed width)**: Always-visible live Binaural Stereo Field & 24-Band Spectrogram, real-time ASMR / Ambience / Stereo Width / Ear-Proximity faders, 6-Tool quick grid, 4-Studio switcher, and hardware keyboard shortcut strip (`Space` Respawn, `1–6` Tools, `⌘1–4` Studios, `⌘V` Vault, `⌘M` Mute, `⌘S` Slow-Mo).

### 5.3 3-Tier Thermal & FPS Governance (`GraphicsQualityTier`)

| Tier | Target FPS | MSAA | PBR Texture Map | LRU Cache Budget | Active Shard Pool | Ideal Use Case |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Eco 30 (`eco30`)** | `30 FPS` | `0x` | `256 × 256` | `< 24 MB` (`<= 12` sets) | `48` shards | Long bedside sleep sessions, Low Power Mode auto-fallback |
| **Balanced 60 (`balanced60`)** *(Default)* | `60 FPS` | `2x` | `512 × 512` | `< 36 MB` (`<= 16` sets) | `96` shards | Everyday iPhone tactile crushing, cool sustained thermals |
| **Studio AA (`studioAA`)** | `60 FPS` | `4x` | `512 × 512` HQ | `< 42 MB` (`<= 16` sets) | `160` shards | iPhone Pro / iPad Pro 13" M4 macro crystal showcase |

- **Thermal Safety**: If `ProcessInfo.processInfo.isLowPowerModeEnabled` or `.serious`/`.critical` thermal state activates, particle spawn density halves gracefully and haptics yield automatically without halting binaural audio.

---

## 6. Motion & UIKit Multi-Phase Haptics Choreography

### 6.1 Spring Choreography (`NieNieSpring`)
- `tactileSnap`: `.spring(response: 0.24, dampingFraction: 0.80)` — tool switches, button presses, bubble pop recoil.
- `drawer`: `.spring(response: 0.38, dampingFraction: 0.86)` — Vault drawer, Acoustics sheet, Monograph reveal.
- `shatterSlowMo`: `.spring(response: 0.62, dampingFraction: 0.88)` — dramatic fracture expansion, slow-motion shard bloom.
- `quickFade`: `.easeOut(duration: 0.20)` — subtle HUD hint crossfades and trial badge transitions.

### 6.2 Pure UIKit Multi-Phase Haptics (`NieNieHapticsEngine`)
Built **exclusively** on UIKit feedback generators (`UIImpactFeedbackGenerator`, `UISelectionFeedbackGenerator`, `UINotificationFeedbackGenerator`) to remain completely immune to audio-session XPC contention while the 44.1 kHz stereo binaural DSP runs concurrently with Spotify / Apple Music / podcasts:

| Method | Tactile Physical Moment | UIKit Generator & Intensity Curve | Cooldown Floor |
| :--- | :--- | :--- | :---: |
| `playStressTick(intensity:)` | Rising elastic compression before fracture | `soft` (`<= 0.55`) → `light` (`> 0.55`), `0.26 → 0.72` | `42 ms` |
| `playCrackSnap(hardness:)` | Sharp localized fissure splitting shell | `rigid` (`hardness > 0.58`) or `medium`, `0.42 → 0.92` | `38 ms` |
| `playShatterBurst(intensity:)` | Full-specimen catastrophic fracture | `heavy` (`0.65 → 1.00`) + trailing crisp `rigid` micro-echo | `110 ms` |
| `playKnifeSliceGrain(resistance:)` | Damascus blade shearing frost/soap/crumb | `light` / `medium` scaled by `resistance` (`0.28 → 0.80`) | `45 ms` |
| `playCarveCurlTick()` | Artisan gouge lifting curling ribbons | `selection` + delicate `light` (`0.28`) pulse | `52 ms` |
| `playBrassTap(hardness:)` | Antique brass spoon cracking hard crust | `rigid` (`0.46 → 0.94`) calibrated by crust hardness | `55 ms` |
| `playRollerRumbleTick(intensity:)` | Walnut roller crunching granular wave-front | `soft` (`<= 0.50`) → `medium` (`> 0.50`), `0.30 → 0.78` | `36 ms` |
| `playBubblePop(pitchNorm:)` | Individual membrane / berry / pod pop | `light` (high pitch) / `medium` (low pitch), `0.38 → 0.76` | `28 ms` |
| `playUnlockChime()` | Specimen unlock, Vault Pass, or Achievement | `UINotificationFeedbackGenerator(.success)` | `260 ms` |
| `playSelection()` | Tool, Studio, Theme, or Language toggle | `UISelectionFeedbackGenerator` | `20 ms` |

All methods strictly enforce `isEnabled && UIApplication.shared.applicationState == .active && !ProcessInfo.processInfo.isLowPowerModeEnabled` and finite-value input guards.

---

## 7. Explicit Anti-Patterns (Anti-Slop Bans)

1. **No Pure Black or Clinical White Canvases**: Strictly ban `#000000` and `#FFFFFF` backgrounds — always use calibrated `#0E0D10` Studio Obsidian or `#F6F3ED` Carrara Warm Stone.
2. **No AI Neon Glows or Gratuitous Gradient Text**: Ban purple/magenta/cyan outer glow boxes, rainbow buttons, and flashy casino particle flares.
3. **No Fake-Tech Chrome or Filler Copy**: Ban `SYS // 01`, `DSP // LIVE`, emojis in navigation chrome/headers, and empty copywriting clichés ("Seamless", "Elevate", "Unleash", "Next-Gen").
4. **No Dark-Pattern Monetization**: Never gate the core experience behind forced paywalls or ads. All **12 Free** specimens are infinitely playable forever with all compatible tools and studios; all **22 `\$0.99` Pro** specimens include a free **5-second live tactile preview**; **Restore Purchases** is one tap away.
5. **No Unsafe Concurrency or Banned iOS APIs**: Zero force unwraps (`!`), zero `try!`, zero `as!`, zero `UIScreen.main`, zero `.safeAreaInset`, zero `UITabBar.appearance`, zero audio-thread heap allocations or locks, and strictly `CA92.1` privacy compliance (zero tracking, zero third-party SDKs).
