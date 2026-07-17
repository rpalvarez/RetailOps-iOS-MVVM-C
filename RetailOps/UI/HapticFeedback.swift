import SwiftUI
import UIKit

private struct HapticFeedbackModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(TapGesture().onEnded { UIImpactFeedbackGenerator(style: .light).impactOccurred() })
    }
}

extension View { func hapticFeedback() -> some View { modifier(HapticFeedbackModifier()) } }

