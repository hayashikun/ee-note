import SwiftUI

struct ContentView: View {
    @Environment(SessionViewModel.self) var viewModel

    var body: some View {
        NavigationSplitView(columnVisibility: Binding(
            get: { viewModel.isSidebarVisible ? .all : .detailOnly },
            set: { newValue in
                viewModel.isSidebarVisible = (newValue != .detailOnly)
            }
        )) {
            SidebarView()
        } detail: {
            HSplitView {
                EditorPanel()
                AdvicePanel()
            }
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}
