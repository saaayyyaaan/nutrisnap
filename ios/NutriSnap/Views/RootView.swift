import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var store: NutriSnapStore?

    var body: some View {
        Group {
            if let store {
                if store.profile.hasOnboarded {
                    MainTabView()
                        .environment(store)
                } else {
                    OnboardingView()
                        .environment(store)
                }
            } else {
                Theme.bgGradient.ignoresSafeArea()
            }
        }
        .task {
            if store == nil {
                store = NutriSnapStore(context: context)
            }
        }
    }
}

struct AnalyzePayload: Identifiable {
    let id = UUID()
    let image: UIImage?
    let text: String
}

struct MainTabView: View {
    @Environment(NutriSnapStore.self) private var store
    @Environment(StoreViewModel.self) private var storeVM
    @State private var tab: AppTab = .today
    @State private var showCamera = false
    @State private var analyzePayload: AnalyzePayload?
    @State private var showPaywall = false
    @State private var paywallTriggeredByLimit = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .today: TodayView()
                case .me: MeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AmbientBackdrop())

            HStack {
                Spacer()
                BottomBar(tab: $tab)
                Spacer()
                CameraFAB(onTap: { handleAdd() })
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
        .fullScreenCover(isPresented: $showCamera) {
            MealCameraView(
                onCapture: { img in
                    showCamera = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        analyzePayload = AnalyzePayload(image: img, text: "")
                    }
                },
                onDescribe: { t in
                    showCamera = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        analyzePayload = AnalyzePayload(image: nil, text: t)
                    }
                },
                onCancel: { showCamera = false }
            )
        }
        .sheet(item: $analyzePayload) { payload in
            AddMealView(
                initialImage: payload.image,
                initialText: payload.text,
                autoAnalyze: true
            )
            .environment(store)
            .environment(storeVM)
            .presentationBackground(Color.white)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(store: storeVM, triggeredByLimit: paywallTriggeredByLimit)
                .presentationBackground(Color.white)
        }
    }

    private func handleAdd() {
        if storeVM.canScan {
            showCamera = true
        } else {
            paywallTriggeredByLimit = true
            showPaywall = true
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
    }
}

enum AppTab { case today, me }

struct CameraFAB: View {
    var onTap: () -> Void
    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onTap()
        } label: {
            Image(systemName: "camera.fill")
                .font(AppFont.heading(24, weight: .bold))
                .foregroundStyle(Theme.cream)
                .frame(width: 60, height: 60)
                .background(Theme.whiteGradient, in: .circle)
                .shadow(color: Color.black.opacity(0.25), radius: 14, y: 6)
        }
        .buttonStyle(.plain)
    }
}

struct BottomBar: View {
    @Binding var tab: AppTab

    var body: some View {
        HStack(spacing: 4) {
            barButton(.today, icon: "house.fill", label: "Today")
            barButton(.me, icon: "gearshape.fill", label: "Settings")
        }
        .padding(.horizontal, 10)
        .frame(height: 58)
        .background(glassBackground)
        .overlay(
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.9),
                            Color.white.opacity(0.35),
                            Color.white.opacity(0.55)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .overlay(
            Capsule()
                .strokeBorder(Color.black.opacity(0.06), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 20, y: 8)
        .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)
        .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    private var glassBackground: some View {
        if #available(iOS 26.0, *) {
            Capsule()
                .fill(.ultraThinMaterial)
                .glassEffect(.regular, in: .capsule)
                .overlay(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.35),
                                    Color.white.opacity(0.08)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .blendMode(.plusLighter)
                )
        } else {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.55),
                                    Color.white.opacity(0.18),
                                    Color.white.opacity(0.35)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .blendMode(.plusLighter)
                )
                .overlay(
                    Capsule()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.45), Color.clear],
                                center: .init(x: 0.5, y: -0.2),
                                startRadius: 0,
                                endRadius: 120
                            )
                        )
                        .blendMode(.plusLighter)
                )
        }
    }

    @ViewBuilder
    private func barButton(_ t: AppTab, icon: String, label: String) -> some View {
        let selected = tab == t
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { tab = t }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(AppFont.body(18, weight: .semibold))
                Text(label)
                    .font(AppFont.body(10, weight: .semibold))
            }
            .foregroundStyle(selected ? Theme.ink : Theme.inkSoft)
            .frame(width: 72, height: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
