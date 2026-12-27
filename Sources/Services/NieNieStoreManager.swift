import Combine
import Foundation
import StoreKit

// MARK: - Thread-Safe Task Cancellation Box (Swift 6 Strict Concurrency Clean)

private final class StoreListenerTaskBox: @unchecked Sendable {
    private let lock = NSLock()
    private var task: Task<Void, Never>?

    func replace(with newTask: Task<Void, Never>?) {
        lock.lock()
        let previous = task
        task = newTask
        lock.unlock()
        previous?.cancel()
    }

    func cancel() {
        replace(with: nil)
    }
}

// MARK: - StoreKit 2 Monetization Manager

/// Ethical, zero-subscription StoreKit 2 non-consumable manager for **捏捏万物 · NieNie Everything (`com.kzg.nienie`)**.
///
/// Cold-Start & Test Guarantees:
/// - **Strictly zero StoreKit network calls in `init()`**: products load lazily via `loadProductsIfNeeded()`
///   only when the user opens the Specimen Vault or Paywall.
/// - **Offline & Simulator fallback**: `formattedPrice(for:fallbackUSD:)` renders live localized
///   `product.displayPrice` when fetched, falling back cleanly to `TactilePhysicsEngine.formatPriceUSD(_:)`
///   (`"$0.99"` / `"$4.99"`).
/// - **Verified non-consumables only**: 22 optional `$0.99` specimens + 1 `$4.99` All-Access Vault Pass
///   (`com.kzg.nienie.vault.all`), verified via `VerificationResult.verified` and cleanly finished.
@MainActor
public final class NieNieStoreManager: ObservableObject {

    public enum PurchaseOutcome: Equatable, Sendable {
        case purchased(productID: String)
        case userCancelled
        case pending
        case failed(String)
    }

    @Published public private(set) var productsByID: [String: Product] = [:]
    @Published public private(set) var isLoadingProducts: Bool = false
    @Published public private(set) var isPurchasing: Bool = false
    @Published public private(set) var lastErrorMessage: String?

    private let listenerTaskBox = StoreListenerTaskBox()

    /// Zero-network initializer so cold launch and headless XCTests never trigger StoreKit requests.
    public init() {}

    deinit {
        listenerTaskBox.cancel()
    }

    // MARK: - Transaction Updates Listener

    /// Observes `Transaction.updates` for Ask-to-Buy approvals, interrupted purchases, and cross-device syncs.
    public func startTransactionListener(
        onVerifiedEntitlement: @escaping @MainActor @Sendable (String) -> Void
    ) {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        let task = Task(priority: .utility) { @MainActor in
            for await verificationResult in Transaction.updates {
                if Task.isCancelled {
                    break
                }
                switch verificationResult {
                case .verified(let transaction):
                    let productID = transaction.productID
                    let isRevoked = transaction.revocationDate != nil
                    await transaction.finish()
                    if isRevoked == false, validSKUs.contains(productID) {
                        onVerifiedEntitlement(productID)
                    }
                case .unverified:
                    break
                }
            }
        }
        listenerTaskBox.replace(with: task)
    }

    /// Cancels the active `Transaction.updates` listener task if running.
    public func stopTransactionListener() {
        listenerTaskBox.cancel()
    }

    // MARK: - Lazy Product Loading & Price Formatting

    /// Lazily fetches all 23 non-consumable StoreKit 2 products (`22 × $0.99` + `1 × $4.99`).
    public func loadProductsIfNeeded() async {
        guard productsByID.isEmpty, isLoadingProducts == false else {
            return
        }
        isLoadingProducts = true
        lastErrorMessage = nil
        defer { isLoadingProducts = false }

        do {
            let fetched = try await Product.products(for: NieNieCatalog.allIAPProductIDs)
            var mapped: [String: Product] = [:]
            mapped.reserveCapacity(fetched.count)
            for product in fetched {
                mapped[product.id] = product
            }
            productsByID = mapped
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    /// Returns live StoreKit localized `displayPrice` when loaded, or deterministic USD fallback offline/in Simulator.
    public func formattedPrice(for productID: String, fallbackUSD: Double) -> String {
        if let product = productsByID[productID], product.displayPrice.isEmpty == false {
            return product.displayPrice
        }
        return TactilePhysicsEngine.formatPriceUSD(fallbackUSD)
    }

    // MARK: - Purchase & Restore Flows

    /// Purchases a verified non-consumable product by ID (`com.kzg.nienie.item.<id>` or `com.kzg.nienie.vault.all`).
    public func purchase(productID: String) async -> PurchaseOutcome {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        guard validSKUs.contains(productID) else {
            let message = "Unknown StoreKit product identifier: \(productID)"
            lastErrorMessage = message
            return .failed(message)
        }

        guard isPurchasing == false else {
            let message = "Another purchase is already in progress."
            lastErrorMessage = message
            return .failed(message)
        }

        isPurchasing = true
        lastErrorMessage = nil
        defer { isPurchasing = false }

        if productsByID[productID] == nil {
            await loadProductsIfNeeded()
        }

        var targetProduct = productsByID[productID]
        if targetProduct == nil {
            do {
                let singleFetch = try await Product.products(for: [productID])
                for item in singleFetch {
                    productsByID[item.id] = item
                }
                targetProduct = productsByID[productID]
            } catch {
                let message = error.localizedDescription
                lastErrorMessage = message
                return .failed(message)
            }
        }

        guard let product = targetProduct else {
            let message = "Product is currently unavailable from the App Store."
            lastErrorMessage = message
            return .failed(message)
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    let verifiedID = transaction.productID
                    await transaction.finish()
                    if transaction.revocationDate != nil {
                        let message = "Transaction was revoked."
                        lastErrorMessage = message
                        return .failed(message)
                    }
                    return .purchased(productID: verifiedID)
                case .unverified(_, let verificationError):
                    let message = verificationError.localizedDescription
                    lastErrorMessage = message
                    return .failed(message)
                }
            case .userCancelled:
                return .userCancelled
            case .pending:
                return .pending
            @unknown default:
                let message = "Unexpected App Store purchase state."
                lastErrorMessage = message
                return .failed(message)
            }
        } catch {
            let message = error.localizedDescription
            lastErrorMessage = message
            return .failed(message)
        }
    }

    /// Syncs with the App Store (`AppStore.sync()`) and returns all currently verified non-consumable product IDs.
    public func restorePurchases() async -> Set<String> {
        guard isPurchasing == false else {
            return []
        }

        isPurchasing = true
        lastErrorMessage = nil
        defer { isPurchasing = false }

        do {
            try await AppStore.sync()
        } catch {
            lastErrorMessage = error.localizedDescription
        }

        let restored = await currentVerifiedEntitlements()
        if restored.isEmpty == false {
            lastErrorMessage = nil
        }
        return restored
    }

    /// Reads verified on-device `Transaction.currentEntitlements` without prompting for App Store credentials.
    public func currentVerifiedEntitlements() async -> Set<String> {
        let validSKUs = Set(NieNieCatalog.allIAPProductIDs)
        var verifiedIDs = Set<String>()

        for await verification in Transaction.currentEntitlements {
            if case .verified(let transaction) = verification,
               transaction.revocationDate == nil,
               validSKUs.contains(transaction.productID) {
                verifiedIDs.insert(transaction.productID)
            }
        }
        return verifiedIDs
    }
}
