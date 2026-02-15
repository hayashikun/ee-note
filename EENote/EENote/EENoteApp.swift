import SwiftUI

@main
struct EENoteApp: App {
    @State private var viewModel = SessionViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Session") {
                    viewModel.createNewSession()
                }
                .keyboardShortcut("n", modifiers: .command)

                Divider()

                Button("Generate Advice") {
                    Task {
                        await viewModel.generateAdvice()
                    }
                }
                .keyboardShortcut(.return, modifiers: .command)
            }

            CommandGroup(after: .sidebar) {
                Button("Toggle Sidebar") {
                    withAnimation {
                        viewModel.isSidebarVisible.toggle()
                    }
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
            }
        }

        Settings {
            SettingsView()
                .environment(viewModel)
        }
    }
}
