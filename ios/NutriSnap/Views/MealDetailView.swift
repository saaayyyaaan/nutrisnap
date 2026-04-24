import SwiftUI
import SwiftData
import PhotosUI

struct MealDetailView: View {
    @Environment(NutriSnapStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    macros.padding(.horizontal, 20)
                    if !meal.insight.isEmpty { insight.padding(.horizontal, 20) }
                    microGrid.padding(.horizontal, 20)
                    if !meal.ingredients.isEmpty {
                        ingredients.padding(.horizontal, 20)
                    }
                    deleteButton.padding(.horizontal, 20).padding(.top, 8)
                    Color.clear.frame(height: 20)
                }
            }
            .background(Theme.bgGradient.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.tint(Theme.ink).fontWeight(.semibold)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomTrailing) {
                if let data = meal.imageData, let img = UIImage(data: data) {
                    Theme.cardElevated
                        .frame(height: 240)
                        .overlay {
                            Image(uiImage: img)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .allowsHitTesting(false)
                        }
                } else {
                    ZStack {
                        Theme.cardGradient
                        Text(String(meal.name.prefix(1)).uppercased())
                            .font(AppFont.heading(96, weight: .heavy))
                            .foregroundStyle(Theme.ink.opacity(0.35))
                    }
                    .frame(height: 220)
                }

                PhotosPicker(selection: $photoItem, matching: .images) {
                    HStack(spacing: 6) {
                        Image(systemName: meal.imageData == nil ? "camera.fill" : "pencil")
                            .font(AppFont.body(13, weight: .bold))
                        Text(meal.imageData == nil ? "Add photo" : "Edit")
                            .font(AppFont.body(13, weight: .semibold))
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(.ultraThinMaterial, in: .capsule)
                    .overlay(Capsule().stroke(Color.black.opacity(0.15), lineWidth: 1))
                }
                .padding(14)
            }
            .onChange(of: photoItem) { _, newItem in
                Task {
                    if let item = newItem,
                       let data = try? await item.loadTransferable(type: Data.self),
                       let ui = UIImage(data: data),
                       let jpeg = ui.jpegData(compressionQuality: 0.7) {
                        await MainActor.run {
                            meal.imageData = jpeg
                            try? store.context.save()
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(meal.name)
                    .font(AppFont.heading(30, weight: .bold))
                    .foregroundStyle(Theme.ink)
                HStack(spacing: 10) {
                    if !meal.servingSize.isEmpty {
                        Text(meal.servingSize).font(AppFont.body(14)).foregroundStyle(Theme.inkSoft)
                        Text("·").foregroundStyle(Theme.inkSoft)
                    }
                    Text(meal.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(AppFont.body(14)).foregroundStyle(Theme.inkSoft)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var macros: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                BigMacro(
                    value: Int(meal.calories), unit: "kcal", label: "Calories",
                    accent: Theme.calorieOrange,
                    gradient: LinearGradient(
                        colors: [Theme.calorieBg, Theme.calorieDeep],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                BigMacro(
                    value: Int(meal.protein), unit: "g", label: "Protein",
                    accent: Theme.proteinPurple,
                    gradient: LinearGradient(
                        colors: [Theme.proteinBg, Theme.proteinDeep],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
            }
            HStack(spacing: 12) {
                BigMacro(
                    value: Int(meal.carbs), unit: "g", label: "Carbs",
                    accent: Theme.carbBlue,
                    gradient: LinearGradient(
                        colors: [Theme.carbBg, Theme.carbDeep],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                BigMacro(
                    value: Int(meal.fat), unit: "g", label: "Fat",
                    accent: Theme.fatGreen,
                    gradient: LinearGradient(
                        colors: [Theme.fatBg, Theme.fatDeep],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
            }
        }
    }

    private var insight: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "sparkles").foregroundStyle(Theme.proteinPurple)
            Text(meal.insight).font(AppFont.body(15)).foregroundStyle(Theme.ink)
            Spacer(minLength: 0)
        }
        .padding(16)
        .glossyCard(cornerRadius: 20, highlightOpacity: 0.25, shadowOpacity: 0.06, shadowRadius: 8)
    }

    private var microGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Micronutrients")
                .font(AppFont.body(13, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .textCase(.uppercase)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                MicroCell(label: "Fiber", value: "\(fmt(meal.fiber))g", icon: "leaf.fill", color: Theme.fatGreen)
                MicroCell(label: "Sugar", value: "\(fmt(meal.sugar))g", icon: "cube.fill", color: Theme.calorieOrange)
                MicroCell(label: "Sodium", value: "\(Int(meal.sodium))mg", icon: "drop.triangle.fill", color: Theme.carbBlue)
                MicroCell(label: "Sat. fat", value: "\(fmt(meal.saturatedFat))g", icon: "drop.fill", color: Theme.calorieOrange)
                MicroCell(label: "Potassium", value: "\(Int(meal.potassium))mg", icon: "bolt.heart.fill", color: Theme.proteinPurple)
            }
        }
    }

    private var ingredients: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ingredients")
                .font(AppFont.body(13, weight: .semibold))
                .foregroundStyle(Theme.inkSoft)
                .textCase(.uppercase)
            FlexibleTags(tags: meal.ingredients, bg: Theme.cardElevated)
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            store.delete(meal)
            dismiss()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trash.fill")
                Text("Delete meal")
            }
            .font(AppFont.body(16, weight: .semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.95, green: 0.28, blue: 0.32),
                        Color(red: 0.72, green: 0.12, blue: 0.18)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                in: .capsule
            )
            .overlay(
                Capsule().stroke(
                    LinearGradient(
                        colors: [Color.black.opacity(0.35), Color.black.opacity(0.05)],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            )
            .foregroundStyle(.white)
            .shadow(color: Color(red: 0.85, green: 0.15, blue: 0.20).opacity(0.45), radius: 16, y: 6)
        }
    }

    private func fmt(_ v: Double) -> String {
        v.rounded() == v ? "\(Int(v))" : String(format: "%.1f", v)
    }
}

struct BigMacro: View {
    let value: Int
    let unit: String
    let label: String
    let accent: Color
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text("\(value)")
                    .font(AppFont.heading(34, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(unit)
                    .font(AppFont.body(15, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
            }
            Text(label)
                .font(AppFont.body(11, weight: .semibold))
                .foregroundStyle(accent)
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            ZStack {
                gradient
                LinearGradient(
                    colors: [Color.white.opacity(0.35), Color.white.opacity(0.0), Color.black.opacity(0.08)],
                    startPoint: .top, endPoint: .bottom
                )
                .blendMode(.plusLighter)
                RadialGradient(
                    colors: [Color.white.opacity(0.4), .clear],
                    center: .init(x: 0.2, y: 0.1), startRadius: 0, endRadius: 140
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
        .shadow(color: Color.black.opacity(0.09), radius: 10, y: 4)
    }
}

struct MicroCell: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(color.opacity(0.15))
                Image(systemName: icon).font(AppFont.body(12, weight: .bold)).foregroundStyle(color)
            }
            .frame(width: 30, height: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(AppFont.body(12)).foregroundStyle(Theme.inkSoft)
                Text(value).font(AppFont.body(16, weight: .semibold)).foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.card, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.hairline, lineWidth: 1))
    }
}
