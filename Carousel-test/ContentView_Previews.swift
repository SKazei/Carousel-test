import SwiftUI

struct SocialCardView: View {
    let title: String
    let subtitle: String
    let gradient: LinearGradient
    let logo: Image

    var body: some View {
        GeometryReader { geo in
            let cornerRadius: CGFloat = 22
            VStack(alignment: .leading, spacing: 18) {
                // Header (logo/title)
                HStack {
                    logo
                        .resizable()
                        .scaledToFit()
                        .frame(height: min(34, geo.size.height * 0.12))
                        .accessibilityHidden(true)
                    Spacer()
                }

                // Title
                Text("Create for \(title).")
                    .font(.system(.title2, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(nil)

                // Subtitle
                Text(subtitle)
                    .font(.system(.body))
                    .foregroundColor(.white.opacity(0.95))
                    .lineLimit(nil)

                Spacer()

                // Buttons row
                HStack(spacing: 22) {
                    actionButton(systemName: "pencil", label: "type")
                    actionButton(systemName: "mic.fill", label: "speak")
                    actionButton(systemName: "slider.horizontal.3", label: "settings")
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 6)
        }
        .frame(height: 230) // можно менять, или делать динамическим
    }

    @ViewBuilder
    private func actionButton(systemName: String, label: String) -> some View {
        Button(action: {
            // действие
        }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 48, height: 48)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                        )
                    Image(systemName: systemName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }
                Text(label)
                    .font(.system(.caption))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel(label)
        .contentShape(Rectangle()) // удобнее тапить по вертикали
    }
}

struct ContentView1: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SocialCardView(
                    title: "LinkedIn",
                    subtitle: "Type or speak your idea. We will turn it into a post or carousel ready to share on LinkedIn.",
                    gradient: LinearGradient(
                        gradient: Gradient(colors: [Color(red: 12/255, green: 85/255, blue: 140/255),
                                                    Color(red: 39/255, green: 126/255, blue: 180/255)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    logo: Image(systemName: "link") // замените на свой логотип
                )
                .frame(height: 240)

                SocialCardView(
                    title: "Instagram",
                    subtitle: "Type or speak your idea. We will turn it into posts or carousels ready to share on Instagram.",
                    gradient: LinearGradient(
                        gradient: Gradient(colors: [Color(red: 170/255, green: 64/255, blue: 100/255),
                                                    Color(red: 220/255, green: 150/255, blue: 110/255)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    logo: Image(systemName: "camera")
                )
                .frame(height: 240)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 24)
        }
        .background(Color(UIColor.systemBackground))
        .edgesIgnoringSafeArea(.bottom)
    }
}

// Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ContentView1()
                .previewDevice("iPhone 14 Pro")
            ContentView1()
                .previewDevice("iPhone SE (2nd generation)")
                .environment(\.sizeCategory, .accessibilityExtraLarge)
        }
    }
}
