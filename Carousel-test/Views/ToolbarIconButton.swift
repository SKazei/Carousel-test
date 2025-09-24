import SwiftUI

struct ToolbarIconButton: View {
    let systemName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
//                .foregroundColor(.white))
        }
        .buttonStyle(.plain)
    }
}
