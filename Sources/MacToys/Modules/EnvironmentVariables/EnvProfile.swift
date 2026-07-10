import Foundation

struct EnvVariable: Identifiable, Codable, Equatable {
    let id: UUID
    var key: String
    var value: String

    init(id: UUID = UUID(), key: String = "", value: String = "") {
        self.id = id
        self.key = key
        self.value = value
    }
}

struct EnvProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var variables: [EnvVariable]

    init(id: UUID = UUID(), name: String, variables: [EnvVariable] = []) {
        self.id = id
        self.name = name
        self.variables = variables
    }
}
