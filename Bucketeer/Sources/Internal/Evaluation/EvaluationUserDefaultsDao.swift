import Foundation

protocol EvaluationUserDefaultsDao {
    var currentEvaluationsId: String { get }
    var featureTag: String { get }
    var evaluatedAt: String { get }
    var userAttributesUpdated: Bool { get }

    func setCurrentEvaluationsId(value: String)
    func setFeatureTag(value: String)
    func setEvaluatedAt(value: String)
    func setUserAttributesUpdated(value: Bool)
}

enum EvaluationUserDefaultsKey: String {
    // Renamed from "bucketeer_user_evaluations_id". Older SDK versions did not know
    // the HOLDOUT reason and saved it as ERROR_EXCEPTION without the holdout group ID.
    // While the saved ID stays the same, the server sends nothing new, so that data
    // would never be replaced. The new key starts empty, so the first fetch after the
    // update gets all evaluations again and replaces the old data.
    case userEvaluationsId = "bucketeer_user_evaluations_id_v2"
    case featureTag = "bucketeer_feature_tag"
    case evaluatedAt = "bucketeer_evaluated_at"
    case userAttributesUpdated = "bucketeer_user_attributes_updated"
}
