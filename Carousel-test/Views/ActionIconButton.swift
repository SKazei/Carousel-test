import SwiftUI

struct ActionIconButton: View {
    let systemName: String
    let label: String
    let action: () -> Void
    var size: CGFloat = 56
    var iconSize: CGFloat = 20

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: size, height: size)
                        .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 0.5))
                    Image(systemName: systemName)
                        .font(.system(size: iconSize, weight: .semibold))
                        .foregroundColor(.white)
                }
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel(label)
        .contentShape(Rectangle())
    }
}
