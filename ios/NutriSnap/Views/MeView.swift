import SwiftUI
import SwiftData
import Charts
import AuthenticationServices

struct MeView: View {
    @Environment(NutriSnapStore.self) private var store
    @Environment(StoreViewModel.self) private var storeVM
    @Query(sort: \Meal.createdAt, order: .reverse) private var allMeals: [Meal]
    @Query(sort: \WeightEntry.date, order: .forward) private var weightEntries: [WeightEntry]

    @State private var showEditGoals = false
    @State private var showLogWeight = false
    @State private var showPaywall = false
    @State private var range: TimeRange = .sixMonths
    @State private var showDeleteConfirm = false
    @State private var showShareSheet = false

    enum TimeRange: String, CaseIterable, Identifiable {
        case ninetyDays = "90D"
        case sixMonths = "6M"
        case oneYear = "1Y"
        case all = "ALL"
        var id: String { rawValue }
        var days: Int? {
            switch self {
            case .ninetyDays: return 90
            case .sixMonths: return 182
            case .oneYear: return 365
            case .all: return nil
            }
        }
    }

    // MARK: Derived

    private var filteredWeights: [WeightEntry] {
        guard let days = range.days else { return weightEntries }
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        return weightEntries.filter { $0.date >= cutoff }
    }

    private var progressPercent: Int {
        let cur = store.profile.currentWeight
        let goal = store.profile.targetWeight
        let start = weightEntries.first?.weight ?? cur
        guard start != goal else { return 100 }
        let total = abs(start - goal)
        let done = abs(start - cur)
        let p = min(max(done / max(total, 0.0001), 0), 1)
        return Int((p * 100).rounded())
    }

    private var dailyAverageCalories: Int {
        let cal = Calendar.current
        let cutoff = cal.date(byAdding: .day, value: -7, to: .now) ?? .now
        let recent = allMeals.filter { $0.createdAt >= cutoff }
        var byDay: [Date: Double] = [:]
        for m in recent {
            let d = cal.startOfDay(for: m.createdAt)
            byDay[d, default: 0] += m.calories
        }
        guard !byDay.isEmpty else { return 0 }
        let avg = byDay.values.reduce(0, +) / Double(byDay.count)
        return Int(avg.rounded())
    }

    private var avgDelta: Int {
        let goal = store.profile.calorieGoal
        guard goal > 0 else { return 0 }
        return Int((Double(dailyAverageCalories) / goal * 100).rounded())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                premiumCard
                    .padding(.horizontal, 20)

                if !store.profile.isSignedInWithApple {
                    signInCard
                        .padding(.horizontal, 20)
                }

                weightCard
                    .padding(.horizontal, 20)

                weightProgressCard
                    .padding(.horizontal, 20)

                nutritionAveragesCard
                    .padding(.horizontal, 20)

                appActionsCard
                    .padding(.horizontal, 20)
                    .padding(.top, 4)

                appDetailsCard
                    .padding(.horizontal, 20)

                debugCard
                    .padding(.horizontal, 20)

                dangerZoneCard
                    .padding(.horizontal, 20)

                Color.clear.frame(height: 140)
            }
        }
        .background(Theme.cream.ignoresSafeArea())
        .sheet(isPresented: $showEditGoals) {
            EditGoalsView().environment(store)
        }
        .sheet(isPresented: $showLogWeight) {
            LogWeightSheet().environment(store)
                .presentationDetents([.height(320)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(store: storeVM, triggeredByLimit: false)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareMessage, Self.appStoreURL])
                .presentationDetents([.medium, .large])
        }
        .alert("Delete all account data?", isPresented: $showDeleteConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Delete Everything", role: .destructive) {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                store.deleteAllData()
            }
        } message: {
            Text("This permanently deletes your profile, meals, weight history and signs you out. This cannot be undone.")
        }
    }

    static let appStoreURL = URL(string: "https://apps.apple.com/app/nutrisnap/id6753116573")!
    private var shareMessage: String {
        "NutriSnap — snap a meal, get instant AI nutrition. Try it:"
    }

    // MARK: Sign-in prompt for guest users
    private var signInCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(AppFont.body(16, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.10), in: .circle)
                VStack(alignment: .leading, spacing: 2) {
                    Text("You're signed in as Guest")
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text("Sign in with Apple to back up your data.")
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
            }
            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName, .email]
            } onCompletion: { result in
                switch result {
                case .success(let auth):
                    if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                        if let fullName = credential.fullName {
                            let given = fullName.givenName ?? ""
                            let family = fullName.familyName ?? ""
                            let combined = "\(given) \(family)".trimmingCharacters(in: .whitespaces)
                            if !combined.isEmpty && store.profile.name.isEmpty {
                                store.profile.name = combined
                            }
                        }
                        store.profile.isSignedInWithApple = true
                        store.profile.appleUserEmail = credential.email
                        try? store.context.save()
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                case .failure:
                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                }
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 46)
            .clipShape(.capsule)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(red: 0.13, green: 0.13, blue: 0.15), Color(red: 0.06, green: 0.06, blue: 0.07)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            in: .rect(cornerRadius: 22)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    // MARK: App Actions (Share)
    private var appActionsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "square.and.arrow.up")
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(Theme.proteinPurple)
                Text("SHARE")
                    .font(AppFont.body(11, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                showShareSheet = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "square.and.arrow.up.fill")
                        .font(AppFont.body(13, weight: .bold))
                        .foregroundStyle(Theme.proteinPurple)
                        .frame(width: 32, height: 32)
                        .background(Theme.proteinPurple.opacity(0.14), in: .rect(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Share NutriSnap")
                            .font(AppFont.body(14, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Text("Send the App Store link to a friend")
                            .font(AppFont.body(12, weight: .medium))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(AppFont.body(11, weight: .bold))
                        .foregroundStyle(Theme.inkSoft.opacity(0.5))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 6)
        }
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    // MARK: Debug (Testing Only)
    private var debugCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "hammer.fill")
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(Theme.calorieOrange)
                Text("DEBUG - TESTING")
                    .font(AppFont.body(11, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                storeVM.debugDisablePremium()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "lock.rotation")
                        .font(AppFont.body(13, weight: .bold))
                        .foregroundStyle(Theme.calorieOrange)
                        .frame(width: 32, height: 32)
                        .background(Theme.calorieOrange.opacity(0.14), in: .rect(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Reset Premium & Free Scans")
                            .font(AppFont.body(14, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Text(storeVM.isPremium
                             ? "Currently PREMIUM · tap to revoke locally"
                             : "Currently FREE · \(storeVM.scansRemaining)/3 scans left · tap to reset")
                            .font(AppFont.body(12, weight: .medium))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(AppFont.body(11, weight: .bold))
                        .foregroundStyle(Theme.inkSoft.opacity(0.5))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 10)
        }
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.calorieOrange.opacity(0.25), lineWidth: 1))
    }

    // MARK: Danger Zone
    private var dangerZoneCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(Color(red: 0.96, green: 0.38, blue: 0.45))
                Text("ACCOUNT")
                    .font(AppFont.body(11, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Button {
                UISelectionFeedbackGenerator().selectionChanged()
                showDeleteConfirm = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trash.fill")
                        .font(AppFont.body(13, weight: .bold))
                        .foregroundStyle(Color(red: 0.96, green: 0.38, blue: 0.45))
                        .frame(width: 32, height: 32)
                        .background(Color(red: 0.96, green: 0.38, blue: 0.45).opacity(0.14), in: .rect(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Delete Account Data")
                            .font(AppFont.body(14, weight: .semibold))
                            .foregroundStyle(Color(red: 0.96, green: 0.38, blue: 0.45))
                        Text("Permanently remove profile, meals & history")
                            .font(AppFont.body(12, weight: .medium))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(AppFont.body(11, weight: .bold))
                        .foregroundStyle(Theme.inkSoft.opacity(0.5))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 10)
        }
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    // MARK: Premium Card

    @ViewBuilder
    private var premiumCard: some View {
        if storeVM.isPremium {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.00, green: 0.92, blue: 0.60),
                                    Color(red: 0.90, green: 0.55, blue: 0.10)
                                ],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 46, height: 46)
                    Image(systemName: "crown.fill")
                        .font(AppFont.body(19, weight: .bold))
                        .foregroundStyle(Color(red: 0.22, green: 0.13, blue: 0.02))
                }
                .shadow(color: Color(red: 1.0, green: 0.70, blue: 0.20).opacity(0.45), radius: 12, y: 4)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("Premium active")
                            .font(AppFont.body(16, weight: .bold))
                            .foregroundStyle(.white)
                        Text("PRO")
                            .font(AppFont.body(9, weight: .heavy))
                            .foregroundStyle(Color(red: 0.25, green: 0.15, blue: 0.02))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color(red: 1.0, green: 0.94, blue: 0.70), in: .capsule)
                    }
                    Text("Unlimited AI meal scans")
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .font(AppFont.body(22, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.94, blue: 0.70))
            }
            .padding(14)
            .background(
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0.62, green: 0.42, blue: 0.08), location: 0.0),
                        .init(color: Color(red: 0.82, green: 0.58, blue: 0.12), location: 0.45),
                        .init(color: Color(red: 0.48, green: 0.30, blue: 0.05), location: 1.0)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                in: .rect(cornerRadius: 22)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.92, blue: 0.60), Color(red: 0.70, green: 0.45, blue: 0.10)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
            )
            .shadow(color: Color(red: 0.95, green: 0.65, blue: 0.15).opacity(0.35), radius: 20, y: 8)
        } else {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                showPaywall = true
            } label: {
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.90, blue: 0.55), Color(red: 0.85, green: 0.55, blue: 0.10)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                        Image(systemName: "sparkles")
                            .font(AppFont.heading(20, weight: .bold))
                            .foregroundStyle(Color(red: 0.25, green: 0.15, blue: 0.02))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("Go Premium")
                                .font(AppFont.body(17, weight: .bold))
                                .foregroundStyle(.white)
                            Text("PRO")
                                .font(AppFont.body(9, weight: .heavy))
                                .foregroundStyle(Color(red: 0.25, green: 0.15, blue: 0.02))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color(red: 1.0, green: 0.92, blue: 0.60), in: .capsule)
                        }
                        Text(scanStatusText)
                            .font(AppFont.body(13, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.85))
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 6) {
                            Text("Unlock unlimited scans")
                                .font(AppFont.body(13, weight: .semibold))
                                .foregroundStyle(Color(red: 1.0, green: 0.94, blue: 0.70))
                            Image(systemName: "arrow.right")
                                .font(AppFont.body(11, weight: .bold))
                                .foregroundStyle(Color(red: 1.0, green: 0.94, blue: 0.70))
                        }
                        .padding(.top, 2)
                    }
                    Spacer()
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.62, green: 0.42, blue: 0.08), location: 0.0),
                            .init(color: Color(red: 0.82, green: 0.58, blue: 0.12), location: 0.45),
                            .init(color: Color(red: 0.48, green: 0.30, blue: 0.05), location: 1.0)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    in: .rect(cornerRadius: 22)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            LinearGradient(
                                colors: [Color(red: 1.0, green: 0.92, blue: 0.60), Color(red: 0.70, green: 0.45, blue: 0.10)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: Color(red: 0.95, green: 0.65, blue: 0.15).opacity(0.35), radius: 22, y: 10)
            }
            .buttonStyle(.plain)
        }
    }

    private var scanStatusText: String {
        let remaining = storeVM.scansRemaining
        if remaining <= 0 { return "You've used all 3 free scans." }
        return "\(remaining) of 3 free scans remaining."
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Settings")
                .font(AppFont.heading(34, weight: .bold))
                .foregroundStyle(Theme.ink)
            Spacer()
            Button { showEditGoals = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(AppFont.body(15, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 40, height: 40)
                    .background(Theme.card, in: .circle)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
            }
        }
    }

    // MARK: Profile Header Card (name at top)

    private var profileHeaderCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Theme.ink, Theme.accentSoft],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                Text(initial)
                    .font(AppFont.heading(22, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 3) {
                Text(store.profile.name.isEmpty ? "Friend" : store.profile.name)
                    .font(AppFont.heading(20, weight: .bold))
                    .foregroundStyle(Theme.ink)
                HStack(spacing: 6) {
                    Image(systemName: store.profile.goal.symbol)
                        .font(AppFont.body(10, weight: .bold))
                        .foregroundStyle(goalTint)
                    Text(store.profile.goal.rawValue)
                        .font(AppFont.body(12, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                    Text("·")
                        .foregroundStyle(Theme.inkSoft)
                    Text(store.profile.activity.rawValue)
                        .font(AppFont.body(12, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                }
            }

            Spacer()

            Button { showEditGoals = true } label: {
                Text("Edit")
                    .font(AppFont.body(13, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Theme.ink, in: .capsule)
            }
        }
        .padding(14)
        .background(.white, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.ink.opacity(0.05), lineWidth: 1))
    }

    private var goalTint: Color {
        switch store.profile.goal {
        case .lose: return Theme.calorieOrange
        case .maintain: return Theme.carbBlue
        case .gain: return Theme.proteinPurple
        }
    }

    // MARK: Weight + Streak Cards

    private var weightCard: some View {
        let current = store.profile.currentWeight
        let target = store.profile.targetWeight
        let toGoal = current - target
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showLogWeight = true
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weight")
                        .font(AppFont.body(12, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .tracking(0.6)
                        .textCase(.uppercase)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text(formatWeight(current))
                            .font(AppFont.heading(30, weight: .bold))
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                        Text("kg")
                            .font(AppFont.body(14, weight: .semibold))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    Text("Goal \(formatWeight(target)) kg · \(String(format: "%.1f", abs(toGoal))) to go")
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
                HStack(spacing: 5) {
                    Image(systemName: "plus")
                        .font(AppFont.body(11, weight: .bold))
                    Text("Log")
                        .font(AppFont.body(13, weight: .bold))
                }
                .foregroundStyle(Color.black)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Color.white.opacity(0.95), in: .capsule)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.13, green: 0.13, blue: 0.15), Color(red: 0.06, green: 0.06, blue: 0.07)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                in: .rect(cornerRadius: 22)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var streakCard: some View {
        let days = ["S","M","T","W","T","F","S"]
        let today = Calendar.current.component(.weekday, from: .now) - 1
        let completed = recentStreakDays()
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                ZStack {
                    Image(systemName: "flame.fill")
                        .font(AppFont.body(48))
                        .foregroundStyle(
                            LinearGradient(colors: [Color(red: 1.0, green: 0.72, blue: 0.25), Color(red: 0.97, green: 0.45, blue: 0.18)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                    Text("\(store.profile.streak)")
                        .font(AppFont.body(16, weight: .heavy))
                        .foregroundStyle(.white)
                        .offset(y: 8)
                }
                .frame(height: 54)
                Spacer()
            }
            .padding(.top, 4)

            Text("Day Streak")
                .font(AppFont.body(13, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .padding(.top, 2)

            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 3) {
                        Text(days[i])
                            .font(AppFont.body(9, weight: .bold))
                            .foregroundStyle(Theme.inkSoft)
                        Circle()
                            .fill(completed.contains(i) ? Theme.premiumAmber : Color.white.opacity(0.10))
                            .frame(width: 6, height: 6)
                            .overlay(
                                Circle()
                                    .stroke(i == today ? Theme.premiumAmber : Color.clear, lineWidth: 1.5)
                                    .scaleEffect(1.8)
                            )
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 8)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 160)
        .background(
            LinearGradient(
                colors: [Theme.calorieBg, Theme.calorieDeep],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            in: .rect(cornerRadius: 22)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.premiumAmber.opacity(0.25), lineWidth: 1))
        .shadow(color: Theme.premiumAmber.opacity(0.10), radius: 18, y: 6)
    }

    private func recentStreakDays() -> Set<Int> {
        let cal = Calendar.current
        var set: Set<Int> = []
        for m in allMeals {
            if cal.isDate(m.createdAt, equalTo: .now, toGranularity: .weekOfYear) {
                set.insert(cal.component(.weekday, from: m.createdAt) - 1)
            }
        }
        return set
    }

    // MARK: Weight Progress Chart

    private var weightProgressCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Weight Progress")
                    .font(AppFont.body(18, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "flag.fill")
                        .font(AppFont.body(10, weight: .bold))
                    Text("\(progressPercent)% of goal")
                        .font(AppFont.body(12, weight: .semibold))
                }
                .foregroundStyle(Theme.carbBlue)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Theme.carbBlue.opacity(0.12), in: .capsule)
            }

            chartView
                .frame(height: 170)

            HStack(spacing: 0) {
                ForEach(TimeRange.allCases) { r in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { range = r }
                    } label: {
                        Text(r.rawValue)
                            .font(AppFont.body(12, weight: .semibold))
                            .foregroundStyle(range == r ? Theme.cream : Theme.inkSoft)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                Group {
                                    if range == r {
                                        Capsule().fill(Theme.ink)
                                    }
                                }
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(Color.white.opacity(0.06), in: .capsule)

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(Theme.carbBlue)
                Text(encouragement)
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundStyle(Theme.carbBlue)
            }
        }
        .padding(16)
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    @ViewBuilder
    private var chartView: some View {
        let entries = filteredWeights
        if entries.isEmpty {
            emptyChart
        } else {
            Chart {
                ForEach(entries) { e in
                    LineMark(
                        x: .value("Date", e.date),
                        y: .value("Weight", e.weight)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color(red: 0.15, green: 0.70, blue: 0.48))
                    .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                }
                if let last = entries.last {
                    PointMark(
                        x: .value("Date", last.date),
                        y: .value("Weight", last.weight)
                    )
                    .foregroundStyle(Theme.ink)
                    .symbolSize(80)
                    .annotation(position: .top, alignment: .center, spacing: 6) {
                        VStack(spacing: 1) {
                            Text("\(formatWeight(last.weight)) kg")
                                .font(AppFont.body(11, weight: .bold))
                                .foregroundStyle(Theme.cream)
                            Text(last.date.formatted(.dateTime.month(.abbreviated).day().year()))
                                .font(AppFont.body(9, weight: .medium))
                                .foregroundStyle(Theme.cream.opacity(0.75))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Theme.ink, in: .rect(cornerRadius: 8))
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
                    AxisValueLabel()
                        .font(AppFont.body(10, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.06))
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                        .font(AppFont.body(10, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
        }
    }

    private var emptyChart: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(AppFont.body(24))
                .foregroundStyle(Theme.inkSoft.opacity(0.5))
            Text("Log your weight to see progress")
                .font(AppFont.body(12, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var encouragement: String {
        if weightEntries.isEmpty { return "Log your first weight to begin." }
        if progressPercent >= 80 { return "Great job! Consistency is key, and you're mastering it!" }
        if progressPercent >= 40 { return "You're on the right path — keep it up!" }
        return "Small steps, big changes. You've got this." 
    }

    // MARK: Nutrition Averages (7-day, all macros, goal-aware)

    private var dailyAverages: (cal: Double, p: Double, c: Double, f: Double) {
        let cal = Calendar.current
        let cutoff = cal.date(byAdding: .day, value: -7, to: .now) ?? .now
        let recent = allMeals.filter { $0.createdAt >= cutoff }
        var byDay: [Date: (Double, Double, Double, Double)] = [:]
        for m in recent {
            let d = cal.startOfDay(for: m.createdAt)
            var t = byDay[d] ?? (0, 0, 0, 0)
            t.0 += m.calories; t.1 += m.protein; t.2 += m.carbs; t.3 += m.fat
            byDay[d] = t
        }
        guard !byDay.isEmpty else { return (0, 0, 0, 0) }
        let n = Double(byDay.count)
        let sum = byDay.values.reduce((0.0, 0.0, 0.0, 0.0)) { a, b in (a.0+b.0, a.1+b.1, a.2+b.2, a.3+b.3) }
        return (sum.0/n, sum.1/n, sum.2/n, sum.3/n)
    }

    private var focusMacro: String {
        switch store.profile.goal {
        case .gain: return "protein"
        case .lose: return "calories"
        case .maintain: return "balance"
        }
    }

    private var goalBlurb: String {
        switch store.profile.goal {
        case .gain: return "Protein is your hero — aim to hit it every day."
        case .lose: return "Calories first, but keep protein strong to preserve muscle."
        case .maintain: return "Balance across all macros is the goal."
        }
    }

    private var nutritionAveragesCard: some View {
        let avg = dailyAverages
        let p = store.profile
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("7-DAY AVERAGE")
                        .font(AppFont.body(11, weight: .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .tracking(0.8)
                    Text("Your Nutrition")
                        .font(AppFont.body(18, weight: .bold))
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: store.profile.goal.symbol)
                        .font(AppFont.body(10, weight: .bold))
                    Text(store.profile.goal.rawValue)
                        .font(AppFont.body(11, weight: .semibold))
                }
                .foregroundStyle(goalTint)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(goalTint.opacity(0.12), in: .capsule)
            }

            macroRow(label: "Calories", unit: "kcal", value: avg.cal, goal: p.calorieGoal,
                     tint: Theme.calorieOrange, icon: "flame.fill",
                     highlight: focusMacro == "calories")
            macroRow(label: "Protein", unit: "g", value: avg.p, goal: p.proteinGoal,
                     tint: Theme.proteinPurple, icon: "bolt.heart.fill",
                     highlight: focusMacro == "protein")
            macroRow(label: "Carbs", unit: "g", value: avg.c, goal: p.carbGoal,
                     tint: Theme.carbBlue, icon: "leaf.fill",
                     highlight: false)
            macroRow(label: "Fat", unit: "g", value: avg.f, goal: p.fatGoal,
                     tint: Theme.fatGreen, icon: "drop.fill",
                     highlight: false)

            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(goalTint)
                Text(goalBlurb)
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
            }
            .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    private func macroRow(label: String, unit: String, value: Double, goal: Double,
                          tint: Color, icon: String, highlight: Bool) -> some View {
        let pct = goal > 0 ? min(value / goal, 1.0) : 0
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(tint)
                    .frame(width: 24, height: 24)
                    .background(tint.opacity(0.14), in: .circle)
                Text(label)
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.ink)
                if highlight {
                    Text("FOCUS")
                        .font(AppFont.body(9, weight: .heavy))
                        .foregroundStyle(tint)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(tint.opacity(0.15), in: .capsule)
                }
                Spacer()
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(Int(value.rounded()))")
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text("/ \(Int(goal)) \(unit)")
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule().fill(tint)
                        .frame(width: max(6, geo.size.width * pct))
                }
            }
            .frame(height: 6)
        }
    }

    // MARK: App Details

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    private var termsURL: URL { URL(string: "https://truth-painter-ecf.notion.site/Terms-Of-Service-349216fec84980f1a189da7dc1c4a8bd")! }
    private var privacyURL: URL { URL(string: "https://truth-painter-ecf.notion.site/Privacy-Policy-349216fec84980a192d4fba62a69c312")! }
    private var supportURL: URL { URL(string: "https://truth-painter-ecf.notion.site/NutriSnap-Support-349216fec8498026a436dbc210245343")! }

    private var appDetailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            legalCard
            aboutCard
        }
    }

    private var legalCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(Theme.carbBlue)
                Text("LEGAL & SUPPORT")
                    .font(AppFont.body(11, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 12)

            linkRow(url: termsURL, icon: "doc.text.fill", tint: Theme.carbBlue,
                    title: "Terms of Service", subtitle: "Read our terms and conditions")
            divider
            linkRow(url: privacyURL, icon: "lock.shield.fill", tint: Theme.fatGreen,
                    title: "Privacy Policy", subtitle: "How we handle your data")
            divider
            linkRow(url: supportURL, icon: "questionmark.circle.fill", tint: Theme.calorieOrange,
                    title: "Support & Help", subtitle: "Get help or contact us")

            Text("By using NutriSnap you agree to our Terms of Service and Privacy Policy.")
                .font(AppFont.body(11, weight: .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
        }
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("ABOUT")
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(Theme.inkSoft)
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 10)

            detailRow(icon: "sparkles", tint: Theme.proteinPurple,
                      title: "NutriSnap", subtitle: "AI-powered nutrition tracking")
            divider
            detailRow(icon: "info.circle.fill", tint: Theme.carbBlue,
                      title: "Version", subtitle: appVersion)

            Text("NutriSnap · Made with care by Sayan · \(Calendar.current.component(.year, from: .now))")
                .font(AppFont.body(11, weight: .medium))
                .foregroundStyle(Theme.inkSoft.opacity(0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .background(Theme.card, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
    }

    private func linkRow(url: URL, icon: String, tint: Color, title: String, subtitle: String) -> some View {
        Link(destination: url) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(AppFont.body(13, weight: .bold))
                    .foregroundStyle(tint)
                    .frame(width: 32, height: 32)
                    .background(tint.opacity(0.14), in: .rect(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(AppFont.body(14, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(subtitle)
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(Theme.inkSoft.opacity(0.6))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1).padding(.leading, 58)
    }

    private func detailRow(icon: String, tint: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(AppFont.body(13, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.14), in: .rect(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(AppFont.body(14, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(subtitle)
                    .font(AppFont.body(12, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(AppFont.body(11, weight: .bold))
                .foregroundStyle(Theme.inkSoft.opacity(0.5))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 11)
    }

    // MARK: Calories Card (legacy, unused)

    private var caloriesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Daily Average Calories")
                .font(AppFont.body(13, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .textCase(.uppercase)
                .tracking(0.6)

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(dailyAverageCalories)")
                    .font(AppFont.heading(44, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("cal")
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
                HStack(spacing: 2) {
                    Image(systemName: avgDelta >= 100 ? "arrow.up" : "arrow.down")
                        .font(AppFont.body(10, weight: .heavy))
                    Text("\(avgDelta)%")
                        .font(AppFont.body(13, weight: .bold))
                }
                .foregroundStyle(avgDelta >= 100 ? Theme.calorieOrange : Color(red: 0.15, green: 0.70, blue: 0.48))
                .padding(.leading, 4)
            }

            HStack(spacing: 14) {
                miniStat(label: "Streak", value: "\(store.profile.streak)", icon: "flame.fill", tint: Theme.calorieOrange)
                miniDivider
                miniStat(label: "Meals", value: "\(mealsToday)", icon: "fork.knife", tint: Color(red: 0.15, green: 0.70, blue: 0.48))
                miniDivider
                miniStat(label: "Logged", value: "\(allMeals.count)", icon: "book.fill", tint: Theme.proteinPurple)
            }
            .padding(.top, 6)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.ink.opacity(0.05), lineWidth: 1))
    }

    private var miniDivider: some View {
        Rectangle().fill(Theme.ink.opacity(0.08)).frame(width: 1, height: 28)
    }

    private var mealsToday: Int {
        let start = Calendar.current.startOfDay(for: .now)
        return allMeals.filter { $0.createdAt >= start }.count
    }

    private func miniStat(label: String, value: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(AppFont.body(11, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 22, height: 22)
                .background(tint.opacity(0.14), in: .circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(AppFont.body(14, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text(label)
                    .font(AppFont.body(10, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Profile Footer

    private var profileFooter: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Theme.ink)
                Text(initial)
                    .font(AppFont.body(16, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 1) {
                Text(store.profile.name.isEmpty ? "Friend" : store.profile.name)
                    .font(AppFont.body(15, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text("\(store.profile.goal.rawValue) · \(Int(store.profile.calorieGoal)) kcal")
                    .font(AppFont.body(12, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }

            Spacer()

            Button { showEditGoals = true } label: {
                Text("Edit")
                    .font(AppFont.body(13, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.white, in: .capsule)
                    .overlay(Capsule().stroke(Theme.ink.opacity(0.1), lineWidth: 1))
            }
        }
        .padding(12)
        .background(.white, in: .rect(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.ink.opacity(0.05), lineWidth: 1))
    }

    private var initial: String {
        let c = store.profile.name.first.map { String($0).uppercased() } ?? "N"
        return c
    }

    private func formatWeight(_ w: Double) -> String {
        let f = NumberFormatter()
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 1
        return f.string(from: NSNumber(value: w)) ?? "\(Int(w))"
    }
}

// MARK: - Log Weight Sheet

struct LogWeightSheet: View {
    @Environment(NutriSnapStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var weight: Double = 70

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("Log Weight")
                    .font(AppFont.heading(22, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text("Today, \(Date().formatted(.dateTime.month(.abbreviated).day()))")
                    .font(AppFont.body(13, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
            .padding(.top, 16)

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(weight, specifier: "%.1f")")
                    .font(AppFont.heading(56, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("kg")
                    .font(AppFont.body(20, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
            }

            Slider(value: $weight, in: 35...180, step: 0.1)
                .tint(.white)
                .padding(.horizontal, 24)

            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                store.logWeight(weight)
                dismiss()
            } label: {
                Text("Save")
                    .font(AppFont.body(16, weight: .bold))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color.white, in: .capsule)
            }
            .padding(.horizontal, 20)

            Spacer(minLength: 0)
        }
        .presentationDetents([.height(360)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.cream)
        .onAppear { weight = store.profile.currentWeight }
    }
}

// MARK: - Edit Goals (kept compact)

fileprivate func macroGoalRow(title: String, unit: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, tint: Color) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        HStack {
            HStack(spacing: 8) {
                Circle().fill(tint).frame(width: 8, height: 8)
                Text(title).font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            Text("\(Int(value.wrappedValue)) \(unit)").font(AppFont.body(17, weight: .bold)).foregroundStyle(Theme.ink).contentTransition(.numericText())
        }
        Slider(value: value, in: range, step: step).tint(tint)
    }
}

fileprivate func weightRow(title: String, value: Binding<Double>, tint: Color) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        HStack {
            Text(title).font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft)
            Spacer()
            Text("\(Int(value.wrappedValue)) kg").font(AppFont.body(17, weight: .bold)).foregroundStyle(Theme.ink).contentTransition(.numericText())
        }
        Slider(value: value, in: 35...180, step: 1).tint(tint)
    }
}

fileprivate let goalsOptionBg = LinearGradient(
    colors: [Color(red: 0.17, green: 0.17, blue: 0.20), Color(red: 0.10, green: 0.10, blue: 0.12)],
    startPoint: .top, endPoint: .bottom
)

fileprivate struct GoalsSectionCard<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(16)
            .background(goalsOptionBg, in: .rect(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.10), lineWidth: 1))
    }
}

struct EditGoalsView: View {
    static func bgFor(goal: DietGoal) -> LinearGradient {
        switch goal {
        case .lose: return LinearGradient(colors: [Color(red: 1.0, green: 0.92, blue: 0.93), Color(red: 1.0, green: 0.86, blue: 0.88)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .maintain: return LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.82), Color(red: 1.0, green: 0.89, blue: 0.74)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .gain: return LinearGradient(colors: [Color(red: 0.88, green: 0.97, blue: 0.88), Color(red: 0.78, green: 0.93, blue: 0.80)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    static func accentFor(goal: DietGoal) -> Color {
        switch goal {
        case .lose: return Color(red: 0.96, green: 0.38, blue: 0.45)
        case .maintain: return Color(red: 0.97, green: 0.45, blue: 0.18)
        case .gain: return Color(red: 0.20, green: 0.62, blue: 0.34)
        }
    }
    static func bgFor(activity: ActivityLevel) -> LinearGradient {
        switch activity {
        case .sedentary: return LinearGradient(colors: [Color(red: 0.96, green: 0.92, blue: 1.0), Color(red: 0.90, green: 0.84, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .light: return LinearGradient(colors: [Color(red: 0.90, green: 0.94, blue: 1.0), Color(red: 0.82, green: 0.89, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .moderate: return LinearGradient(colors: [Color(red: 0.88, green: 0.97, blue: 0.88), Color(red: 0.78, green: 0.93, blue: 0.80)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .intense: return LinearGradient(colors: [Color(red: 1.0, green: 0.95, blue: 0.82), Color(red: 1.0, green: 0.89, blue: 0.74)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
    static func accentFor(activity: ActivityLevel) -> Color {
        switch activity {
        case .sedentary: return Color(red: 0.54, green: 0.38, blue: 0.92)
        case .light: return Color(red: 0.28, green: 0.52, blue: 0.95)
        case .moderate: return Color(red: 0.20, green: 0.62, blue: 0.34)
        case .intense: return Color(red: 0.97, green: 0.45, blue: 0.18)
        }
    }

    @Environment(NutriSnapStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var goal: DietGoal = .maintain
    @State private var activity: ActivityLevel = .light
    @State private var calorieGoal: Double = 2000
    @State private var proteinGoal: Double = 140
    @State private var carbGoal: Double = 220
    @State private var fatGoal: Double = 70
    @State private var currentWeight: Double = 70
    @State private var targetWeight: Double = 68

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Goal").font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft).textCase(.uppercase)
                        VStack(spacing: 10) {
                            ForEach(DietGoal.allCases) { g in
                                SelectRow(selected: goal == g, title: g.rawValue, subtitle: g.subtitle, icon: g.symbol, iconColor: EditGoalsView.accentFor(goal: g)) {
                                    withAnimation(.spring) { goal = g }
                                }
                            }
                        }
                        Text("Activity").font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft).textCase(.uppercase).padding(.top, 8)
                        VStack(spacing: 10) {
                            ForEach(ActivityLevel.allCases) { a in
                                SelectRow(selected: activity == a, title: a.rawValue, subtitle: nil, icon: a.symbol, iconColor: EditGoalsView.accentFor(activity: a)) {
                                    withAnimation(.spring) { activity = a }
                                }
                            }
                        }
                        Text("Weight").font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft).textCase(.uppercase).padding(.top, 8)
                        GoalsSectionCard {
                            VStack(spacing: 12) {
                                weightRow(title: "Current", value: $currentWeight, tint: .white)
                                weightRow(title: "Target", value: $targetWeight, tint: .white)
                            }
                        }

                        Text("Daily targets").font(AppFont.body(13, weight: .semibold)).foregroundStyle(Theme.inkSoft).textCase(.uppercase).padding(.top, 8)
                        GoalsSectionCard {
                        VStack(spacing: 18) {
                            macroGoalRow(title: "Calories", unit: "kcal", value: $calorieGoal, range: 1200...3500, step: 50, tint: Theme.calorieOrange)
                            macroGoalRow(title: "Protein", unit: "g", value: $proteinGoal, range: 40...300, step: 5, tint: Theme.proteinPurple)
                            macroGoalRow(title: "Carbs", unit: "g", value: $carbGoal, range: 40...500, step: 5, tint: Theme.carbGreen)
                            macroGoalRow(title: "Fat", unit: "g", value: $fatGoal, range: 20...200, step: 5, tint: Theme.fatGreen)
                            Button {
                                let p = store.profile
                                let backup = (p.calorieGoal, p.proteinGoal, p.carbGoal, p.fatGoal)
                                p.goal = goal; p.activity = activity
                                p.currentWeight = currentWeight; p.targetWeight = targetWeight
                                p.recalcTargets()
                                calorieGoal = p.calorieGoal
                                proteinGoal = p.proteinGoal
                                carbGoal = p.carbGoal
                                fatGoal = p.fatGoal
                                (p.calorieGoal, p.proteinGoal, p.carbGoal, p.fatGoal) = backup
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "wand.and.stars")
                                    Text("Auto-calculate")
                                }
                                .font(AppFont.body(14, weight: .semibold))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.whiteGradient, in: .capsule)
                            }
                        }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() }.tint(Theme.ink) }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        store.profile.goal = goal
                        store.profile.activity = activity
                        store.profile.currentWeight = currentWeight
                        store.profile.targetWeight = targetWeight
                        store.profile.recalcTargets()
                        store.profile.calorieGoal = calorieGoal
                        store.profile.proteinGoal = proteinGoal
                        store.profile.carbGoal = carbGoal
                        store.profile.fatGoal = fatGoal
                        try? store.context.save()
                        dismiss()
                    }
                    .fontWeight(.semibold).tint(Theme.ink)
                }
            }
            .onAppear {
                goal = store.profile.goal
                activity = store.profile.activity
                calorieGoal = store.profile.calorieGoal
                proteinGoal = store.profile.proteinGoal
                carbGoal = store.profile.carbGoal
                fatGoal = store.profile.fatGoal
                currentWeight = store.profile.currentWeight
                targetWeight = store.profile.targetWeight
            }
        }
    }
}
