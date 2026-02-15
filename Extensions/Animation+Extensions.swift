import SwiftUI

extension Animation {
    static let gentleEase = Animation.easeInOut(duration: 0.5)
    static let quickEase = Animation.easeInOut(duration: 0.3)
    static let slowEase = Animation.easeInOut(duration: 0.8)
    static let springBounce = Animation.spring(response: 0.4, dampingFraction: 0.6)
    static let springGentle = Animation.spring(response: 0.5, dampingFraction: 0.8)
}

extension AnyTransition {
    static let fadeAndScale = AnyTransition.opacity.combined(with: .scale(scale: 0.9))
    static let slideFromBottom = AnyTransition.move(edge: .bottom).combined(with: .opacity)
    static let slideFromRight = AnyTransition.move(edge: .trailing).combined(with: .opacity)
}

extension View {
    func cardStyle() -> some View {
        self
            .background(Color.themeCard)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.bodyLarge)
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.themePrimary)
            .cornerRadius(12)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .font(.bodyLarge)
            .foregroundColor(.themePrimary)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.themeCard)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.themePrimary, lineWidth: 1)
            )
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension CGFloat {
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24
    static let spacingXL: CGFloat = 32
}
