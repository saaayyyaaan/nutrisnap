import SwiftUI

struct AppLogoMark: View {
    var size: CGFloat = 120
    var cornerRadiusRatio: CGFloat = 0.22
    var shadow: Bool = true

    var body: some View {
        Image("AppLogo")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * cornerRadiusRatio, style: .continuous))
            .shadow(color: shadow ? Color.black.opacity(0.22) : .clear,
                    radius: shadow ? size * 0.18 : 0,
                    y: shadow ? size * 0.10 : 0)
    }
}
