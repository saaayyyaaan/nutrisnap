import SwiftUI
import PhotosUI

struct AddMealView: View {
    @Environment(NutriSnapStore.self) private var store
    @Environment(StoreViewModel.self) private var storeVM
    @Environment(\.dismiss) private var dismiss

    let initialImage: UIImage?
    let initialText: String
    let autoAnalyze: Bool

    enum Phase: Equatable {
        case input
        case analyzing
        case result
        case failed
    }

    @State private var mode: Mode
    @State private var text: String
    @State private var image: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var result: NutritionResult?
    @State private var errorMessage: String?
    @State private var showCamera = false
    @State private var didBootstrap = false
    @State private var phase: Phase

    init(initialImage: UIImage? = nil, initialText: String = "", autoAnalyze: Bool = false) {
        self.initialImage = initialImage
        self.initialText = initialText
        self.autoAnalyze = autoAnalyze
        let hasInput = initialImage != nil || !initialText.trimmingCharacters(in: .whitespaces).isEmpty
        _mode = State(initialValue: initialImage != nil ? .photo : .describe)
        _text = State(initialValue: initialText)
        _image = State(initialValue: initialImage)
        _phase = State(initialValue: (autoAnalyze && hasInput) ? .analyzing : .input)
    }

    // Analyzing animation state
    @State private var statusIndex: Int = 0
    @State private var orbitAngle: Double = 0
    @State private var sparkPulse: Bool = false
    @State private var appearBoost: Bool = false

    private let statusMessages = [
        "Identifying ingredients…",
        "Estimating portions…",
        "Counting calories…",
        "Balancing the macros…",
        "Almost there…"
    ]

    enum Mode: String, CaseIterable { case describe, photo }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bgGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        switch phase {
                        case .input:
                            picker
                                .padding(.horizontal, 20)
                                .padding(.top, 6)
                                .transition(.opacity.combined(with: .offset(y: -6)))
                            Group {
                                switch mode {
                                case .describe: describePanel
                                case .photo: photoPanel
                                }
                            }
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: 10)),
                                removal: .opacity.combined(with: .offset(y: -10))
                            ))
                        case .analyzing:
                            analyzingPanel
                                .padding(.horizontal, 20)
                                .padding(.top, 6)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.96).combined(with: .opacity),
                                    removal: .scale(scale: 0.96).combined(with: .opacity)
                                ))
                        case .result:
                            if let result {
                                resultCard(result)
                                    .padding(.horizontal, 20)
                                    .padding(.top, 6)
                                    .transition(.asymmetric(
                                        insertion: .scale(scale: 0.92).combined(with: .opacity),
                                        removal: .opacity
                                    ))
                            }
                        case .failed:
                            failurePanel
                                .padding(.horizontal, 20)
                                .padding(.top, 6)
                                .transition(.opacity)
                        }
                        Color.clear.frame(height: 24)
                    }
                    .animation(.spring(response: 0.5, dampingFraction: 0.85), value: phase)
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: mode)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Log a meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }.tint(Theme.ink)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if phase == .result, let r = result {
                        Button("Save") { save(r) }
                            .fontWeight(.semibold)
                            .tint(Theme.ink)
                            .transition(.opacity.combined(with: .scale))
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .task {
            guard !didBootstrap else { return }
            didBootstrap = true
            if autoAnalyze && (initialImage != nil || !initialText.trimmingCharacters(in: .whitespaces).isEmpty) {
                runAnalyze()
            }
        }
    }

    // MARK: - Analyzing panel

    private var analyzingPanel: some View {
        VStack(spacing: 18) {
            if let image {
                Theme.cardElevated
                    .frame(height: 200)
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .allowsHitTesting(false)
                    }
                    .clipShape(.rect(cornerRadius: 22))
                    .overlay(
                        LinearGradient(
                            colors: [.black.opacity(0.0), .black.opacity(0.25)],
                            startPoint: .top, endPoint: .bottom
                        )
                        .clipShape(.rect(cornerRadius: 22))
                        .allowsHitTesting(false)
                    )
                    .overlay(alignment: .bottomLeading) {
                        HStack(spacing: 6) {
                            Image(systemName: "viewfinder")
                                .font(AppFont.body(11, weight: .bold))
                            Text("Scanning")
                                .font(AppFont.body(12, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(.black.opacity(0.55), in: .capsule)
                        .padding(12)
                    }
                    .transition(.scale(scale: 0.94).combined(with: .opacity))
            }

            VStack(spacing: 18) {
                analyzingOrb
                    .padding(.top, 14)

                VStack(spacing: 6) {
                    Text("Crunching the numbers")
                        .font(AppFont.heading(20, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text(statusMessages[statusIndex])
                        .font(AppFont.body(14, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                        .id(statusIndex)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: 6)),
                            removal: .opacity.combined(with: .offset(y: -6))
                        ))
                        .animation(.easeInOut(duration: 0.35), value: statusIndex)
                }

                if !text.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "quote.opening")
                            .font(AppFont.body(11, weight: .bold))
                            .foregroundStyle(Theme.inkSoft)
                        Text(text)
                            .font(AppFont.body(13, weight: .medium))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Theme.cardElevated, in: .rect(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.hairline, lineWidth: 1))
                }

                shimmerBars
                    .padding(.horizontal, 6)
                    .padding(.top, 4)
                    .padding(.bottom, 4)
            }
            .padding(.vertical, 22)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .glossyCard(cornerRadius: 26, highlightOpacity: 0.28, shadowOpacity: 0.08, shadowRadius: 14)
        }
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                orbitAngle = 360
            }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                sparkPulse = true
            }
            // cycle status messages
            Task { @MainActor in
                while phase == .analyzing {
                    try? await Task.sleep(for: .milliseconds(1500))
                    if phase != .analyzing { break }
                    withAnimation {
                        statusIndex = (statusIndex + 1) % statusMessages.count
                    }
                }
            }
        }
    }

    private var analyzingOrb: some View {
        ZStack {
            // outer soft glow — silver pearl halo
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.72, green: 0.76, blue: 0.86).opacity(0.32),
                            Color(red: 0.72, green: 0.76, blue: 0.86).opacity(0.0)
                        ],
                        center: .center, startRadius: 8, endRadius: 90
                    )
                )
                .frame(width: 170, height: 170)
                .scaleEffect(sparkPulse ? 1.08 : 0.92)

            // pearl disc with gloss sheen
            Circle()
                .fill(Theme.silverGlossGradient)
                .frame(width: 130, height: 130)
                .overlay(
                    Circle().fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.white.opacity(0.0), Color.black.opacity(0.06)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .blendMode(.plusLighter)
                )
                .overlay(
                    Circle().fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.40), .clear],
                            center: .init(x: 0.25, y: 0.15), startRadius: 0, endRadius: 80
                        )
                    )
                    .blendMode(.plusLighter)
                )
                .overlay(
                    Circle().stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.55), Theme.silverGlossAccent.opacity(0.25)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                )
                .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)

            // orbiting ring — silver gradient
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(
                    AngularGradient(
                        colors: [
                            Color(red: 0.95, green: 0.96, blue: 0.99),
                            Color(red: 0.55, green: 0.58, blue: 0.66),
                            Color(red: 0.95, green: 0.96, blue: 0.99).opacity(0.2)
                        ],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .frame(width: 96, height: 96)
                .rotationEffect(.degrees(orbitAngle))

            // orbiting dot
            Circle()
                .fill(Color(red: 0.95, green: 0.96, blue: 0.99))
                .frame(width: 10, height: 10)
                .shadow(color: Theme.silverGlossAccent.opacity(0.7), radius: 6)
                .offset(y: -48)
                .rotationEffect(.degrees(orbitAngle))

            // center sparkle — glossy pearl
            ZStack {
                Circle().fill(Theme.silverGlossGradient)
                Circle().fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.0), Color.black.opacity(0.08)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .blendMode(.plusLighter)
                Image(systemName: "sparkles")
                    .font(AppFont.heading(22, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .symbolEffect(.variableColor.iterative.reversing)
            }
            .frame(width: 60, height: 60)
            .overlay(
                Circle().stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.6), Theme.silverGlossAccent.opacity(0.3)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            )
            .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
            .scaleEffect(sparkPulse ? 1.05 : 0.96)
        }
    }

    private var shimmerBars: some View {
        VStack(spacing: 8) {
            shimmerBar(width: 0.85)
            shimmerBar(width: 0.65)
            shimmerBar(width: 0.75)
        }
    }

    private func shimmerBar(width: CGFloat) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.black.opacity(0.08))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.black.opacity(0.35), .clear],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * 0.35)
                    .offset(x: sparkPulse ? geo.size.width * 0.7 : -geo.size.width * 0.4)
                    .animation(.linear(duration: 1.2).repeatForever(autoreverses: false), value: sparkPulse)
            }
            .frame(width: geo.size.width * width)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 10)
    }

    // MARK: - Failure

    private var failurePanel: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(Theme.calorieBg).frame(width: 76, height: 76)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(AppFont.heading(30, weight: .bold))
                    .foregroundStyle(Theme.calorieOrange)
            }
            Text("We couldn't analyze that")
                .font(AppFont.body(19, weight: .bold))
                .foregroundStyle(Theme.ink)
            Text(errorMessage ?? "Please check your connection and try again.")
                .font(AppFont.body(14))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring) { phase = .input }
                } label: {
                    Text("Edit")
                        .font(AppFont.body(16, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Theme.cardElevated, in: .capsule)
                        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
                }
                Button {
                    startAnalyzing()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                        Text("Retry")
                    }
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Theme.cream)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Theme.ink, in: .capsule)
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(Theme.card, in: .rect(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Theme.hairline, lineWidth: 1))
    }

    // MARK: - Picker

    private var picker: some View {
        HStack(spacing: 6) {
            ForEach(Mode.allCases, id: \.self) { m in
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        mode = m
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: m == .describe ? "text.alignleft" : "camera.fill")
                        Text(m == .describe ? "Describe" : "Photo")
                    }
                    .font(AppFont.body(15, weight: .semibold))
                    .foregroundStyle(mode == m ? Theme.cream : Theme.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        ZStack {
                            if mode == m {
                                Capsule().fill(Theme.ink)
                                    .matchedGeometryEffect(id: "pickerPill", in: pickerNS)
                            }
                        }
                    )
                }
            }
        }
        .padding(4)
        .background(Theme.card, in: .capsule)
        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
    }

    @Namespace private var pickerNS

    // MARK: - Describe

    private var describePanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(Theme.summaryBg)
                    Image(systemName: "text.bubble.fill")
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(Theme.proteinPurple)
                }
                .frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text("What did you eat?")
                        .font(AppFont.heading(20, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text("Just type it naturally — we'll handle the rest.")
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.inkSoft)
                }
            }

            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text("e.g. two scrambled eggs, avocado toast\nand an iced latte")
                        .font(AppFont.body(17))
                        .foregroundStyle(Theme.inkSoft.opacity(0.55))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 18)
                }
                TextEditor(text: $text)
                    .font(AppFont.body(17))
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .frame(minHeight: 160)
            }
            .background(Theme.card, in: .rect(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Theme.hairline, lineWidth: 1)
            )

            analyzeButton(disabled: text.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Photo

    private var photoPanel: some View {
        VStack(spacing: 14) {
            if let image {
                Theme.cardElevated
                    .frame(height: 260)
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .allowsHitTesting(false)
                    }
                    .clipShape(.rect(cornerRadius: 22))
                    .overlay(alignment: .topTrailing) {
                        Button {
                            withAnimation(.spring) { self.image = nil; self.photoItem = nil }
                        } label: {
                            Image(systemName: "xmark")
                                .font(AppFont.body(13, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(.black.opacity(0.5), in: .circle)
                        }
                        .padding(10)
                    }
                    .transition(.scale.combined(with: .opacity))
            } else {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showCamera = true
                } label: {
                    ZStack {
                        Theme.card
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
                            .foregroundStyle(Color.black.opacity(0.12))
                            .padding(4)
                        VStack(spacing: 12) {
                            ZStack {
                                Circle().fill(Theme.ink)
                                Image(systemName: "camera.fill")
                                    .font(AppFont.body(26, weight: .semibold))
                                    .foregroundStyle(Theme.cream)
                            }
                            .frame(width: 68, height: 68)
                            Text("Capture your meal")
                                .font(AppFont.body(16, weight: .semibold))
                                .foregroundStyle(Theme.ink)
                            Text("Tap to open the camera and snap it live.")
                                .font(AppFont.body(13))
                                .foregroundStyle(Theme.inkSoft)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 30)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 240)
                    .clipShape(.rect(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            PhotosPicker(selection: $photoItem, matching: .images) {
                HStack(spacing: 8) {
                    Image(systemName: "photo.on.rectangle")
                    Text(image == nil ? "Choose from library" : "Change photo")
                }
                .font(AppFont.body(15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Theme.cardElevated, in: .capsule)
                .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
            }

            TextField("Optional note (e.g. 'small bowl')", text: $text)
                .font(AppFont.body(15))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Theme.card, in: .capsule)
                .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))

            analyzeButton(disabled: image == nil)
        }
        .padding(.horizontal, 20)
        .onChange(of: photoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run { self.image = img }
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraCaptureView(
                onCapture: { img in
                    self.image = img
                    self.showCamera = false
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                },
                onCancel: { self.showCamera = false }
            )
            .ignoresSafeArea()
        }
    }

    private func analyzeButton(disabled: Bool) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            startAnalyzing()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "wand.and.stars")
                Text("Scan")
            }
            .font(AppFont.body(17, weight: .semibold))
            .foregroundStyle(Theme.cream)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Theme.ink, in: .capsule)
            .shadow(color: Theme.ink.opacity(disabled ? 0 : 0.25), radius: 14, y: 6)
            .opacity(disabled ? 0.45 : 1)
        }
        .disabled(disabled)
    }

    // MARK: - Analyze flow

    private func startAnalyzing() {
        guard image != nil || !text.trimmingCharacters(in: .whitespaces).isEmpty else {
            return
        }
        errorMessage = nil
        statusIndex = 0
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            phase = .analyzing
        }
        runAnalyze()
    }

    private func runAnalyze() {
        errorMessage = nil
        let t = text
        let img = image
        Task { @MainActor in
            do {
                let r = try await NutritionAI.shared.analyze(text: t.isEmpty ? nil : t, image: img)
                storeVM.recordScan()
                withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                    self.result = r
                    self.phase = .result
                }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } catch {
                self.errorMessage = "Couldn't analyze that — please try again."
                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                    self.phase = .failed
                }
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
        }
    }

    private func save(_ r: NutritionResult) {
        let meal = Meal(
            name: r.name,
            emoji: r.emoji,
            calories: r.calories,
            protein: r.protein,
            carbs: r.carbs,
            fat: r.fat,
            fiber: r.fiber,
            sugar: r.sugar,
            sodium: r.sodium,
            saturatedFat: r.saturatedFat,
            potassium: r.potassium,
            servingSize: r.servingSize,
            ingredients: r.ingredients,
            insight: r.insight,
            imageData: image?.jpegData(compressionQuality: 0.7)
        )
        store.addMeal(meal)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }

    // MARK: - Result

    @ViewBuilder
    private func resultCard(_ r: NutritionResult) -> some View {
        VStack(spacing: 14) {
            if let image {
                Theme.cardElevated
                    .frame(height: 180)
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .allowsHitTesting(false)
                    }
                    .clipShape(.rect(cornerRadius: 22))
            }

            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Theme.cardElevated)
                        if image == nil {
                            Text(mealInitial(r.name))
                                .font(AppFont.heading(28, weight: .heavy))
                                .foregroundStyle(Theme.ink)
                        } else {
                            Text(r.emoji).font(AppFont.body(36))
                        }
                    }
                    .frame(width: 64, height: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.name)
                            .font(AppFont.heading(22, weight: .bold))
                            .foregroundStyle(Theme.ink)
                        if !r.servingSize.isEmpty {
                            Text(r.servingSize)
                                .font(AppFont.body(13))
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    Spacer()
                }

                HStack(spacing: 8) {
                    macroChip(icon: "flame.fill", value: "\(Int(r.calories))", unit: "cal",
                              gradient: LinearGradient(colors: [Theme.calorieBg, Theme.calorieDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                              fg: Theme.calorieOrange)
                    macroChip(icon: "bolt.fill", value: "\(Int(r.protein))g", unit: "P",
                              gradient: LinearGradient(colors: [Theme.proteinBg, Theme.proteinDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                              fg: Theme.proteinPurple)
                    macroChip(icon: "drop.fill", value: "\(Int(r.fat))g", unit: "F",
                              gradient: LinearGradient(colors: [Theme.fatBg, Theme.fatDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                              fg: Theme.fatGreen)
                    macroChip(icon: "leaf.fill", value: "\(Int(r.carbs))g", unit: "C",
                              gradient: LinearGradient(colors: [Theme.carbBg, Theme.carbDeep], startPoint: .topLeading, endPoint: .bottomTrailing),
                              fg: Theme.carbGreen)
                }

                if !r.insight.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "sparkles").foregroundStyle(Theme.proteinPurple)
                        Text(r.insight).font(AppFont.body(14)).foregroundStyle(Theme.ink)
                    }
                    .padding(14)
                    .glossyCard(cornerRadius: 16, highlightOpacity: 0.25, shadowOpacity: 0.05, shadowRadius: 6)
                }

                if !r.ingredients.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Detected ingredients")
                            .font(AppFont.body(12, weight: .semibold))
                            .foregroundStyle(Theme.inkSoft)
                        FlexibleTags(tags: r.ingredients)
                    }
                }

                Button {
                    save(r)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Add to today")
                    }
                    .font(AppFont.body(17, weight: .semibold))
                    .foregroundStyle(Theme.cream)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Theme.ink, in: .capsule)
                    .shadow(color: Theme.ink.opacity(0.25), radius: 14, y: 6)
                }
            }
            .softCard(padding: 18)
        }
    }

    private func mealInitial(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard let first = trimmed.first else { return "?" }
        return String(first).uppercased()
    }

    private func macroChip(icon: String, value: String, unit: String, gradient: LinearGradient, fg: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(AppFont.body(12, weight: .bold))
                .foregroundStyle(fg)
            Text(value)
                .font(AppFont.body(15, weight: .bold))
                .foregroundStyle(Theme.ink)
            Text(unit)
                .font(AppFont.body(10, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            ZStack {
                gradient
                LinearGradient(
                    colors: [Color.white.opacity(0.32), Color.white.opacity(0.0), Color.black.opacity(0.06)],
                    startPoint: .top, endPoint: .bottom
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Color.white.opacity(0.35), .clear],
                    center: .init(x: 0.2, y: 0.1), startRadius: 0, endRadius: 90
                )
                .blendMode(.plusLighter)
            }
            .clipShape(.rect(cornerRadius: 14, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.5), fg.opacity(0.22)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
    }
}

struct FlexibleTags: View {
    let tags: [String]
    var bg: Color = Theme.cardElevated
    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(tags, id: \.self) { t in
                Text(t)
                    .font(AppFont.body(13, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(bg, in: .rect(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.hairline, lineWidth: 1))
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            totalWidth = max(totalWidth, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: totalWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: size.width, height: size.height))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
