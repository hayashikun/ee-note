import SwiftUI

struct SidebarView: View {
    @Environment(SessionViewModel.self) var viewModel

    private var sortedSessions: [Session] {
        viewModel.sessions.sorted { $0.updatedAt > $1.updatedAt }
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            List(selection: Binding(
                get: { viewModel.currentSession },
                set: { newValue in
                    if let session = newValue {
                        viewModel.selectSession(session)
                    }
                }
            )) {
                Section {
                    ForEach(sortedSessions) { session in
                        SessionRow(session: session)
                            .tag(session)
                            .contextMenu {
                                Button("Delete", role: .destructive) {
                                    viewModel.deleteSession(session)
                                }
                            }
                    }
                } header: {
                    Text("Session History")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .listStyle(.sidebar)

            Divider()

            HStack {
                Button {
                    viewModel.createNewSession()
                } label: {
                    Label("New Session", systemImage: "plus")
                }
                .buttonStyle(.borderless)
                .padding(8)

                Spacer()
            }
        }
    }
}

private struct SessionRow: View {
    let session: Session

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(session.title)
                .font(.body)
                .lineLimit(1)

            Text(session.updatedAt, style: .date)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
