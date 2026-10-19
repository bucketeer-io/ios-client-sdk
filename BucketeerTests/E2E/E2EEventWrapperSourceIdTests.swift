import Foundation
import XCTest
@testable import Bucketeer

@available(iOS 13, *)
final class E2EEventWrapperSourceIdTests: XCTestCase {

    override func setUp() async throws {
        try await super.setUp()
        UserDefaults.standard.removeObject(forKey: EvaluationUserDefaultsKey.userEvaluationsId.rawValue)

        let config = try BKTConfig.e2e(wrapperSdkSourceId: SourceID.flutter, wrapperSdkVersion: "1.2.10")
        let user = try BKTUser.Builder().with(id: USER_ID).build()
        try await BKTClient.initialize(
            config: config,
            user: user
        )
    }

    override func tearDown() async throws {
        try await super.tearDown()

        try await BKTClient.shared.flush()
        try BKTClient.destroy()
        UserDefaults.standard.removeObject(forKey: EvaluationUserDefaultsKey.userEvaluationsId.rawValue)
        try FileManager.default.removeItem(at: .database)
    }

    func testTrack() async throws {
        do {
            let client = try BKTClient.shared
            client.assert(expectedEventCount: 2)
            client.track(goalId: GOAL_ID, value: GOAL_VALUE)

            guard let component = client.component as? ComponentImpl else {
                XCTFail("could not access client.component")
                return
            }

            try await Task.sleep(nanoseconds: 300_000_000)
            client.assert(expectedEventCount: 3)

            let events = try component.dataModule.eventSQLDao.getEvents()
            XCTAssertTrue(events.contains { event in
                if case .goal = event.type,
                   case .goal(let data) = event.event,
                   case .flutter = data.sourceId,
                   data.sdkVersion == "1.2.10" && data.sdkVersion != Version.current {
                    return true
                }
                return false
            })
            try await client.flush()
            client.assert(expectedEventCount: 0)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }

    // refs: https://github.com/bucketeer-io/javascript-client-sdk/blob/main/e2e/events.spec.ts#L112
    func testEvaluationEvents() async throws {
        do {
            let client = try BKTClient.shared
            XCTAssertEqual(client.stringVariation(featureId: FEATURE_ID_STRING, defaultValue: ""), "value-1")
            XCTAssertEqual(client.intVariation(featureId: FEATURE_ID_INT, defaultValue: 0), 10)
            XCTAssertEqual(client.intVariation(featureId: FEATURE_ID_DOUBLE, defaultValue: 0), 2)
            XCTAssertEqual(client.doubleVariation(featureId: FEATURE_ID_DOUBLE, defaultValue: 0.0), 2.1)
            XCTAssertEqual(client.boolVariation(featureId: FEATURE_ID_BOOLEAN, defaultValue: false), true)

            guard let component = client.component as? ComponentImpl else {
                XCTFail("could not access client.component")
                return
            }

            // getVariationValue() is logging events using another dispatch queue, we need to wait a few secs
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            let events = try component.dataModule.eventSQLDao.getEvents()
            // It includes the Latency and ResponseSize metrics
            XCTAssertTrue(events.count >= 5)
            XCTAssertTrue(events.contains { event in
                if case .evaluation = event.type,
                   case .evaluation(let data) = event.event,
                   case .default = data.reason.type,
                   case .flutter = data.sourceId,
                   data.sdkVersion == "1.2.10" && data.sdkVersion != Version.current {
                    return true
                }
                return false
            })

            try await client.flush()

            XCTAssertEqual(try component.dataModule.eventSQLDao.getEvents().count, 0)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }

    func testDefaultEvaluationEvents() async throws {
        do {
            let client = try BKTClient.shared
            guard let component = client.component as? ComponentImpl else {
                XCTFail("could not access client.component")
                return
            }
            try await withCheckedThrowingContinuation({ continuation in
                client.execute {
                    do {
                        // Reuse the stored evaluatedAt rather than "0": the init fetch has
                        // already stored a server timestamp, and the storage staleness guard
                        // skips a write that is strictly older than what is stored. An equal
                        // value still applies, so this clears the cache as intended.
                        let storage = component.dataModule.evaluationStorage
                        try storage.deleteAllAndInsert(evaluationId: "evaluationId", evaluations: [], evaluatedAt: storage.evaluatedAt)
                        continuation.resume(returning: ())
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            })

            // Wait for the event to be added
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds

            // After clearing evaluations, we expect 2 metrics events (Latency and ResponseSize)
            client.assert(expectedEventCount: 2)

            // Wait for the clear operation to complete
            try await Task.sleep(nanoseconds: 300_000_000) // 300 milliseconds

            // Make variation calls to generate default evaluation events
            XCTAssertEqual(client.stringVariation(featureId: FEATURE_ID_STRING, defaultValue: "value-default"), "value-default")
            XCTAssertEqual(client.intVariation(featureId: FEATURE_ID_INT, defaultValue: 100), 100)
            XCTAssertEqual(client.doubleVariation(featureId: FEATURE_ID_DOUBLE, defaultValue: 3.0), 3.0)
            XCTAssertEqual(client.boolVariation(featureId: FEATURE_ID_BOOLEAN, defaultValue: false), false)

            // Wait for events to be processed
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds

            let events = try component.dataModule.eventSQLDao.getEvents()
            // It includes the Latency and ResponseSize metrics
            XCTAssertTrue(events.count >= 5, "Expected at least 5 events but got \(events.count)")
            XCTAssertTrue(events.contains { event in
                if case .evaluation = event.type,
                   case .evaluation(let data) = event.event,
                   case .errorFlagNotFound = data.reason.type,
                   case .flutter = data.sourceId,
                   data.sdkVersion == "1.2.10" && data.sdkVersion != Version.current {
                    return true
                }
                return false
            })

            try await client.flush()

            XCTAssertEqual(try component.dataModule.eventSQLDao.getEvents().count, 0)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }
}
