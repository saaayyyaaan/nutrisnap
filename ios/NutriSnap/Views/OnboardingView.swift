import SwiftUI
import AuthenticationServices

struct OnboardingView: View {
    @Environment(NutriSnapStore.self) private var store
    @State private var step = 0
    @State private var name = ""
    @State private var gender: Gender = .male
    @State private var goal: DietGoal = .maintain
    @State private var activity: ActivityLevel = .light
    @State private var currentWeight: Double = 70
    @State private var targetWeight: Double = 68
    @State private var heightCm: Double = 170
    @State private var age: Int = 28
    @State private var calorieGoal: Double = 2000
    @State private var proteinGoal: Double = 140
    @State private var carbGoal: Double = 220
    @State private var fatGoal: Double = 70
    @State private var macrosAutoSynced: Bool = true
    @State private var appeared = false

    private let totalSteps = 10

    private var optionBg: LinearGradient { Theme.optionGradient }
    private var ink: Color { Theme.ink }
    private var inkSoft: Color { Theme.inkSoft }

    var body: some View {
        ZStack {
            AmbientBackdrop()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                Group {
                    switch step {
                    case 0: welcome
                    case 1: nameStep
                    case 2: genderStep
                    case 3: ageStep
                    case 4: goalStep
                    case 5: weightStep
                    case 6: heightStep
                    case 7: activityStep
                    case 8: calorieStep
                    case 9: loginStep
                    default: welcome
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

                bottomControls
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { appeared = true }
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                UISelectionFeedbackGenerator().selectionChanged()
                if step > 0 {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { step -= 1 }
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(AppFont.body(15, weight: .bold))
                    .foregroundStyle(ink)
                    .frame(width: 40, height: 40)
                    .background(optionBg, in: .circle)
                    .overlay(Circle().stroke(Color.black.opacity(0.10), lineWidth: 1))
            }
            .opacity(step > 0 ? 1 : 0)
            .disabled(step == 0)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(optionBg)
                    Capsule()
                        .fill(Theme.whiteGradient)
                        .frame(width: max(10, geo.size.width * progress))
                }
            }
            .frame(height: 6)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: step)
    }

    private var progress: Double {
        Double(step + 1) / Double(totalSteps)
    }

    // MARK: - Step 0: Welcome
    private var welcome: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 8)
            ZStack {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .stroke(ink.opacity(0.08 - Double(i) * 0.015), lineWidth: 1.2)
                        .frame(width: 130 + CGFloat(i * 32), height: 130 + CGFloat(i * 32))
                        .scaleEffect(appeared ? 1 : 0.5)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(Double(i) * 0.08), value: appeared)
                }

                PhaseAnimator([0, 1], trigger: appeared) { phase in
                    AppLogoMark(size: 118)
                        .rotationEffect(.degrees(phase == 0 ? -2 : 2))
                        .scaleEffect(phase == 0 ? 0.98 : 1.0)
                } animation: { _ in .easeInOut(duration: 2.0) }

                floatingIcon("fork.knife", color: Color(red: 0.97, green: 0.45, blue: 0.18), offset: CGSize(width: -92, height: -72), delay: 0.1)
                floatingIcon("flame.fill", color: Color(red: 0.96, green: 0.38, blue: 0.45), offset: CGSize(width: 96, height: -56), delay: 0.25)
                floatingIcon("leaf.fill", color: Color(red: 0.25, green: 0.68, blue: 0.40), offset: CGSize(width: -104, height: 66), delay: 0.4)
                floatingIcon("bolt.heart.fill", color: Color(red: 0.28, green: 0.52, blue: 0.95), offset: CGSize(width: 92, height: 80), delay: 0.55)
            }
            .frame(height: 240)

            VStack(spacing: 14) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(AppFont.body(10, weight: .bold))
                    Text("AI-POWERED NUTRITION")
                        .font(AppFont.body(10, weight: .heavy))
                        .tracking(1.6)
                }
                .foregroundStyle(ink.opacity(0.85))
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(optionBg, in: .capsule)
                .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))

                VStack(spacing: 8) {
                    Text("Welcome to NutriSnap")
                        .font(AppFont.heading(30, weight: .bold))
                        .foregroundStyle(ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Snap a meal or describe it.")
                        .font(AppFont.body(15))
                        .foregroundStyle(inkSoft)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 32)
                }
            }

            Spacer(minLength: 4)

            widgetTeaser
                .padding(.bottom, 36)
        }
        .padding(.horizontal, 24)
    }

    private var widgetTeaser: some View {
        HStack(spacing: 12) {
            HStack(spacing: -10) {
                miniWidgetChip(icon: "flame.fill", tint: Color(red: 1.00, green: 0.62, blue: 0.25))
                miniWidgetChip(icon: "bolt.heart.fill", tint: Color(red: 1.00, green: 0.45, blue: 0.58))
                miniWidgetChip(icon: "leaf.fill", tint: Color(red: 0.40, green: 0.90, blue: 0.58))
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(AppFont.body(9, weight: .bold))
                        .foregroundStyle(Color(red: 1.00, green: 0.82, blue: 0.40))
                    Text("NEW · WIDGET PACK")
                        .font(AppFont.body(9, weight: .heavy))
                        .tracking(1.0)
                        .foregroundStyle(Color(red: 1.00, green: 0.82, blue: 0.40))
                }
                Text("Calories, macros & streaks\nright on your Home Screen")
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundStyle(ink)
                    .lineSpacing(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .glossyCard(cornerRadius: 18, highlightOpacity: 0.28, shadowOpacity: 0.06, shadowRadius: 10)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    Color(red: 1.00, green: 0.75, blue: 0.30).opacity(0.28),
                    lineWidth: 1
                )
        )
    }

    @ViewBuilder
    private func miniWidgetChip(icon: String, tint: Color) -> some View {
        RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [tint.opacity(0.35), tint.opacity(0.12)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .frame(width: 36, height: 36)
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(tint.opacity(0.45), lineWidth: 1)
            )
            .overlay(
                Image(systemName: icon)
                    .font(AppFont.body(14, weight: .bold))
                    .foregroundStyle(tint)
            )
            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }

    @ViewBuilder
    private func welcomeStat(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(AppFont.body(12, weight: .bold))
                .foregroundStyle(ink)
            Text(label)
                .font(AppFont.body(12, weight: .semibold))
                .foregroundStyle(ink)
        }
    }

    @ViewBuilder
    private func floatingIcon(_ symbol: String, color: Color, offset: CGSize, delay: Double) -> some View {
        Image(systemName: symbol)
            .font(AppFont.body(18, weight: .bold))
            .foregroundStyle(color)
            .frame(width: 42, height: 42)
            .background(Theme.card, in: .circle)
            .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
            .offset(appeared ? offset : .zero)
            .opacity(appeared ? 1 : 0)
            .scaleEffect(appeared ? 1 : 0.3)
            .animation(.spring(response: 0.9, dampingFraction: 0.6).delay(delay), value: appeared)
    }

    // MARK: - Step 1: Name
    private var nameStep: some View {
        stepScroll(title: "What should\nwe call you?", subtitle: "Just your first name is fine.") {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        .frame(width: 148, height: 148)
                    Circle()
                        .trim(from: 0, to: 0.82)
                        .stroke(Theme.silverGradient, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 148, height: 148)

                    Circle()
                        .fill(Theme.whiteGradient)
                        .frame(width: 116, height: 116)
                        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)

                    if name.isEmpty {
                        Image(systemName: "person.fill")
                            .font(AppFont.body(44, weight: .semibold))
                            .foregroundStyle(Theme.cream)
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Text(String(name.prefix(1)).uppercased())
                            .font(AppFont.heading(54, weight: .bold))
                            .foregroundStyle(Theme.cream)
                            .contentTransition(.opacity)
                            .transition(.scale.combined(with: .opacity))
                    }

                    Circle()
                        .fill(Color(red: 0.25, green: 0.68, blue: 0.40))
                        .frame(width: 26, height: 26)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(AppFont.body(11, weight: .heavy))
                                .foregroundStyle(.white)
                        )
                        .overlay(Circle().stroke(Theme.cream, lineWidth: 3))
                        .offset(x: 42, y: 42)
                        .opacity(name.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : 1)
                        .scaleEffect(name.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                }
                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: name.isEmpty)
                .padding(.top, 14)

                TextField("Your name", text: $name)
                    .font(AppFont.body(20, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(ink)
                    .padding(.vertical, 20)
                    .padding(.horizontal, 22)
                    .background(optionBg, in: .rect(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.10), lineWidth: 1))

                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(AppFont.body(11, weight: .bold))
                        .foregroundStyle(inkSoft)
                    Text("Private — stays on your device.")
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(inkSoft)
                }
            }
        }
    }

    // MARK: - Step 2: Gender
    private var genderStep: some View {
        stepScroll(title: "Choose your\nGender", subtitle: "This will be used to calibrate your custom plan.") {
            VStack(spacing: 12) {
                ForEach(Gender.allCases) { g in
                    SelectRow(
                        selected: gender == g,
                        title: g.rawValue,
                        subtitle: nil,
                        icon: g.symbol,
                        iconColor: genderIconColor(g)
                    ) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) { gender = g }
                    }
                }
            }
            .padding(.top, 20)
        }
    }

    private func genderIconColor(_ g: Gender) -> Color {
        switch g {
        case .male: return Color(red: 0.28, green: 0.52, blue: 0.95)
        case .female: return Color(red: 0.96, green: 0.38, blue: 0.55)
        case .other: return Color(red: 0.54, green: 0.38, blue: 0.92)
        }
    }

    // MARK: - Step 3: Age
    private var ageStep: some View {
        stepScroll(title: "How old\nare you?", subtitle: "We'll use this to dial in your metabolism.") {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(Color.black.opacity(0.10), lineWidth: 16)
                    Circle()
                        .trim(from: 0, to: min(1, Double(age) / 90))
                        .stroke(Theme.silverGradient, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: age)
                    VStack(spacing: 2) {
                        Text("\(age)")
                            .font(AppFont.heading(58, weight: .bold))
                            .foregroundStyle(ink)
                            .contentTransition(.numericText())
                        Text("years old")
                            .font(AppFont.body(12, weight: .semibold))
                            .foregroundStyle(inkSoft)
                    }
                }
                .frame(width: 180, height: 180)
                .padding(.top, 14)

                HStack(spacing: 14) {
                    ageButton(symbol: "minus", disabled: age <= 14) {
                        if age > 14 { age -= 1 }
                    }
                    Slider(value: Binding(get: { Double(age) }, set: {
                        let new = Int($0)
                        if new != age {
                            UISelectionFeedbackGenerator().selectionChanged()
                            age = new
                        }
                    }), in: 14...90, step: 1)
                        .tint(Theme.ink)
                    ageButton(symbol: "plus", disabled: age >= 90) {
                        if age < 90 { age += 1 }
                    }
                }

                HStack(spacing: 8) {
                    ForEach([18, 25, 35, 45, 60], id: \.self) { quick in
                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            withAnimation(.spring) { age = quick }
                        } label: {
                            Text("\(quick)")
                                .font(AppFont.body(14, weight: .bold))
                                .foregroundStyle(age == quick ? Theme.cream : ink)
                                .frame(width: 48, height: 40)
                                .background(age == quick ? AnyShapeStyle(Theme.whiteGradient) : AnyShapeStyle(optionBg), in: .capsule)
                                .overlay(Capsule().stroke(Color.black.opacity(age == quick ? 0 : 0.08), lineWidth: 1))
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func ageButton(symbol: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            action()
        } label: {
            Image(systemName: symbol)
                .font(AppFont.body(16, weight: .bold))
                .foregroundStyle(ink)
                .frame(width: 44, height: 44)
                .background(optionBg, in: .circle)
                .overlay(Circle().stroke(Color.black.opacity(0.10), lineWidth: 1))
        }
        .disabled(disabled)
        .opacity(disabled ? 0.4 : 1)
    }

    // MARK: - Step 4: Goal
    private var goalStep: some View {
        stepScroll(title: "What are you\naiming for?", subtitle: "We'll build your plan around it.") {
            VStack(spacing: 12) {
                ForEach(DietGoal.allCases) { g in
                    SelectRow(
                        selected: goal == g,
                        title: g.rawValue,
                        subtitle: g.subtitle,
                        icon: g.symbol,
                        iconColor: goalIconColor(g)
                    ) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) { goal = g }
                    }
                }
            }
            .padding(.top, 20)
        }
    }

    private func goalIconColor(_ g: DietGoal) -> Color {
        switch g {
        case .lose: return Color(red: 0.96, green: 0.38, blue: 0.45)
        case .maintain: return Color(red: 0.97, green: 0.55, blue: 0.18)
        case .gain: return Color(red: 0.25, green: 0.68, blue: 0.40)
        }
    }

    // MARK: - Step 5: Weight
    private var weightStep: some View {
        stepScroll(title: "Where are you,\nwhere to?", subtitle: "Current weight and your target.") {
            VStack(spacing: 12) {
                weightPicker(title: "Current", icon: "scalemass.fill", iconColor: Color(red: 0.28, green: 0.52, blue: 0.95), value: $currentWeight)
                weightPicker(title: "Target", icon: "target", iconColor: Color(red: 0.97, green: 0.45, blue: 0.18), value: $targetWeight)

                HStack(spacing: 10) {
                    Image(systemName: goal == .lose ? "arrow.down.circle.fill" : goal == .gain ? "arrow.up.circle.fill" : "equal.circle.fill")
                        .font(AppFont.body(18, weight: .semibold))
                        .foregroundStyle(ink)
                    Text(weightSummary)
                        .font(AppFont.body(14, weight: .semibold))
                        .foregroundStyle(ink)
                    Spacer()
                }
                .padding(14)
                .background(optionBg, in: .rect(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.black.opacity(0.10), lineWidth: 1))
            }
            .padding(.top, 20)
        }
    }

    // MARK: - Step 6: Height
    private var heightStep: some View {
        stepScroll(title: "How tall\nare you?", subtitle: "Used to compute your BMR.") {
            VStack(spacing: 20) {
                HStack(alignment: .bottom, spacing: 20) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(optionBg)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.black.opacity(0.10), lineWidth: 1))
                            .frame(width: 60, height: 210)
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Theme.whiteGradient)
                            .frame(width: 60, height: CGFloat((heightCm - 130) / 80) * 210)
                            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: heightCm)
                        VStack(spacing: 4) {
                            Image(systemName: "figure.stand")
                                .font(AppFont.body(24, weight: .semibold))
                                .foregroundStyle(Theme.cream)
                                .padding(.top, 8)
                            Spacer()
                        }
                        .frame(width: 60, height: CGFloat((heightCm - 130) / 80) * 210)
                        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: heightCm)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("HEIGHT")
                            .font(AppFont.body(12, weight: .bold))
                            .foregroundStyle(inkSoft)
                            .tracking(1.0)
                        HStack(alignment: .lastTextBaseline, spacing: 6) {
                            Text("\(Int(heightCm))")
                                .font(AppFont.heading(56, weight: .bold))
                                .foregroundStyle(ink)
                                .contentTransition(.numericText())
                            Text("cm")
                                .font(AppFont.body(17, weight: .semibold))
                                .foregroundStyle(inkSoft)
                        }
                        Text(heightFtIn)
                            .font(AppFont.body(14, weight: .semibold))
                            .foregroundStyle(inkSoft)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 210)
                .padding(.top, 14)

                Slider(value: $heightCm, in: 130...210, step: 1)
                    .tint(Theme.ink)
                    .onChange(of: heightCm) { _, _ in UISelectionFeedbackGenerator().selectionChanged() }
                    .padding(.horizontal, 4)
            }
        }
    }

    private var heightFtIn: String {
        let totalInches = heightCm / 2.54
        let ft = Int(totalInches / 12)
        let inches = Int(totalInches.truncatingRemainder(dividingBy: 12).rounded())
        return "\(ft)'\(inches)\""
    }

    // MARK: - Step 7: Activity
    private var activityStep: some View {
        stepScroll(title: "How active\nare you?", subtitle: "Pick what fits your average week.") {
            VStack(spacing: 10) {
                ForEach(ActivityLevel.allCases) { a in
                    SelectRow(
                        selected: activity == a,
                        title: a.rawValue,
                        subtitle: activitySubtitle(a),
                        icon: a.symbol,
                        iconColor: activityIconColor(a)
                    ) {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) { activity = a }
                    }
                }
            }
            .padding(.top, 20)
        }
    }

    private func activitySubtitle(_ a: ActivityLevel) -> String {
        switch a {
        case .sedentary: return "Desk job, little exercise"
        case .light: return "Walks, light workouts 1–3x/wk"
        case .moderate: return "Training 3–5x/week"
        case .intense: return "Daily training or physical job"
        }
    }

    private func activityIconColor(_ a: ActivityLevel) -> Color {
        switch a {
        case .sedentary: return Color(red: 0.54, green: 0.38, blue: 0.92)
        case .light: return Color(red: 0.28, green: 0.52, blue: 0.95)
        case .moderate: return Color(red: 0.25, green: 0.68, blue: 0.40)
        case .intense: return Color(red: 0.97, green: 0.45, blue: 0.18)
        }
    }

    // MARK: - Step 8: Calorie
    private var calorieStep: some View {
        stepScroll(title: "Your daily\ncalorie goal.", subtitle: "We pre-filled this — tune it to your liking.") {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(Color.black.opacity(0.10), lineWidth: 14)
                    Circle()
                        .trim(from: 0, to: min(1, calorieGoal / 3500))
                        .stroke(Theme.silverGradient, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: calorieGoal)
                    VStack(spacing: 2) {
                        Text("\(Int(calorieGoal))")
                            .font(AppFont.heading(40, weight: .bold))
                            .foregroundStyle(ink)
                            .contentTransition(.numericText())
                        Text("kcal / day")
                            .font(AppFont.body(11, weight: .semibold))
                            .foregroundStyle(inkSoft)
                    }
                }
                .frame(width: 160, height: 160)
                .padding(.top, 14)

                Slider(value: $calorieGoal, in: 1200...3500, step: 50).tint(Theme.ink)
                    .padding(.horizontal, 4)
                    .onChange(of: calorieGoal) { _, _ in
                        if macrosAutoSynced { recalcMacrosFromCalories() }
                    }

                VStack(spacing: 12) {
                    HStack {
                        Text("MACRO TARGETS")
                            .font(AppFont.body(12, weight: .bold))
                            .foregroundStyle(inkSoft)
                            .tracking(0.8)
                        Spacer()
                        if !macrosAutoSynced {
                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring) {
                                    macrosAutoSynced = true
                                    recalcMacrosFromCalories()
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(AppFont.body(10, weight: .bold))
                                    Text("Auto")
                                        .font(AppFont.body(11, weight: .bold))
                                }
                                .foregroundStyle(Theme.cream)
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .background(Theme.ink, in: .capsule)
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.top, 6)

                    macroSlider(title: "Protein", unit: "g", value: $proteinGoal, range: 40...300, step: 5, icon: "bolt.heart.fill", iconColor: Color(red: 0.96, green: 0.38, blue: 0.45))
                    macroSlider(title: "Carbs", unit: "g", value: $carbGoal, range: 50...500, step: 5, icon: "leaf.fill", iconColor: Color(red: 0.25, green: 0.68, blue: 0.40))
                    macroSlider(title: "Fat", unit: "g", value: $fatGoal, range: 20...200, step: 5, icon: "drop.fill", iconColor: Color(red: 0.28, green: 0.52, blue: 0.95))
                }

                Text("You can change these any time in Me.")
                    .font(AppFont.body(13))
                    .foregroundStyle(inkSoft)
            }
            .onAppear {
                let provisional = computeProvisionalCalories()
                if calorieGoal == 2000 { calorieGoal = provisional }
                if macrosAutoSynced { recalcMacrosFromCalories() }
            }
        }
    }

    @ViewBuilder
    private func macroSlider(title: String, unit: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, icon: String, iconColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(iconColor)
                    .frame(width: 28, height: 28)
                    .background(Theme.cardElevated, in: .circle)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                Text(title)
                    .font(AppFont.body(14, weight: .semibold))
                    .foregroundStyle(ink)
                Spacer()
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(Int(value.wrappedValue))")
                        .font(AppFont.body(18, weight: .bold))
                        .foregroundStyle(ink)
                        .contentTransition(.numericText())
                    Text(unit)
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(inkSoft)
                }
            }
            Slider(value: value, in: range, step: step)
                .tint(Theme.ink)
                .onChange(of: value.wrappedValue) { _, _ in
                    macrosAutoSynced = false
                }
        }
        .padding(14)
        .glossyCard(cornerRadius: 18, highlightOpacity: 0.24, shadowOpacity: 0.05, shadowRadius: 8)
    }

    private func recalcMacrosFromCalories() {
        let proteinPct: Double = goal == .gain ? 0.30 : 0.25
        proteinGoal = ((calorieGoal * proteinPct) / 4 / 5).rounded() * 5
        fatGoal = ((calorieGoal * 0.30) / 9 / 5).rounded() * 5
        carbGoal = max(40, ((calorieGoal - proteinGoal * 4 - fatGoal * 9) / 4 / 5).rounded() * 5)
    }

    private func computeProvisionalCalories() -> Double {
        let genderOffset: Double = gender == .female ? -161 : (gender == .male ? 5 : -78)
        let bmr = 10 * currentWeight + 6.25 * heightCm - 5 * Double(age) + genderOffset
        let base = bmr * activity.multiplier
        let adjusted: Double = {
            switch goal {
            case .lose: return base - 500
            case .maintain: return base
            case .gain: return base + 350
            }
        }()
        return (adjusted / 50).rounded() * 50
    }

    // MARK: - Step 9: Login
    private var loginStep: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)

            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(ink.opacity(0.06 - Double(i) * 0.015), lineWidth: 1.5)
                        .frame(width: 130 + CGFloat(i * 36), height: 130 + CGFloat(i * 36))
                        .scaleEffect(appeared ? 1 : 0.6)
                        .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(Double(i) * 0.08), value: appeared)
                }
                AppLogoMark(size: 110)
            }
            .frame(height: 180)
            .padding(.bottom, 4)

            VStack(spacing: 10) {
                Text(name.isEmpty ? "You're all set." : "You're all set, \(name).")
                    .font(AppFont.heading(30, weight: .bold))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                Text("Sign in to save your goals and\nsync across your devices.")
                    .font(AppFont.body(15))
                    .foregroundStyle(inkSoft)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 24)

            VStack(spacing: 12) {
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    switch result {
                    case .success(let auth):
                        if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                            if let fullName = credential.fullName {
                                let given = fullName.givenName ?? ""
                                let family = fullName.familyName ?? ""
                                let combined = "\(given) \(family)".trimmingCharacters(in: .whitespaces)
                                if !combined.isEmpty && name.isEmpty {
                                    name = combined
                                }
                            }
                            store.profile.isSignedInWithApple = true
                            store.profile.appleUserEmail = credential.email
                        }
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        finish()
                    case .failure:
                        UINotificationFeedbackGenerator().notificationOccurred(.warning)
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 56)
                .clipShape(.capsule)
                .overlay(
                    Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 14, y: 8)
                .shadow(color: Color.black.opacity(0.18), radius: 3, y: 1)

                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    finish()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "person.fill")
                            .font(AppFont.body(16, weight: .bold))
                        Text("Continue as Guest")
                            .font(AppFont.body(17, weight: .semibold))
                    }
                    .foregroundStyle(ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(optionBg, in: .capsule)
                    .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))
                }
            }
            .padding(.horizontal, 24)

            VStack(spacing: 4) {
                Text("By continuing you agree to our")
                    .font(AppFont.body(11))
                    .foregroundStyle(inkSoft.opacity(0.8))
                HStack(spacing: 4) {
                    Link("Terms of Service", destination: OnboardingLegal.termsURL)
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(ink)
                    Text("and")
                        .font(AppFont.body(11))
                        .foregroundStyle(inkSoft.opacity(0.8))
                    Link("Privacy Policy", destination: OnboardingLegal.privacyURL)
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(ink)
                    Text(".")
                        .font(AppFont.body(11))
                        .foregroundStyle(inkSoft.opacity(0.8))
                }
            }
            .multilineTextAlignment(.center)
            .padding(.top, 14)
            .padding(.horizontal, 24)

            Spacer(minLength: 10)
        }
    }

    enum OnboardingLegal {
        static let termsURL = URL(string: "https://truth-painter-ecf.notion.site/Terms-Of-Service-349216fec84980f1a189da7dc1c4a8bd")!
        static let privacyURL = URL(string: "https://truth-painter-ecf.notion.site/Privacy-Policy-349216fec84980a192d4fba62a69c312")!
    }

    // MARK: Step chrome helper
    @ViewBuilder
    private func stepScroll<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(AppFont.heading(34, weight: .bold))
                    .foregroundStyle(ink)
                    .lineSpacing(-2)
                    .padding(.top, 4)
                Text(subtitle)
                    .font(AppFont.body(16))
                    .foregroundStyle(inkSoft)
                    .padding(.bottom, 4)
                content()
                Color.clear.frame(height: 20)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: Weight picker
    @ViewBuilder
    private func weightPicker(title: String, icon: String, iconColor: Color, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(AppFont.body(13, weight: .bold))
                    .foregroundStyle(iconColor)
                    .frame(width: 32, height: 32)
                    .background(Theme.cardElevated, in: .circle)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                Text(title)
                    .font(AppFont.body(13, weight: .bold))
                    .foregroundStyle(inkSoft)
                    .tracking(0.8)
                    .textCase(.uppercase)
                Spacer()
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("\(Int(value.wrappedValue))")
                        .font(AppFont.heading(40, weight: .bold))
                        .foregroundStyle(ink)
                        .contentTransition(.numericText())
                    Text("kg")
                        .font(AppFont.body(15, weight: .semibold))
                        .foregroundStyle(inkSoft)
                }
            }
            Slider(value: value, in: 35...180, step: 1)
                .tint(Theme.ink)
        }
        .padding(18)
        .glossyCard(cornerRadius: 20, highlightOpacity: 0.26, shadowOpacity: 0.06, shadowRadius: 10)
    }

    private var weightSummary: String {
        let diff = targetWeight - currentWeight
        if abs(diff) < 0.5 { return "Maintain \(Int(currentWeight)) kg." }
        if diff < 0 { return "Lose \(Int(abs(diff))) kg — steady and sustainable." }
        return "Gain \(Int(diff)) kg — fueled by protein."
    }

    // MARK: Bottom controls
    @ViewBuilder
    private var bottomControls: some View {
        if step == totalSteps - 1 {
            EmptyView()
        } else {
            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                if step == 1 && name.trimmingCharacters(in: .whitespaces).isEmpty { return }
                if step < totalSteps - 1 {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { step += 1 }
                }
            } label: {
                Text(step == 0 ? "Let's go" : (step == totalSteps - 2 ? "Almost there" : "Continue"))
                    .font(AppFont.body(17, weight: .semibold))
                    .foregroundStyle(Theme.cream)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Theme.whiteGradient, in: .capsule)
                    .shadow(color: Color.black.opacity(0.20), radius: 14, y: 6)
            }
            .disabled(step == 1 && name.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(step == 1 && name.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
        }
    }

    private func finish() {
        store.profile.name = name
        store.profile.gender = gender
        store.profile.goal = goal
        store.profile.activity = activity
        store.profile.currentWeight = currentWeight
        store.profile.targetWeight = targetWeight
        store.profile.heightCm = heightCm
        store.profile.age = age
        store.profile.calorieGoal = calorieGoal
        store.profile.proteinGoal = proteinGoal
        store.profile.carbGoal = carbGoal
        store.profile.fatGoal = fatGoal
        store.profile.hasOnboarded = true
        store.saveProfile()
    }
}

// MARK: - Select Row background modifier

struct SelectRowBackground: ViewModifier {
    let selected: Bool
    func body(content: Content) -> some View {
        if selected {
            content
                .background(Theme.whiteGradient, in: .rect(cornerRadius: 22, style: .continuous))
                .shadow(color: Color.black.opacity(0.14), radius: 10, y: 4)
        } else {
            content
                .glossyCard(cornerRadius: 22, highlightOpacity: 0.26, shadowOpacity: 0.04, shadowRadius: 8)
        }
    }
}

// MARK: - Select Row (Cal AI style option)

struct SelectRow: View {
    let selected: Bool
    let title: String
    let subtitle: String?
    let icon: String
    let iconColor: Color
    let action: () -> Void

    private var optionFill: AnyShapeStyle { AnyShapeStyle(Theme.cardGradient) }
    private var ink: Color { Theme.ink }
    private var inkSoft: Color { Theme.inkSoft }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(selected ? AnyShapeStyle(Color.white.opacity(0.20)) : AnyShapeStyle(iconColor.opacity(0.12)))
                    Image(systemName: icon)
                        .font(AppFont.body(20, weight: .semibold))
                        .foregroundStyle(selected ? Theme.cream : iconColor)
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.body(17, weight: .semibold))
                        .foregroundStyle(selected ? Theme.cream : ink)
                    if let subtitle {
                        Text(subtitle)
                            .font(AppFont.body(13))
                            .foregroundStyle(selected ? Theme.cream.opacity(0.78) : inkSoft)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(SelectRowBackground(selected: selected))
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: selected)
        }
        .buttonStyle(.plain)
    }
}
