import XCTest
@testable import Bucketeer

// updateUserAttributes() writes the user on the app's thread while the SDK queue reads it to
// build requests. These tests run both sides on two real threads. Run them with Thread Sanitizer
// on to see a data race report if the two sides stop taking turns.
final class UserHolderConcurrencyTests: XCTestCase {

    func testUpdateAttributesWhileReadingTheUserOnAnotherThread() {
        let holder = UserHolder(user: User.mock1)
        let iterations = 10_000
        let done = expectation(description: "both threads finished")
        done.expectedFulfillmentCount = 2
        // Both loops wait for this signal, so they start together.
        let start = DispatchSemaphore(value: 0)

        // Plays the app's thread calling updateUserAttributes().
        DispatchQueue(label: "test.app.thread").async {
            start.wait()
            for i in 0..<iterations {
                holder.updateAttributes { _ in ["round": "\(i)"] }
            }
            done.fulfill()
        }

        // Plays the SDK queue building a request from the user.
        DispatchQueue(label: "test.sdk.queue").async {
            start.wait()
            for _ in 0..<iterations {
                let user = holder.user
                XCTAssertEqual(user.id, User.mock1.id)
                XCTAssertEqual(holder.userId, User.mock1.id)
                // The whole dictionary is replaced at once: a read sees the original
                // attributes or one complete update, never a mix.
                XCTAssertTrue(user.data == User.mock1.data || user.data.keys.sorted() == ["round"])
            }
            done.fulfill()
        }
        start.signal()
        start.signal()

        wait(for: [done], timeout: 30)
    }

    // The initial fetch (SDK queue) and the app's first call after initialize() can be the
    // first two reads of userHolder, at the same moment. Both must get the same holder, or an
    // attribute update made through one of them is lost.
    func testFirstReadsOfUserHolderOnTwoThreadsGetTheSameInstance() throws {
        let rounds = 200
        for round in 0..<rounds {
            let dataModule = try DataModuleImpl(
                user: User.mock1,
                config: BKTConfig.mock1,
                dispatchQueue: DispatchQueue(label: "test.sdk.queue")
            )
            let start = DispatchSemaphore(value: 0)
            let lock = NSLock()
            var holders: [UserHolder] = []
            let group = DispatchGroup()

            for label in ["test.app.thread", "test.sdk.queue"] {
                group.enter()
                DispatchQueue(label: label).async {
                    // Both threads wait here, so the two first reads start together.
                    start.wait()
                    let holder = dataModule.userHolder
                    lock.withLock { holders.append(holder) }
                    group.leave()
                }
            }
            start.signal()
            start.signal()

            // On a timeout a worker may still be appending, so stop before reading holders.
            guard group.wait(timeout: .now() + 5) == .success else {
                XCTFail("timed out waiting for both reads in round \(round)")
                return
            }
            XCTAssertTrue(holders[0] === holders[1], "two UserHolder instances in round \(round)")
        }
    }
}
