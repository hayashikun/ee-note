import SwiftUI

struct SettingsView: View {
    @Environment(SessionViewModel.self) var viewModel
    @State private var apiKeyInput: String = ""

    var body: some View {
        TabView {
            Form {
                Section("OpenAI API Key") {
                    SecureField("Enter your API key", text: $apiKeyInput)
                        .textFieldStyle(.roundedBorder)

                    HStack {
                        Button("Save") {
                            viewModel.apiKey = apiKeyInput
                        }

                        if !viewModel.apiKey.isEmpty {
                            Text("Key is saved.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text("Get your API key from [platform.openai.com](https://platform.openai.com/api-keys)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .tabItem {
                Label("General", systemImage: "gear")
            }
        }
        .frame(width: 450, height: 200)
        .onAppear {
            apiKeyInput = viewModel.apiKey
        }
    }
}
