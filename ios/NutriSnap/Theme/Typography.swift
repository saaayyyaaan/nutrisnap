import SwiftUI

enum AppFont {
    static func heading(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

extension Font {
    static func app(_ size: CGFloat, weight: Font.Weight = .regular, heading: Bool = false) -> Font {
        heading ? AppFont.heading(size, weight: weight) : AppFont.body(size, weight: weight)
    }
}
