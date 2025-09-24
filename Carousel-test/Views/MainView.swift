import SwiftUI

public struct MainView: View {
    @ObservedObject private var coordinator: MainCoordinator
    private let platformService: PlatformServiceProtocol

    @State private var viewModels: [PlatformCardViewModel] = []

    public init(coordinator: MainCoordinator = MainCoordinator(),
                platformService: PlatformServiceProtocol = PlatformService()) {
        self.coordinator = coordinator
        self.platformService = platformService
    }

    public var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    ForEach(viewModels) { vm in
                        PlatformCard(
                            viewModel: vm,
                            onType: { platform in
                                coordinator.handleType(for: platform)
                            },
                            onSpeak: { platform in
                                coordinator.handleSpeak(for: platform)
                            },
                            onSettings: { platform in
                                coordinator.handleSettings(for: platform)
                            }
                        )
                        .containerRelativeFrame([.vertical], alignment: .center) { length, axis in
                            axis == .vertical ? length * 0.48 : length
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .padding(.bottom)
            }
            .background(DesignTokens.Colors.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    ToolbarIconButton(systemName: "line.3.horizontal") { }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    ToolbarIconButton(systemName: "info.circle") { }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .task {
                setupViewModels()
            }
            .navigationDestination(for: MainCoordinator.Destination.self) { destination in
                switch destination {
                case .voice:
                    if let flow = coordinator.contentFlow {
                        VoiceRecordView(
                            flow: flow,
                            onNext: {
                                coordinator.goToChooseStyle()
                            },
                            onCancel: {
                                coordinator.finishFlow()
                            }
                        )
                    }
                case .type:
                    if let flow = coordinator.contentFlow {
                        TypeComposeView(flow: flow) {
                            coordinator.goToChooseStyle()
                        }
                    }
                case .style:
                    if let flow = coordinator.contentFlow {
                        ChooseStyleView(flow: flow) {
                            coordinator.goToChooseFormat()
                        }
                    }
                case .format:
                    if let flow = coordinator.contentFlow {
                        ChooseFormatView(flow: flow) {
                            coordinator.finishFlow()
                        }
                    }
                }
            }
        }
    }

    private func setupViewModels() {
        let platforms = platformService.availablePlatforms()
        viewModels = platforms.map { PlatformCardViewModel(platform: $0) }
    }
}

// MARK: - Preview

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView(coordinator: MainCoordinator(),
                  platformService: MockPlatformService())
            .preferredColorScheme(.dark)
    }
}
