import Foundation

struct PickedColor: Identifiable {
    let id = UUID()
    let hex: String
    let red: Int
    let green: Int
    let blue: Int
}
