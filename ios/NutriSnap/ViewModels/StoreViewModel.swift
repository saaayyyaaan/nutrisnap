import Foundation
import Observation
import RevenueCat
import SwiftUI

enum PlanKind: String {
    case monthly
    case annual
}

struct PlanOption: Identifiable, Equatable {
    let id: String
    let kind: PlanKind
    let package: Package?
    let storeProduct: StoreProduct

    static func == (lhs: PlanOption, rhs: PlanOption) -> Bool {
        lhs.id == rhs.id
    }
}

@Observable
@MainActor
final class StoreViewModel {
    static let freeScanLimit = 3
    static let monthlyProductID = "nutrisnap_premium_monthly"
    static let annualProductID = "nutrisnap_premium_annual"

    var offerings: Offerings?
    var plans: [PlanOption] = []
    var isPremium: Bool = false
    var isLoadingOfferings: Bool = false
    var isPurchasing: Bool = false
    var error: String?

    var scansUsed: Int = KeychainScanCounter.read()

    var scansRemaining: Int {
        max(0, Self.freeScanLimit - scansUsed)
    }

    var canScan: Bool {
        isPremium || scansRemaining > 0
    }

    init() {
        Task { await listenForUpdates() }
        Task { await fetchOfferings() }
        Task { await checkStatus() }
    }

    private func listenForUpdates() async {
        for await info in Purchases.shared.customerInfoStream {
            self.isPremium = info.entitlements["premium"]?.isActive == true
        }
    }

    func fetchOfferings() async {
        isLoadingOfferings = true
        defer { isLoadingOfferings = false }
        do {
            let fetched = try await Purchases.shared.offerings()
            self.offerings = fetched

            var collected: [PlanOption] = []
            var seenProductIDs = Set<String>()

            if let current = fetched.current {
                for pkg in current.availablePackages {
                    let pid = pkg.storeProduct.productIdentifier
                    let kind: PlanKind
                    switch pkg.packageType {
                    case .annual: kind = .annual
                    case .monthly: kind = .monthly
                    default:
                        if pid == Self.annualProductID { kind = .annual }
                        else if pid == Self.monthlyProductID { kind = .monthly }
                        else { continue }
                    }
                    collected.append(PlanOption(id: pid, kind: kind, package: pkg, storeProduct: pkg.storeProduct))
                    seenProductIDs.insert(pid)
                }
            }

            let requiredIDs = [Self.monthlyProductID, Self.annualProductID]
            let missing = requiredIDs.filter { !seenProductIDs.contains($0) }
            if !missing.isEmpty {
                let products = await Purchases.shared.products(missing)
                for product in products {
                    let kind: PlanKind = product.productIdentifier == Self.annualProductID ? .annual : .monthly
                    collected.append(PlanOption(id: product.productIdentifier, kind: kind, package: nil, storeProduct: product))
                }
            }

            collected.sort { a, b in a.kind == .annual && b.kind != .annual }
            self.plans = collected
        } catch {
            self.error = error.localizedDescription
        }
    }

    func checkStatus() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            isPremium = info.entitlements["premium"]?.isActive == true
        } catch {
            // silent
        }
    }

    func purchase(plan: PlanOption) async -> Bool {
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            if let package = plan.package {
                let result = try await Purchases.shared.purchase(package: package)
                if !result.userCancelled {
                    isPremium = result.customerInfo.entitlements["premium"]?.isActive == true
                    return isPremium
                }
            } else {
                let result = try await Purchases.shared.purchase(product: plan.storeProduct)
                if !result.userCancelled {
                    isPremium = result.customerInfo.entitlements["premium"]?.isActive == true
                    return isPremium
                }
            }
        } catch ErrorCode.purchaseCancelledError {
            // ignore
        } catch ErrorCode.paymentPendingError {
            // ignore
        } catch {
            self.error = error.localizedDescription
        }
        return false
    }

    func restore() async {
        do {
            let info = try await Purchases.shared.restorePurchases()
            isPremium = info.entitlements["premium"]?.isActive == true
            if !isPremium {
                self.error = "No previous purchases were found on this Apple ID."
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Record a successful AI meal scan. Persists to Keychain (survives app deletion).
    func recordScan() {
        guard !isPremium else { return }
        scansUsed = KeychainScanCounter.increment()
    }

    /// DEBUG: Locally disable premium so paywall re-appears. Does NOT refund or cancel an actual subscription.
    func debugDisablePremium() {
        isPremium = false
        KeychainScanCounter.reset()
        scansUsed = 0
    }
}
