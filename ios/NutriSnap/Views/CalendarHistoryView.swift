import SwiftUI
import SwiftData

struct CalendarHistoryView: View {
    @Environment(NutriSnapStore.self) private var store
    @Query(sort: \Meal.createdAt, order: .reverse) private var meals: [Meal]
    @State private var monthAnchor: Date = Calendar.current.startOfDay(for: .now)
    @State private var selected: Date = Calendar.current.startOfDay(for: .now)
    @State private var selectedMeal: Meal?

    private var cal: Calendar { Calendar.current }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header.padding(.horizontal, 20).padding(.top, 4)
                monthCard.padding(.horizontal, 20)
                dayCard.padding(.horizontal, 20)
                Color.clear.frame(height: 120)
            }
        }
        .background(AmbientBackdrop())
        .sheet(item: $selectedMeal) { m in
            MealDetailView(meal: m).environment(store)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("History")
                    .font(AppFont.heading(28, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Text("Every day tells a story.")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
        }
    }

    private var monthCard: some View {
        VStack(spacing: 18) {
            HStack {
                Button {
                    withAnimation(.spring) {
                        monthAnchor = cal.date(byAdding: .month, value: -1, to: monthAnchor) ?? monthAnchor
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(AppFont.body(14, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 40, height: 40)
                        .background(Theme.cardElevated, in: .circle)
                        .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(monthAnchor.formatted(.dateTime.month(.wide)))
                        .font(AppFont.heading(22, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Text(monthAnchor.formatted(.dateTime.year()))
                        .font(AppFont.body(11, weight: .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .tracking(1.5)
                }
                Spacer()
                Button {
                    withAnimation(.spring) {
                        monthAnchor = cal.date(byAdding: .month, value: 1, to: monthAnchor) ?? monthAnchor
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(AppFont.body(14, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 40, height: 40)
                        .background(Theme.cardElevated, in: .circle)
                        .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                }
            }

            HStack {
                ForEach(weekdayLabels, id: \.self) { w in
                    Text(w).font(AppFont.body(12, weight: .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .tracking(1)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 8) {
                ForEach(monthCells, id: \.id) { cell in
                    if let date = cell.date {
                        dayCell(date)
                    } else {
                        Color.clear.frame(height: 48)
                    }
                }
            }

            HStack(spacing: 14) {
                legendDot(color: Theme.accent, label: "Logged")
                legendDot(color: Theme.fatGreen, label: "Goal hit")
                Spacer()
            }
            .padding(.top, 4)
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.14, green: 0.14, blue: 0.17),
                    Color(red: 0.08, green: 0.08, blue: 0.10)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            in: .rect(cornerRadius: 28, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.18), Color.white.opacity(0.04)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 22, y: 10)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label)
                .font(AppFont.body(11, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
        }
    }

    private func dayCell(_ date: Date) -> some View {
        let isSelected = cal.isDate(date, inSameDayAs: selected)
        let isToday = cal.isDateInToday(date)
        let hit = dayHitsGoal(date)
        let hasMeals = !mealsOn(date).isEmpty
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring) { selected = cal.startOfDay(for: date) }
        } label: {
            VStack(spacing: 4) {
                Text("\(cal.component(.day, from: date))")
                    .font(AppFont.body(16, weight: isSelected || isToday ? .bold : .semibold))
                    .foregroundStyle(isSelected ? Color.black : (isToday ? Theme.ink : Theme.ink.opacity(0.78)))
                Circle()
                    .fill(hit ? Theme.fatGreen : (hasMeals ? Theme.accent : Color.clear))
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background {
                if isSelected {
                    Circle()
                        .fill(Theme.whiteGradient)
                        .frame(width: 42, height: 42)
                        .shadow(color: Color.white.opacity(0.35), radius: 10, y: 0)
                } else if isToday {
                    Circle()
                        .stroke(Theme.accent.opacity(0.55), lineWidth: 1.5)
                        .frame(width: 42, height: 42)
                } else if hasMeals || hit {
                    Circle()
                        .fill(Color.white.opacity(0.04))
                        .frame(width: 42, height: 42)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var dayCard: some View {
        let dayMeals = mealsOn(selected)
        let totals = dayMeals.reduce((0.0, 0.0, 0.0, 0.0)) { acc, m in
            (acc.0 + m.calories, acc.1 + m.protein, acc.2 + m.carbs, acc.3 + m.fat)
        }
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(selected.formatted(date: .complete, time: .omitted))
                    .font(AppFont.body(17, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Spacer()
            }
            if dayMeals.isEmpty {
                VStack(spacing: 6) {
                    Text("🌱").font(AppFont.body(38))
                    Text("Nothing logged").font(AppFont.body(15, weight: .semibold)).foregroundStyle(Theme.ink)
                    Text("Pick another day.").font(AppFont.body(13)).foregroundStyle(Theme.inkSoft)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                HStack(spacing: 10) {
                    BigMacro(
                        value: Int(totals.0), unit: "kcal", label: "Calories",
                        accent: Color(red: 0.97, green: 0.45, blue: 0.18),
                        gradient: LinearGradient(
                            colors: [Color(red: 1.0, green: 0.95, blue: 0.82),
                                     Color(red: 1.0, green: 0.89, blue: 0.74)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    BigMacro(
                        value: Int(totals.1), unit: "g", label: "Protein",
                        accent: Color(red: 0.96, green: 0.38, blue: 0.45),
                        gradient: LinearGradient(
                            colors: [Color(red: 1.0, green: 0.92, blue: 0.93),
                                     Color(red: 1.0, green: 0.86, blue: 0.88)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                }
                HStack(spacing: 10) {
                    BigMacro(
                        value: Int(totals.2), unit: "g", label: "Carbs",
                        accent: Color(red: 0.20, green: 0.62, blue: 0.34),
                        gradient: LinearGradient(
                            colors: [Color(red: 0.88, green: 0.97, blue: 0.88),
                                     Color(red: 0.78, green: 0.93, blue: 0.80)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    BigMacro(
                        value: Int(totals.3), unit: "g", label: "Fat",
                        accent: Color(red: 0.28, green: 0.52, blue: 0.95),
                        gradient: LinearGradient(
                            colors: [Color(red: 0.90, green: 0.94, blue: 1.0),
                                     Color(red: 0.82, green: 0.89, blue: 1.0)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                }
                VStack(spacing: 0) {
                    ForEach(dayMeals) { meal in
                        Button { selectedMeal = meal } label: { MealRow(meal: meal) }
                            .buttonStyle(.plain)
                        if meal.id != dayMeals.last?.id { Divider().opacity(0.4) }
                    }
                }
                .padding(.top, 4)
            }
        }
        .softCard(padding: 18)
    }

    private var weekdayLabels: [String] {
        let df = DateFormatter()
        df.locale = .current
        let symbols = df.veryShortWeekdaySymbols ?? ["S","M","T","W","T","F","S"]
        let first = cal.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    private struct MonthCell: Identifiable { let id = UUID(); let date: Date? }

    private var monthCells: [MonthCell] {
        guard let monthInterval = cal.dateInterval(of: .month, for: monthAnchor) else { return [] }
        let firstDay = monthInterval.start
        let daysInMonth = cal.range(of: .day, in: .month, for: firstDay)?.count ?? 30
        let firstWeekday = cal.component(.weekday, from: firstDay)
        let leading = (firstWeekday - cal.firstWeekday + 7) % 7
        var cells: [MonthCell] = []
        for _ in 0..<leading { cells.append(MonthCell(date: nil)) }
        for d in 0..<daysInMonth {
            if let date = cal.date(byAdding: .day, value: d, to: firstDay) {
                cells.append(MonthCell(date: date))
            }
        }
        while cells.count % 7 != 0 { cells.append(MonthCell(date: nil)) }
        return cells
    }

    private func mealsOn(_ date: Date) -> [Meal] {
        meals.filter { cal.isDate($0.createdAt, inSameDayAs: date) }
    }

    private func dayHitsGoal(_ date: Date) -> Bool {
        let dayMeals = mealsOn(date)
        let total = dayMeals.reduce(0) { $0 + $1.calories }
        let goal = store.profile.calorieGoal
        guard goal > 0, total > 0 else { return false }
        return total >= goal * 0.8 && total <= goal * 1.1
    }
}
