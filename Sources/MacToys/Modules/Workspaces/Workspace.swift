import CoreGraphics
import Foundation

struct WorkspaceApp: Identifiable, Codable, Equatable {
    let id: UUID
    var bundleIdentifier: String
    var appName: String
    var frame: CGRect

    init(id: UUID = UUID(), bundleIdentifier: String, appName: String, frame: CGRect) {
        self.id = id
        self.bundleIdentifier = bundleIdentifier
        self.appName = appName
        self.frame = frame
    }
}

struct Workspace: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var apps: [WorkspaceApp]

    init(id: UUID = UUID(), name: String, apps: [WorkspaceApp] = []) {
        self.id = id
        self.name = name
        self.apps = apps
    }
}
