import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(NutriSnapStore.self) private var store
    @Query(sort: \Meal.createdAt, order: .reverse) private var allMeals: [Meal]
    @State private var selectedMeal: Meal?
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: .now)

    private var cal: Calendar { Calendar.current }
    private var isViewingToday: Bool { cal.isDateInToday(selectedDate) }

    private var dayMeals: [Meal] {
        allMeals.filter { cal.isDate($0.createdAt, inSameDayAs: selectedDate) }
    }
    private var totals: (cal: Double, p: Double, c: Double, f: Double) {
        dayMeals.reduce((0, 0, 0, 0)) { acc, m in
            (acc.0 + m.calories, acc.1 + m.protein, acc.2 + m.carbs, acc.3 + m.fat)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 4)

                dateStrip
                    .padding(.top, 2)

                caloriesHeroCard
                    .padding(.horizontal, 20)

                HStack(spacing: 12) {
                    macroMiniCard(
                        title: "Protein",
                        value: totals.p,
                        goal: store.profile.proteinGoal,
                        icon: "bolt.heart.fill",
                        accent: Theme.proteinPurple,
                        bg: LinearGradient(
                            colors: [Theme.proteinBg, Theme.proteinDeep],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    macroMiniCard(
                        title: "Carbs",
                        value: totals.c,
                        goal: store.profile.carbGoal,
                        icon: "leaf.fill",
                        accent: Theme.carbBlue,
                        bg: LinearGradient(
                            colors: [Theme.carbBg, Theme.carbDeep],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    macroMiniCard(
                        title: "Fat",
                        value: totals.f,
                        goal: store.profile.fatGoal,
                        icon: "drop.fill",
                        accent: Theme.fatGreen,
                        bg: LinearGradient(
                            colors: [Theme.fatBg, Theme.fatDeep],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                }
                .padding(.horizontal, 20)

                if !isViewingToday || !dayMeals.isEmpty {
                }

                mealsCard.padding(.horizontal, 20)

                Color.clear.frame(height: 120)
            }
        }
        .background(AmbientBackdrop())
        .sheet(item: $selectedMeal) { meal in
            MealDetailView(meal: meal).environment(store)
                .presentationBackground(Color.white)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            HStack(spacing: 10) {
                Image("AppLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 38, height: 38)
                    .clipShape(.rect(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.black.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
                VStack(alignment: .leading, spacing: -2) {
                    Text("NutriSnap")
                        .font(AppFont.heading(22, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text(greeting)
                        .font(AppFont.body(12, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(AppFont.body(12, weight: .bold))
                    .foregroundStyle(Theme.premiumAmber)
                Text("\(store.profile.streak)")
                    .font(AppFont.body(14, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(Theme.optionGradient)
                    .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
            )
        }
    }

    private var greeting: String {
        let name = store.profile.name.isEmpty ? "friend" : store.profile.name
        let h = cal.component(.hour, from: .now)
        let g = h < 12 ? "Good morning" : (h < 17 ? "Good afternoon" : "Good evening")
        return "\(g), \(name)"
    }

    // MARK: - Date strip (horizontal, past-only scroll)

    private var dateDays: [Date] {
        let today = cal.startOfDay(for: .now)
        return (0..<60).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }.reversed()
    }

    private var dateStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(dateDays, id: \.self) { date in
                        dateCell(date).id(date)
                    }
                }
                .padding(.horizontal, 20)
            }
            .onAppear {
                let today = cal.startOfDay(for: .now)
                DispatchQueue.main.async {
                    proxy.scrollTo(today, anchor: .trailing)
                }
            }
        }
    }

    private func dateCell(_ date: Date) -> some View {
        let isSelected = cal.isDate(date, inSameDayAs: selectedDate)
        let isToday = cal.isDateInToday(date)
        let hasLogs = allMeals.contains { cal.isDate($0.createdAt, inSameDayAs: date) }
        let weekday = date.formatted(.dateTime.weekday(.abbreviated))
        let day = cal.component(.day, from: date)
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                selectedDate = cal.startOfDay(for: date)
            }
        } label: {
            VStack(spacing: 6) {
                Text(weekday.prefix(3))
                    .font(AppFont.body(11, weight: .semibold))
                    .foregroundStyle(isSelected ? Theme.ink : Theme.inkSoft)
                ZStack {
                    Circle()
                        .fill(isSelected ? AnyShapeStyle(Theme.whiteGradient) : AnyShapeStyle(Color.clear))
                        .frame(width: 38, height: 38)
                    Circle()
                        .stroke(
                            isToday && !isSelected ? Color(red: 0.97, green: 0.45, blue: 0.18) : Color.clear,
                            lineWidth: 1.5
                        )
                        .frame(width: 38, height: 38)
                    Text("\(day)")
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(isSelected ? Color.white : Theme.ink)
                }
                Circle()
                    .fill(hasLogs ? Color(red: 0.97, green: 0.45, blue: 0.18) : Color.clear)
                    .frame(width: 4, height: 4)
            }
            .frame(width: 46)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hero calories card (colorful gradient)

    private var caloriesHeroCard: some View {
        let goal = store.profile.calorieGoal
        let pct = goal > 0 ? min(totals.cal / goal, 1) : 0
        let remaining = max(0, Int(goal - totals.cal))
        return HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(isViewingToday ? "Calories eaten" : "Calories that day")
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundStyle(Theme.calorieOrange.opacity(0.9))
                    .textCase(.uppercase)
                    .tracking(0.6)
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("\(Int(totals.cal))")
                        .font(AppFont.heading(42, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text("/\(Int(goal))")
                        .font(AppFont.body(15, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                }
                Text(isViewingToday ? "\(remaining) kcal left today" : "on \(selectedDate.formatted(.dateTime.month(.abbreviated).day()))")
                    .font(AppFont.body(12, weight: .medium))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.55), Color.white.opacity(0.0)],
                            center: .init(x: 0.3, y: 0.25), startRadius: 0, endRadius: 60
                        )
                    )
                Circle()
                    .stroke(Color.black.opacity(0.08), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: max(pct, 0.001))
                    .stroke(
                        AngularGradient(
                            colors: [Theme.premiumGold, Theme.calorieOrange, Color(red: 0.98, green: 0.35, blue: 0.15), Theme.premiumGold],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: Theme.calorieOrange.opacity(0.55), radius: 6, y: 0)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.white.opacity(0.75)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.9), lineWidth: 1)
                    )
                    .shadow(color: Theme.calorieOrange.opacity(0.35), radius: 8, y: 3)
                Image(systemName: "flame.fill")
                    .font(AppFont.heading(24, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Theme.calorieOrange, Color(red: 0.96, green: 0.30, blue: 0.10)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .shadow(color: Theme.calorieOrange.opacity(0.5), radius: 4, y: 1)
            }
            .frame(width: 82, height: 82)
        }
        .padding(18)
        .background(
            ZStack {
                LinearGradient(
                    colors: [Theme.calorieBg, Theme.calorieDeep],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                LinearGradient(
                    colors: [Color.white.opacity(0.42), Color.white.opacity(0.0), Color.black.opacity(0.10)],
                    startPoint: .top, endPoint: .bottom
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Color.white.opacity(0.55), .clear],
                    center: .init(x: 0.15, y: 0.1), startRadius: 0, endRadius: 220
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Theme.calorieOrange.opacity(0.35), .clear],
                    center: .init(x: 0.95, y: 0.9), startRadius: 0, endRadius: 220
                )
                .blendMode(.plusLighter)
            }
            .clipShape(.rect(cornerRadius: 24, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Theme.calorieOrange.opacity(0.45)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .trim(from: 0.0, to: 0.5)
                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                .blur(radius: 0.5)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 5)
        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
    }

    // MARK: - Macro mini-card (colorful)

    private func macroMiniCard(
        title: String, value: Double, goal: Double,
        icon: String, accent: Color, bg: LinearGradient
    ) -> some View {
        let pct = goal > 0 ? min(value / goal, 1.0) : 0
        return VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle().fill(accent.opacity(0.18))
                Image(systemName: icon)
                    .font(AppFont.body(13, weight: .bold))
                    .foregroundStyle(accent)
            }
            .frame(width: 30, height: 30)

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(Int(value))")
                    .font(AppFont.heading(22, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("/\(Int(goal))g")
                    .font(AppFont.body(11, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
            }

            Text(title)
                .font(AppFont.body(11, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .textCase(.uppercase)
                .tracking(0.5)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.08))
                    Capsule().fill(accent)
                        .frame(width: max(4, geo.size.width * pct))
                }
            }
            .frame(height: 5)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                bg
                LinearGradient(
                    colors: [Color.white.opacity(0.35), Color.white.opacity(0.0), Color.black.opacity(0.08)],
                    startPoint: .top, endPoint: .bottom
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Color.white.opacity(0.4), .clear],
                    center: .init(x: 0.2, y: 0.1), startRadius: 0, endRadius: 120
                )
                .blendMode(.plusLighter)
            }
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.5), accent.opacity(0.22)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .trim(from: 0.0, to: 0.5)
                .stroke(Color.white.opacity(0.24), lineWidth: 1)
                .blur(radius: 0.4)
        )
        .shadow(color: Color.black.opacity(0.07), radius: 6, y: 3)
        .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)
    }

    // MARK: - Insight

    private var statsSnapshotCard: some View {
        let goal = store.profile.calorieGoal
        let calPct = goal > 0 ? min(totals.cal / goal, 1) : 0
        let pPct = store.profile.proteinGoal > 0 ? min(totals.p / store.profile.proteinGoal, 1) : 0
        let cPct = store.profile.carbGoal > 0 ? min(totals.c / store.profile.carbGoal, 1) : 0
        let fPct = store.profile.fatGoal > 0 ? min(totals.f / store.profile.fatGoal, 1) : 0
        let avgPct = (calPct + pPct + cPct + fPct) / 4
        let bars: [(String, Double, Color)] = [
            ("Cals", calPct, Theme.calorieOrange),
            ("P", pPct, Theme.proteinPurple),
            ("C", cPct, Theme.carbBlue),
            ("F", fPct, Theme.fatGreen)
        ]
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(Color.black.opacity(0.08), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: avgPct)
                        .stroke(
                            LinearGradient(
                                colors: [Theme.premiumGold, Theme.calorieOrange, Theme.proteinPurple],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: avgPct)
                    Text("\(Int(avgPct * 100))%")
                        .font(AppFont.body(13, weight: .heavy))
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                }
                .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 3) {
                    Text(isViewingToday ? "TODAY AT A GLANCE" : "THAT DAY")
                        .font(AppFont.body(10, weight: .heavy))
                        .foregroundStyle(Theme.premiumGold)
                        .tracking(1.1)
                    Text(glanceHeadline(avg: avgPct))
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(bars.enumerated()), id: \.offset) { _, item in
                    statBar(label: item.0, pct: item.1, color: item.2)
                }
            }
            .frame(height: 76)

            HStack(spacing: 10) {
                miniStatChip(icon: "fork.knife", label: "\(dayMeals.count) \(dayMeals.count == 1 ? "meal" : "meals")", tint: Theme.calorieOrange)
                miniStatChip(icon: "flame.fill", label: "\(Int(totals.cal)) kcal", tint: Theme.premiumAmber)
                if isViewingToday {
                    miniStatChip(icon: "target", label: "\(max(0, Int(goal - totals.cal))) left", tint: Theme.carbBlue)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .background {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.96, green: 0.92, blue: 1.00),
                        Color(red: 0.92, green: 0.88, blue: 1.00),
                        Color(red: 0.88, green: 0.84, blue: 0.98)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(red: 1.00, green: 0.55, blue: 0.20).opacity(0.32), .clear],
                    center: .topLeading, startRadius: 0, endRadius: 260
                )
                .blendMode(.screen)
                RadialGradient(
                    colors: [Color(red: 0.35, green: 0.55, blue: 1.00).opacity(0.22), .clear],
                    center: .bottomTrailing, startRadius: 0, endRadius: 260
                )
                .blendMode(.screen)
            }
            .clipShape(.rect(cornerRadius: 22, style: .continuous))
        }
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.22),
                            Color(red: 1.00, green: 0.75, blue: 0.30).opacity(0.35),
                            Color.black.opacity(0.08)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color(red: 0.55, green: 0.25, blue: 0.75).opacity(0.28), radius: 16, y: 8)
    }

    private func statBar(label: String, pct: Double, color: Color) -> some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.black.opacity(0.08))
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.55)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .frame(height: max(4, geo.size.height * pct))
                        .shadow(color: color.opacity(0.5), radius: 6, y: 2)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: pct)
                }
            }
            Text(label)
                .font(AppFont.body(10, weight: .heavy))
                .foregroundStyle(Theme.inkSoft)
                .tracking(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private func miniStatChip(icon: String, label: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(AppFont.body(10, weight: .bold))
                .foregroundStyle(tint)
            Text(label)
                .font(AppFont.body(11, weight: .bold))
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Color.black.opacity(0.08), in: .capsule)
        .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))
    }

    private func glanceHeadline(avg: Double) -> String {
        if !isViewingToday {
            if totals.cal == 0 { return "Nothing logged on this day." }
            return "\(Int(totals.cal)) kcal · \(Int(totals.p))g protein logged."
        }
        if totals.cal == 0 { return "Start the day — tap + to log a meal." }
        if avg >= 0.95 { return "Dialled in — goals nearly met." }
        if avg >= 0.6 { return "On pace — steady progress." }
        if avg >= 0.3 { return "Getting there — a little more to go." }
        return "Day just starting — log your next meal."
    }

    // MARK: - Meals list

    private var mealsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(isViewingToday ? "Recently uploaded" : "Meals")
                    .font(AppFont.body(17, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                if !dayMeals.isEmpty {
                    Text("\(dayMeals.count) \(dayMeals.count == 1 ? "meal" : "meals")")
                        .font(AppFont.body(12, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                }
            }

            if dayMeals.isEmpty {
                VStack(spacing: 10) {
                    Text(isViewingToday ? "No meals yet today" : "Nothing logged")
                        .font(AppFont.body(15, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    if isViewingToday {
                        Text("Tap + to snap or describe your meal.")
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.inkSoft)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
            } else {
                VStack(spacing: 10) {
                    ForEach(dayMeals) { meal in
                        Button { selectedMeal = meal } label: {
                            MealCard(meal: meal)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - MealCard (rich, image + nutrition inline)

struct MealCard: View {
    let meal: Meal

    // Soft pastel palettes — colour hint with light whitish card base
    private static let palettes: [(Color, Color, Color)] = [
        (Color(red: 0.98, green: 0.94, blue: 1.00), Color(red: 0.94, green: 0.88, blue: 0.99), Color(red: 0.62, green: 0.30, blue: 0.85)),
        (Color(red: 0.93, green: 0.96, blue: 1.00), Color(red: 0.86, green: 0.92, blue: 1.00), Color(red: 0.22, green: 0.52, blue: 0.95)),
        (Color(red: 0.92, green: 0.98, blue: 0.94), Color(red: 0.84, green: 0.95, blue: 0.88), Color(red: 0.22, green: 0.68, blue: 0.45)),
        (Color(red: 1.00, green: 0.95, blue: 0.88), Color(red: 1.00, green: 0.90, blue: 0.78), Color(red: 0.97, green: 0.48, blue: 0.10)),
        (Color(red: 1.00, green: 0.93, blue: 0.94), Color(red: 1.00, green: 0.87, blue: 0.89), Color(red: 0.94, green: 0.32, blue: 0.45)),
        (Color(red: 0.95, green: 0.95, blue: 1.00), Color(red: 0.88, green: 0.89, blue: 1.00), Color(red: 0.42, green: 0.44, blue: 0.92)),
        (Color(red: 1.00, green: 0.97, blue: 0.86), Color(red: 1.00, green: 0.93, blue: 0.74), Color(red: 0.92, green: 0.68, blue: 0.15)),
        (Color(red: 0.90, green: 0.96, blue: 1.00), Color(red: 0.82, green: 0.93, blue: 1.00), Color(red: 0.22, green: 0.58, blue: 0.92))
    ]

    private var palette: (Color, Color, Color) {
        var hash: UInt64 = 5381
        for b in meal.id.uuidString.utf8 { hash = (hash &* 33) &+ UInt64(b) }
        return Self.palettes[Int(hash % UInt64(Self.palettes.count))]
    }

    var body: some View {
        let (start, end, accent) = palette
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(colors: [accent.opacity(0.18), accent.opacity(0.04)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                if let data = meal.imageData, let ui = UIImage(data: data) {
                    Image(uiImage: ui).resizable().aspectRatio(contentMode: .fill)
                        .allowsHitTesting(false)
                } else {
                    Text(String(meal.name.prefix(1)).uppercased())
                        .font(AppFont.heading(26, weight: .bold))
                        .foregroundStyle(accent.opacity(0.95))
                }
            }
            .frame(width: 68, height: 68)
            .clipShape(.rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(accent.opacity(0.22), lineWidth: 1))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(meal.name)
                        .font(AppFont.body(15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Spacer()
                    Text(meal.createdAt.formatted(date: .omitted, time: .shortened))
                        .font(AppFont.body(11, weight: .medium))
                        .foregroundStyle(Theme.inkSoft)
                }
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(AppFont.body(10, weight: .bold))
                        .foregroundStyle(accent)
                    Text("\(Int(meal.calories)) Calories")
                        .font(AppFont.body(13, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                }
                HStack(spacing: 8) {
                    macroTag(label: "P", color: Theme.proteinPurple, value: "\(Int(meal.protein))g")
                    macroTag(label: "C", color: Theme.carbBlue, value: "\(Int(meal.carbs))g")
                    macroTag(label: "F", color: Theme.fatGreen, value: "\(Int(meal.fat))g")
                }
            }
        }
        .padding(12)
        .background(
            ZStack {
                LinearGradient(colors: [start.opacity(0.92), end.opacity(0.96)], startPoint: .topLeading, endPoint: .bottomTrailing)
                LinearGradient(
                    colors: [Color.white.opacity(0.6), Color.white.opacity(0.0), Color.black.opacity(0.07)],
                    startPoint: .top, endPoint: .bottom
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Color.white.opacity(0.85), .clear],
                    center: .init(x: 0.2, y: 0.1), startRadius: 0, endRadius: 160
                )
                .blendMode(.plusLighter)
            }
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.9), accent.opacity(0.25)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .trim(from: 0.0, to: 0.5)
                .stroke(Color.white.opacity(0.22), lineWidth: 1)
                .blur(radius: 0.4)
        )
        .shadow(color: Color.black.opacity(0.09), radius: 10, y: 4)
    }

    private func macroTag(label: String, color: Color, value: String) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(AppFont.body(10, weight: .heavy))
                .foregroundStyle(color)
            Text(value)
                .font(AppFont.body(11, weight: .semibold))
                .foregroundStyle(Theme.ink.opacity(0.85))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.white.opacity(0.55), in: .capsule)
        .overlay(Capsule().stroke(color.opacity(0.18), lineWidth: 1))
    }
}

// Legacy MealRow kept for CalendarHistoryView compatibility
struct MealRow: View {
    let meal: Meal

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(Theme.cream)
                Text(meal.emoji).font(AppFont.body(22))
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(meal.name)
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text("\(Int(meal.calories)) kcal · \(meal.createdAt.formatted(date: .omitted, time: .shortened))")
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(meal.fat))g fat")
                    .font(AppFont.body(13, weight: .semibold))
                    .foregroundStyle(Theme.fatGreen)
                Text("\(Int(meal.protein))g protein")
                    .font(AppFont.body(11))
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .padding(.vertical, 10)
    }
}
