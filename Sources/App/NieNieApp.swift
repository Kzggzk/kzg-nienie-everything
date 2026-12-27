import SwiftUI

// MARK: - NieNie Everything Main App Entry Point

@main
struct NieNieApp: App {
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var viewModel = NieNieViewModel(
        enableHardwareAudio: !ProcessInfo.processInfo.arguments.contains("--uitest-no-audio"),
        isUITesting: ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--uitest-") })
    )

    @State private var hasAppliedLaunchArguments: Bool = false

    var body: some Scene {
        WindowGroup {
            NieNieAppRootContainer(viewModel: viewModel)
                .preferredColorScheme(viewModel.themeMode.preferredColorScheme)
                .onAppear {
                    if hasAppliedLaunchArguments == false {
                        hasAppliedLaunchArguments = true
                        viewModel.handleLaunchArguments(ProcessInfo.processInfo.arguments)
                    }
                    viewModel.startLoopIfNeeded()
                }
                .onOpenURL { url in
                    viewModel.handleDeepLink(url)
                }
                .onChange(of: scenePhase) { _, newPhase in
                    viewModel.handleScenePhase(newPhase)
                }
        }
    }
}

// MARK: - Resolved Theme & Language Environment Injector

private struct NieNieAppRootContainer: View {
    @ObservedObject var viewModel: NieNieViewModel
    @Environment(\.colorScheme) private var systemColorScheme

    var body: some View {
        let palette = NieNiePalette.resolved(
            mode: viewModel.themeMode,
            systemScheme: systemColorScheme
        )

        ContentView(viewModel: viewModel)
            .nieniePalette(palette)
            .nienieLanguage(viewModel.language)
    }
}
