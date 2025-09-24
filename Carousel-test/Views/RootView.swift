import SwiftUI

public struct RootView: View {
    @StateObject private var coordinator = MainCoordinator()
    
    public var body: some View {
        MainView(coordinator: coordinator)
    }
}
