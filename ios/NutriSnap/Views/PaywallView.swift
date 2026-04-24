import SwiftUI
import RevenueCat

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    var store: StoreViewModel
    var triggeredByLimit: Bool = false

    @State private var selected: PlanOption?
    @State private var appeared = false

    private var ink: Color { Theme.ink }
    private var inkSoft: Color { Theme.inkSoft }
    private var bg: Color { Theme.cream }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    hero
                        .padding(.top, 10)
                    valueProps
                        .padding(.horizontal, 22)
                        .padding(.top, 18)
                    plans
                        .padding(.horizontal, 22)
                        .padding(.top, 20)
                    legalInfoSection
                        .padding(.horizontal, 22)
                        .padding(.top, 20)
                    Color.clear.frame(height: 220)
                }
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 0) {
                Spacer()
                bottomBar
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(AppFont.body(14, weight: .bold))
                    .foregroundStyle(ink)
                    .frame(width: 36, height: 36)
                    .background(Theme.card, in: .circle)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
            }
            .padding(.top, 14)
            .padding(.trailing, 18)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) { appeared = true }
            selectDefaultIfNeeded()
        }
        .onChange(of: store.plans) { _, _ in
            selectDefaultIfNeeded()
        }
        .onChange(of: store.isPremium) { _, newValue in
            if newValue { dismiss() }
        }
        .alert("Something went wrong", isPresented: .init(
            get: { store.error != nil },
            set: { if !$0 { store.error = nil } })
        ) {
            Button("OK") { store.error = nil }
        } message: {
            Text(store.error ?? "")
        }
    }

    private var hero: some View {
        VStack(spacing: 18) {
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(Color.black.opacity(0.08 - Double(i) * 0.02), lineWidth: 1.5)
                        .frame(width: 140 + CGFloat(i * 44), height: 140 + CGFloat(i * 44))
                        .scaleEffect(appeared ? 1 : 0.6)
                        .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(Double(i) * 0.08), value: appeared)
                }
                AppLogoMark(size: 116)
                    .symbolEffect(.pulse, options: .repeating)
            }
            .frame(height: 200)

            VStack(spacing: 8) {
                Text(triggeredByLimit ? "You've used your\n3 free scans" : "Unlock Unlimited\nAI Scans")
                    .font(AppFont.heading(32, weight: .bold))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .lineSpacing(-2)
                Text(triggeredByLimit
                     ? "Upgrade to keep scanning meals without limits."
                     : "Go beyond 3 free scans and track every meal you want.")
                    .font(AppFont.body(15))
                    .foregroundStyle(inkSoft)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
        }
    }

    private var valueProps: some View {
        VStack(spacing: 10) {
            prop(icon: "infinity", title: "Unlimited AI scans", subtitle: "Snap or describe as many meals as you like.")
            prop(icon: "camera.fill", title: "No daily scan limits", subtitle: "Free plan stops at 3 scans — Premium never does.")
            prop(icon: "sparkles", title: "Scan with confidence", subtitle: "Track every meal without running out of scans.")
            prop(icon: "heart.fill", title: "Support the app", subtitle: "Your subscription keeps NutriSnap growing.")
        }
    }

    private func prop(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle().fill(Theme.whiteGradient)
                Image(systemName: icon)
                    .font(AppFont.body(16, weight: .bold))
                    .foregroundStyle(Theme.cream)
            }
            .frame(width: 42, height: 42)
            .shadow(color: Color.black.opacity(0.18), radius: 6, y: 3)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(ink)
                Text(subtitle)
                    .font(AppFont.body(13))
                    .foregroundStyle(inkSoft)
            }
            Spacer()
        }
    }

    private var plans: some View {
        VStack(spacing: 10) {
            if !store.plans.isEmpty {
                ForEach(store.plans) { plan in
                    planRow(plan)
                }
            } else if store.isLoadingOfferings {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else {
                Text("Plans are unavailable right now.")
                    .font(AppFont.body(14))
                    .foregroundStyle(inkSoft)
                    .padding(.vertical, 20)
            }
        }
    }

    private func selectDefaultIfNeeded() {
        if selected == nil {
            selected = store.plans.first(where: { $0.kind == .annual }) ?? store.plans.first
        }
    }

    private func planRow(_ plan: PlanOption) -> some View {
        let isSelected = selected?.id == plan.id
        let isAnnual = plan.kind == .annual
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                selected = plan
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.clear : Color.black.opacity(0.25), lineWidth: 2)
                        .background(
                            Circle().fill(isSelected ? AnyShapeStyle(Theme.whiteGradient) : AnyShapeStyle(Color.clear))
                        )
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(AppFont.body(11, weight: .heavy))
                            .foregroundStyle(Theme.cream)
                    }
                }
                .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(planTitle(plan))
                            .font(AppFont.body(17, weight: .bold))
                            .foregroundStyle(ink)
                        if isAnnual {
                            Text("BEST VALUE")
                                .font(AppFont.body(9, weight: .heavy))
                                .foregroundStyle(Theme.cream)
                                .padding(.horizontal, 7).padding(.vertical, 3)
                                .background(Theme.whiteGradient, in: .capsule)
                        }
                    }
                    Text(planSubtitle(plan))
                        .font(AppFont.body(13))
                        .foregroundStyle(inkSoft)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(plan.storeProduct.localizedPriceString)
                        .font(AppFont.body(17, weight: .bold))
                        .foregroundStyle(ink)
                    Text(perUnit(plan))
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(inkSoft)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 16)
            .glossyCard(
                cornerRadius: 22,
                gradient: (isSelected && isAnnual) ? Theme.goldGlossGradient : Theme.silverGlossGradient,
                accent: (isSelected && isAnnual) ? Theme.goldGlossAccent : (isSelected ? Theme.ink : Theme.silverGlossAccent),
                highlightOpacity: isSelected ? 0.38 : 0.28,
                shadowOpacity: (isSelected && isAnnual) ? 0.18 : (isSelected ? 0.12 : 0.06),
                shadowRadius: isSelected ? 14 : 8
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        (isSelected && isAnnual)
                            ? AnyShapeStyle(LinearGradient(colors: [Theme.goldGlossAccent.opacity(0.85), Color(red: 0.78, green: 0.58, blue: 0.18).opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            : (isSelected ? AnyShapeStyle(Theme.ink.opacity(0.55)) : AnyShapeStyle(Color.clear)),
                        lineWidth: isSelected ? 1.8 : 0
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func planTitle(_ p: PlanOption) -> String {
        switch p.kind {
        case .annual: return "Yearly"
        case .monthly: return "Monthly"
        }
    }

    private func planSubtitle(_ p: PlanOption) -> String {
        switch p.kind {
        case .annual: return "Billed yearly · save with Premium"
        case .monthly: return "Billed monthly · cancel anytime"
        }
    }

    private func perUnit(_ p: PlanOption) -> String {
        switch p.kind {
        case .annual: return "per year"
        case .monthly: return "per month"
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            Button {
                guard let plan = selected else { return }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                Task { _ = await store.purchase(plan: plan) }
            } label: {
                ZStack {
                    if store.isPurchasing {
                        ProgressView().tint(Color.white)
                    } else {
                        Text(ctaText)
                            .font(AppFont.body(17, weight: .bold))
                            .foregroundStyle(Color.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Theme.whiteGradient, in: .capsule)
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.22), Color.white.opacity(0.04)],
                                startPoint: .top, endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
                .overlay(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.18), Color.clear],
                                startPoint: .top, endPoint: .center
                            )
                        )
                        .blendMode(.plusLighter)
                        .allowsHitTesting(false)
                )
                .shadow(color: Color.black.opacity(0.28), radius: 16, y: 8)
                .opacity(selected == nil ? 0.5 : 1)
            }
            .disabled(selected == nil || store.isPurchasing)

            HStack(spacing: 18) {
                Button("Restore") {
                    Task { await store.restore() }
                }
                .font(AppFont.body(13, weight: .semibold))
                .foregroundStyle(inkSoft)

                Text("·")
                    .foregroundStyle(inkSoft.opacity(0.5))

                Text("Cancel anytime")
                    .font(AppFont.body(13, weight: .medium))
                    .foregroundStyle(inkSoft)
            }

            HStack(spacing: 10) {
                Link("Terms", destination: Self.termsURL)
                Text("·").foregroundStyle(inkSoft.opacity(0.5))
                Link("Privacy", destination: Self.privacyURL)
                Text("·").foregroundStyle(inkSoft.opacity(0.5))
                Link("EULA", destination: Self.eulaURL)
            }
            .font(AppFont.body(11, weight: .semibold))
            .foregroundStyle(inkSoft)

            Text("Auto-renews until canceled. Subject to Apple's Terms.")
                .font(AppFont.body(10))
                .foregroundStyle(inkSoft.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 26)
        .background(
            LinearGradient(
                colors: [bg.opacity(0), bg, bg],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private var ctaText: String {
        guard let plan = selected else { return "Continue" }
        return plan.kind == .annual ? "Start Yearly" : "Start Monthly"
    }

    static let termsURL = URL(string: "https://truth-painter-ecf.notion.site/Terms-Of-Service-349216fec84980f1a189da7dc1c4a8bd")!
    static let privacyURL = URL(string: "https://truth-painter-ecf.notion.site/Privacy-Policy-349216fec84980a192d4fba62a69c312")!
    static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    static let supportURL = URL(string: "https://truth-painter-ecf.notion.site/NutriSnap-Support-349216fec8498026a436dbc210245343")!

    private var legalInfoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SUBSCRIPTION DETAILS")
                .font(AppFont.body(11, weight: .heavy))
                .foregroundStyle(inkSoft)
                .tracking(0.9)

            VStack(alignment: .leading, spacing: 10) {
                infoLine(icon: "arrow.triangle.2.circlepath", title: "Auto-renewing", body: "Your subscription renews automatically at the end of each billing period unless canceled at least 24 hours before the end of the current period.")
                infoLine(icon: "creditcard.fill", title: "Payment", body: "Payment is charged to your Apple ID at purchase confirmation.")
                infoLine(icon: "xmark.circle.fill", title: "Cancel anytime", body: "Manage or cancel in Settings › Apple ID › Subscriptions. Cancellation stops the next renewal — current period stays active.")
                infoLine(icon: "arrow.uturn.backward.circle.fill", title: "Refunds", body: "Refund requests are handled by Apple via reportaproblem.apple.com in accordance with Apple's standard refund policy.")
            }
            .padding(14)
            .glossyCard(cornerRadius: 18, highlightOpacity: 0.26, shadowOpacity: 0.05, shadowRadius: 8)

            VStack(spacing: 8) {
                HStack(spacing: 14) {
                    Link(destination: Self.termsURL) {
                        legalPill(icon: "doc.text.fill", label: "Terms of Use")
                    }
                    Link(destination: Self.privacyURL) {
                        legalPill(icon: "lock.shield.fill", label: "Privacy Policy")
                    }
                }
                HStack(spacing: 14) {
                    Link(destination: Self.eulaURL) {
                        legalPill(icon: "checkmark.shield.fill", label: "EULA")
                    }
                    Link(destination: URL(string: "https://reportaproblem.apple.com")!) {
                        legalPill(icon: "arrow.uturn.backward.circle.fill", label: "Request Refund")
                    }
                }
                Link(destination: Self.supportURL) {
                    legalPill(icon: "questionmark.circle.fill", label: "Support")
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func infoLine(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(AppFont.body(12, weight: .bold))
                .foregroundStyle(Theme.cream)
                .frame(width: 22, height: 22)
                .background(Theme.whiteGradient, in: .circle)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.body(13, weight: .bold))
                    .foregroundStyle(ink)
                Text(body)
                    .font(AppFont.body(12, weight: .medium))
                    .foregroundStyle(inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    private func legalPill(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(AppFont.body(11, weight: .bold))
            Text(label)
                .font(AppFont.body(12, weight: .semibold))
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(Theme.card, in: .capsule)
        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
    }
}
