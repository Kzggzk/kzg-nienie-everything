# NieNie Everything: 3D ASMR Privacy Policy

**Effective Date:** December 27, 2026  
**Developer:** Fang Bao / KZG Studio (Apple Developer Team `M28HS2882B`)  
**Bundle Identifiers:** `com.kzg.nienie` · `com.kzg.nienie.widget`

## 1. Zero Personal Data Collection

NieNie Everything: 3D ASMR (`com.kzg.nienie`) is built with a strict privacy-first, offline-first architecture:

- **No Account or Sign-In Required:** You never need to create an account, sign in, or provide your name, email address, phone number, or location.
- **Zero Tracking & Zero Ads:** NieNie Everything contains no advertising SDKs, no third-party analytics or crash-reporting SDKs, and no cross-app tracking identifiers (`IDFA`). Our App Privacy declaration is **Data Not Collected** (`NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []`).
- **On-Device 3D & Binaural Audio Engine:** All 3D rendering, tactile fracture physics, and 44.1 kHz stereo binaural audio synthesis run 100% locally on your device. None of your tactile sessions, audio preferences, favorites, or history are transmitted to any external server.

## 2. On-Device Storage Only (`CA92.1`)

Your language and theme settings, audio mixer levels, graphics and thermal preset, unlocked specimen entitlements, achievements, local crush archive (capped at 500 records on-device), and lightweight WidgetKit snapshots are stored exclusively on your device using standard iOS `UserDefaults` (declared strictly under Apple Required Reason API `CA92.1`) and sandboxed local app storage.

You can reset all local progress and preferences at any time inside **Settings -> Reset Progress**, or permanently delete all local data by uninstalling the app.

## 3. Optional In-App Purchases (Apple StoreKit 2)

NieNie Everything offers 12 completely free specimens and optional one-time Non-Consumable in-app purchases (22 individual specimens or the All-Access Vault Pass). All payment processing, purchase verification, and purchase restoration are handled directly by Apple through native StoreKit 2. The developer never receives, accesses, or stores your Apple ID, payment card details, or billing address.

## 4. Photo Library Write-Only Access

Only when you explicitly tap **Save to Photos** to export a rendered ASMR Session Monograph PNG card will iOS prompt for add-only Photo Library permission (`NSPhotoLibraryAddUsageDescription`). NieNie Everything never requests read access and cannot view, scan, or access your existing photos.

## 5. Children's Privacy

Because NieNie Everything collects no personal data from any user, it does not knowingly or unknowingly collect personal information from children.

## 6. Changes to This Policy

If this Privacy Policy is updated in a future release, the revised policy and updated effective date will be published alongside the app update and on our legal support site.

## 7. Contact

For privacy questions or compliance inquiries, contact the developer at:  
**Email:** [baofang4@gmail.com](mailto:baofang4@gmail.com)  
**Support Page:** [https://kzggzk.github.io/kzg-apps-legal/nienie/support.html](https://kzggzk.github.io/kzg-apps-legal/nienie/support.html)
