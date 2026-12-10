import Foundation

final class UserHolder {
    // Written by updateUserAttributes() on the app's thread and read on the SDK queue to
    // build requests, so both sides take the lock.
    private let lock = NSLock()
    private var _user: User

    var user: User {
        lock.withLock { _user }
    }

    init(user: User) {
        self._user = user
    }

    var userId: String {
        user.id
    }

    func updateAttributes(updater: (_ previous: [String: String]) -> [String: String]) {
        lock.withLock {
            _user.data = updater(_user.data)
        }
    }
}

extension BKTUser {
    func toUser() -> User {
        return .init(id: self.id, data: self.attr)
    }
}

extension User {
    func toBKTUser() -> BKTUser {
        return .init(id: self.id, attr: self.data)
    }
}
