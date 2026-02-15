import Foundation
import Observation

@Observable
final class SessionViewModel {

    // MARK: - Properties

    var sessions: [Session] = []
    var currentSession: Session?
    var isSidebarVisible: Bool = true
    var isGenerating: Bool = false
    var apiKey: String = "" {
        didSet { saveAPIKey() }
    }

    private let openAIService = OpenAIService()
    private let sessionsFileURL: URL

    // MARK: - Init

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDirectory = appSupport.appendingPathComponent("EENote", isDirectory: true)

        // Ensure directory exists
        try? FileManager.default.createDirectory(at: appDirectory, withIntermediateDirectories: true)

        self.sessionsFileURL = appDirectory.appendingPathComponent("sessions.json")
        self.apiKey = UserDefaults.standard.string(forKey: "openai_api_key") ?? ""

        loadSessions()

        if sessions.isEmpty {
            createNewSession()
        }
    }

    // MARK: - Session Management

    func createNewSession() {
        let session = Session()
        sessions.insert(session, at: 0)
        currentSession = session
        saveSessions()
    }

    func selectSession(_ session: Session) {
        currentSession = session
    }

    func deleteSession(_ session: Session) {
        sessions.removeAll { $0.id == session.id }
        if currentSession?.id == session.id {
            currentSession = sessions.first
        }
        saveSessions()
    }

    func updateCurrentSessionInput(_ text: String) {
        guard var session = currentSession,
              let index = sessions.firstIndex(where: { $0.id == session.id }) else { return }

        session.inputText = text
        session.updatedAt = Date()

        // Derive title from first line, truncated to 30 characters
        let firstLine = text.components(separatedBy: .newlines).first ?? ""
        let trimmed = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            session.title = "New Session"
        } else if trimmed.count > 30 {
            session.title = String(trimmed.prefix(30)) + "..."
        } else {
            session.title = trimmed
        }

        sessions[index] = session
        currentSession = session
        saveSessions()
    }

    func generateAdvice() async {
        guard var session = currentSession,
              let index = sessions.firstIndex(where: { $0.id == session.id }) else { return }

        isGenerating = true
        defer { isGenerating = false }

        do {
            let advice = try await openAIService.generateAdvice(for: session.inputText, apiKey: apiKey)
            session.adviceText = advice
            session.updatedAt = Date()
            sessions[index] = session
            currentSession = session
            saveSessions()
        } catch {
            session.adviceText = "Error: \(error.localizedDescription)"
            sessions[index] = session
            currentSession = session
        }
    }

    // MARK: - Persistence

    func saveSessions() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(sessions)
            try data.write(to: sessionsFileURL, options: .atomic)
        } catch {
            print("Failed to save sessions: \(error.localizedDescription)")
        }
    }

    func loadSessions() {
        guard FileManager.default.fileExists(atPath: sessionsFileURL.path) else { return }
        do {
            let data = try Data(contentsOf: sessionsFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            sessions = try decoder.decode([Session].self, from: data)
            currentSession = sessions.first
        } catch {
            print("Failed to load sessions: \(error.localizedDescription)")
        }
    }

    func saveAPIKey() {
        UserDefaults.standard.set(apiKey, forKey: "openai_api_key")
    }
}
