import Foundation
import XCTest
@testable import Bucketeer

@available(iOS 13, *)
final class E2EHoldoutTests: XCTestCase {

    override func setUp() async throws {
        try await super.setUp()
        UserDefaults.removeAllEvaluationData()

        let config = try BKTConfig.e2e()
        let user = try BKTUser.Builder().with(id: HOLDOUT_USER_ID).build()
        try await BKTClient.initialize(
            config: config,
            user: user
        )
    }

    override func tearDown() async throws {
        try await super.tearDown()

        try await BKTClient.shared.flush()
        try BKTClient.destroy()
        UserDefaults.removeAllEvaluationData()
        try FileManager.default.removeItem(at: .database)
    }

    // refs: https://github.com/bucketeer-io/javascript-client-sdk/blob/main/e2e/holdout.spec.ts
    func testHeldOutUserGetsHoldoutReasonAndEventKeepsGroupId() async throws {
        do {
            let client = try BKTClient.shared
            let details = client.stringVariationDetails(featureId: FEATURE_ID_HOLDOUT, defaultValue: "default")
            // Temporary: shows the real values on the first run. Replace "TO_FILL" below, then remove these two lines.
            XCTAssertEqual(details.variationName, "TO_FILL")
            XCTAssertEqual(details.variationValue, "TO_FILL")
            assertEvaluationDetails(
                actual: details,
                expected: .init(
                    featureId: FEATURE_ID_HOLDOUT,
                    featureVersion: 0,
                    userId: HOLDOUT_USER_ID,
                    variationId: "ecb67ac0-f868-4f9a-bd76-358ddca513b4",
                    variationName: "TO_FILL",
                    variationValue: "TO_FILL",
                    reason: .holdout
                ))

            guard let component = client.component as? ComponentImpl else {
                XCTFail("could not access client.component")
                return
            }

            // getVariationValue() is logging events using another dispatch queue, we need to wait a few secs
            try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
            let evaluationEvents = try component.dataModule.eventSQLDao.getEvents()
                .compactMap { event -> EventData.Evaluation? in
                    if case .evaluation(let data) = event.event {
                        return data
                    }
                    return nil
                }
            XCTAssertEqual(evaluationEvents.count, 1)
            XCTAssertEqual(
                evaluationEvents.first?.reason,
                Reason(type: .holdout, ruleId: "", holdoutGroupId: HOLDOUT_GROUP_ID)
            )

            try await client.flush()

            XCTAssertEqual(try component.dataModule.eventSQLDao.getEvents().count, 0)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }
}
