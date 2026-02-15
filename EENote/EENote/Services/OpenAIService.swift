import Foundation

struct OpenAIService {

    // MARK: - API Models

    private struct ChatRequest: Encodable {
        let model: String
        let messages: [Message]
        let temperature: Double
    }

    private struct Message: Encodable {
        let role: String
        let content: String
    }

    private struct ChatResponse: Decodable {
        let choices: [Choice]
    }

    private struct Choice: Decodable {
        let message: ResponseMessage
    }

    private struct ResponseMessage: Decodable {
        let content: String
    }

    private struct APIError: Decodable {
        let error: APIErrorDetail
    }

    private struct APIErrorDetail: Decodable {
        let message: String
    }

    // MARK: - Errors

    enum ServiceError: LocalizedError {
        case emptyAPIKey
        case emptyInput
        case invalidResponse
        case apiError(String)
        case networkError(String)

        var errorDescription: String? {
            switch self {
            case .emptyAPIKey:
                return "API key is not set. Please enter your OpenAI API key in settings."
            case .emptyInput:
                return "Please enter some text to analyze."
            case .invalidResponse:
                return "Received an invalid response from the API."
            case .apiError(let message):
                return "API error: \(message)"
            case .networkError(let message):
                return "Network error: \(message)"
            }
        }
    }

    // MARK: - System Prompt

    private static let systemPrompt = """
    You are an expert English language editor and teacher. Analyze the user's English text and provide detailed correction advice.

    Format your response EXACTLY as follows:

    **Original sentence:**
    (paste the user's original text here)

    ---

    **❌ Incorrect expression**
    - Point out each error or awkward expression as a bullet point
    - Explain what is wrong with each one

    ---

    **✅ Correct sentence**
    (Provide the fully corrected version of the text)

    ---

    **🔑 Explanation**
    Provide a detailed explanation of the grammar rules, usage patterns, or stylistic improvements that apply. Be educational and helpful.

    If the text has no errors, respond positively by complimenting the writing and noting any particularly good usage, while still following the format above (replacing the "Incorrect expression" section with a note that no errors were found).
    """

    // MARK: - Public API

    func generateAdvice(for text: String, apiKey: String) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ServiceError.emptyAPIKey
        }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ServiceError.emptyInput
        }

        let url = URL(string: "https://api.openai.com/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let chatRequest = ChatRequest(
            model: "gpt-4o",
            messages: [
                Message(role: "system", content: Self.systemPrompt),
                Message(role: "user", content: text)
            ],
            temperature: 0.3
        )

        request.httpBody = try JSONEncoder().encode(chatRequest)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw ServiceError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ServiceError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            if let apiError = try? JSONDecoder().decode(APIError.self, from: data) {
                throw ServiceError.apiError(apiError.error.message)
            }
            throw ServiceError.apiError("HTTP \(httpResponse.statusCode)")
        }

        let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

        guard let content = chatResponse.choices.first?.message.content else {
            throw ServiceError.invalidResponse
        }

        return content
    }
}
