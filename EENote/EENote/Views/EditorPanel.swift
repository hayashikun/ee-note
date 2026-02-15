import SwiftUI

struct EditorPanel: View {
    @Environment(SessionViewModel.self) var viewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Your input")
                    .font(.headline)

                Spacer()

                Button {
                    viewModel.createNewSession()
                } label: {
                    Text("New session (⌘N)")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            ZStack(alignment: .topLeading) {
                TextEditor(text: Binding(
                    get: { viewModel.currentSession?.inputText ?? "" },
                    set: { newValue in
                        viewModel.updateCurrentSessionInput(newValue)
                    }
                ))
                .font(.body)
                .scrollContentBackground(.hidden)
                .contentMargins(8)

                if viewModel.currentSession?.inputText.isEmpty ?? true {
                    Text("Enter your English text here...")
                        .foregroundStyle(.tertiary)
                        .font(.body)
                        .padding(8)
                        .allowsHitTesting(false)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
            )
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .frame(minWidth: 200)
    }
}
