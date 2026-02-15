import SwiftUI

struct AdvicePanel: View {
    @Environment(SessionViewModel.self) var viewModel

    private var hasInput: Bool {
        guard let text = viewModel.currentSession?.inputText else { return false }
        return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("AI advice")
                    .font(.headline)

                Spacer()

                if viewModel.isGenerating {
                    ProgressView()
                        .controlSize(.small)
                        .padding(.trailing, 4)
                }

                Button {
                    Task {
                        await viewModel.generateAdvice()
                    }
                } label: {
                    Text("Generate (⌘Enter)")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
                .disabled(viewModel.isGenerating || !hasInput)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            ScrollView {
                if let adviceText = viewModel.currentSession?.adviceText,
                   !adviceText.isEmpty {
                    Text(LocalizedStringKey(adviceText))
                        .font(.body)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                } else {
                    Text("Advice will appear here after you click \"Generate\" or press ⌘+Enter.")
                        .foregroundStyle(.tertiary)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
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
