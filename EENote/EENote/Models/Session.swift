import Foundation

struct Session: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var inputText: String
    var adviceText: String
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), title: String = "New Session", inputText: String = "", adviceText: String = "", createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.inputText = inputText
        self.adviceText = adviceText
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
