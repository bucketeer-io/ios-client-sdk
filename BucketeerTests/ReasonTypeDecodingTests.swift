import XCTest
@testable import Bucketeer

class ReasonTypeDecodingTests: XCTestCase {
    func testDecodeValidAndInvalidReasonType() throws {
        let json = """
        [
            "CLIENT",
            "DEFAULT",
            "TARGET",
            "RULE",
            "OFF_VARIATION",
            "PREREQUISITE",
            "ERROR_NO_EVALUATIONS",
            "ERROR_FLAG_NOT_FOUND",
            "ERROR_WRONG_TYPE",
            "ERROR_USER_ID_NOT_SPECIFIED",
            "ERROR_FEATURE_FLAG_ID_NOT_SPECIFIED",
            "ERROR_EXCEPTION",
            "ERROR_CACHE_NOT_FOUND",
            "HOLDOUT",
            "INVALID_VALUE"
        ]
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        let decoded = try decoder.decode([ReasonType].self, from: json)

        XCTAssertEqual(decoded, [
            .client,
            .default,
            .target,
            .rule,
            .offVariation,
            .prerequisite,
            .errorNoEvaluations,
            .errorFlagNotFound,
            .errorWrongType,
            .errorUserIdNotSpecified,
            .errorFeatureFlagIdNotSpecified,
            .errorException,
            .errorCacheNotFound,
            .holdout,
            // "INVALID_VALUE" should default to .errorException
            .errorException
        ])
    }

    func testDecodeReasonWithHoldoutGroupId() throws {
        // The reason as the server sends it for a user held out by a holdout group
        let json = """
        {
            "type": "HOLDOUT",
            "ruleId": "",
            "holdoutGroupId": "holdout_group_1"
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(Reason.self, from: json)

        XCTAssertEqual(decoded, Reason(type: .holdout, ruleId: "", holdoutGroupId: "holdout_group_1"))
    }

    func testDecodeReasonTypeThatIsNotTextThrows() throws {
        let json = """
        [
            7
        ]
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        XCTAssertThrowsError(try decoder.decode([ReasonType].self, from: json))
    }
}
