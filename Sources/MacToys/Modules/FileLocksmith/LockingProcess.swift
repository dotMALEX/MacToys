import Foundation

struct LockingProcess: Identifiable {
    var id: Int32 { pid }
    let pid: Int32
    let name: String
}
