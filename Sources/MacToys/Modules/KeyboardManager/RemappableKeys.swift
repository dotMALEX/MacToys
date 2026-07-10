import CoreGraphics

struct RemappableKey: Identifiable, Hashable {
    let id: CGKeyCode
    let name: String
}

enum RemappableKeys {
    static let all: [RemappableKey] = [
        RemappableKey(id: 57, name: "Caps Lock"),
        RemappableKey(id: 53, name: "Escape"),
        RemappableKey(id: 48, name: "Tab"),
        RemappableKey(id: 51, name: "Delete"),
        RemappableKey(id: 36, name: "Return"),
        RemappableKey(id: 49, name: "Space"),
        RemappableKey(id: 123, name: "Left Arrow"),
        RemappableKey(id: 124, name: "Right Arrow"),
        RemappableKey(id: 125, name: "Down Arrow"),
        RemappableKey(id: 126, name: "Up Arrow"),
        RemappableKey(id: 0, name: "A"), RemappableKey(id: 11, name: "B"), RemappableKey(id: 8, name: "C"),
        RemappableKey(id: 2, name: "D"), RemappableKey(id: 14, name: "E"), RemappableKey(id: 3, name: "F"),
        RemappableKey(id: 5, name: "G"), RemappableKey(id: 4, name: "H"), RemappableKey(id: 34, name: "I"),
        RemappableKey(id: 38, name: "J"), RemappableKey(id: 40, name: "K"), RemappableKey(id: 37, name: "L"),
        RemappableKey(id: 46, name: "M"), RemappableKey(id: 45, name: "N"), RemappableKey(id: 31, name: "O"),
        RemappableKey(id: 35, name: "P"), RemappableKey(id: 12, name: "Q"), RemappableKey(id: 15, name: "R"),
        RemappableKey(id: 1, name: "S"), RemappableKey(id: 17, name: "T"), RemappableKey(id: 32, name: "U"),
        RemappableKey(id: 9, name: "V"), RemappableKey(id: 13, name: "W"), RemappableKey(id: 7, name: "X"),
        RemappableKey(id: 16, name: "Y"), RemappableKey(id: 6, name: "Z"),
    ]

    static func name(for keyCode: CGKeyCode) -> String {
        all.first { $0.id == keyCode }?.name ?? "Key \(keyCode)"
    }
}
