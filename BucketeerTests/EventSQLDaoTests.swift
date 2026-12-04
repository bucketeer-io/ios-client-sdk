import XCTest
@testable import Bucketeer

@available(iOS 13, *)
final class EventSQLDaoTests: XCTestCase {
    let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("event_test.db")
    var path: String { url.path }

    override func setUp() async throws {
        try await super.setUp()
        let db = try SQLite(path: path, logger: nil)

        let eventTable = SQLite.Table(entity: EventEntity())
        let eventSql = eventTable.sqlToCreate()
        try db.exec(query: eventSql)
    }

    override func tearDown() async throws {
        try FileManager.default.removeItem(at: url)

        try await super.tearDown()
    }

    func testAddEventGoal() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)

        try dao.add(event: .mockGoal1)

        let sql = "SELECT id, data FROM Events"
        let statement = try db.prepareStatement(sql: sql)
        let decoder = JSONDecoder()

        // Mock1
        XCTAssertTrue(try statement.step())
        XCTAssertEqual(statement.string(at: 0), "goal_event1")
        XCTAssertEqual(try decoder.decode(Event.self, from: statement.data(at: 1)), Event.mockGoal1)

        // End
        XCTAssertFalse(try statement.step())

        try statement.reset()
        try statement.finalize()
    }

    func testAddEventEvaluation() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)

        try dao.add(event: .mockEvaluation1)

        let sql = "SELECT id, data FROM Events"
        let statement = try db.prepareStatement(sql: sql)
        let decoder = JSONDecoder()

        // Mock1
        XCTAssertTrue(try statement.step())
        XCTAssertEqual(statement.string(at: 0), "evaluation_event1")
        XCTAssertEqual(try decoder.decode(Event.self, from: statement.data(at: 1)), Event.mockEvaluation1)

        // End
        XCTAssertFalse(try statement.step())

        try statement.reset()
        try statement.finalize()
    }

    func testAddEventMetrics() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)

        try dao.add(event: .mockMetricsResponseLatency1)

        let sql = "SELECT id, data FROM Events"
        let statement = try db.prepareStatement(sql: sql)
        let decoder = JSONDecoder()

        // Mock1
        XCTAssertTrue(try statement.step())
        XCTAssertEqual(statement.string(at: 0), "metrics_event1")
        XCTAssertEqual(try decoder.decode(Event.self, from: statement.data(at: 1)), Event.mockMetricsResponseLatency1)

        // End
        XCTAssertFalse(try statement.step())

        try statement.reset()
        try statement.finalize()
    }

    func testAddEvents() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)

        try dao.add(events: [.mockGoal1, .mockEvaluation1, .mockMetricsResponseLatency1, .mockEvaluation2])

        let events = try dao.getEvents()
        XCTAssertEqual(events.count, 4)
        XCTAssertEqual(events[0], Event.mockGoal1)
        XCTAssertEqual(events[1], Event.mockEvaluation1)
        XCTAssertEqual(events[2], Event.mockMetricsResponseLatency1)
        XCTAssertEqual(events[3], Event.mockEvaluation2)
    }

    func testDeleteAll() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)
        let target: [Event] = [.mockGoal1, .mockEvaluation1, .mockMetricsResponseLatency1, .mockEvaluation2]
        try dao.add(events: target)

        let ids = target.map(\.id)
        try dao.delete(ids: ids)

        let events = try dao.getEvents()
        XCTAssertEqual(events.count, 0)
    }

    func testDeleteSomeItems() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)
        let target: [Event] = [.mockGoal1, .mockEvaluation1, .mockMetricsResponseLatency1, .mockEvaluation2]
        try dao.add(events: target)

        let ids = [Event.mockEvaluation1.id, Event.mockMetricsResponseLatency1.id]
        try dao.delete(ids: ids)

        let events = try dao.getEvents()
        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[0], Event.mockGoal1)
        XCTAssertEqual(events[1], Event.mockEvaluation2)
    }

    func testGetEventSavedByOldVersion() throws {
        let db = try SQLite(path: path, logger: nil)
        let dao = EventSQLDaoImpl(db: db)

        // The JSON saved by SDK versions before `holdoutGroupId` was added to the reason
        let json = """
{
    "id": "evaluation_event1",
    "event": {
        "timestamp": 1,
        "featureId": "feature1",
        "featureVersion": 1,
        "userId": "user1",
        "variationId": "variation1",
        "user": {
            "id": "user1",
            "data": {
                "age": "28"
            }
        },
        "reason": {
            "type": "RULE",
            "ruleId": "rule1"
        },
        "tag": "tag1",
        "sourceId": 2,
        "sdkVersion": "0.0.1",
        "metadata": {
            "app_version": "1.2.3",
            "os_version": "16.0",
            "device_model": "iPhone14,7",
            "device_type": "mobile"
        },
        "protobufType": "type.googleapis.com/bucketeer.event.client.EvaluationEvent"
    },
    "type": 3
}
"""
        var entity = try EventEntity(model: .mockEvaluation1)
        entity.data.value = Data(json.utf8)
        try db.insert([entity])

        let events = try dao.getEvents()
        XCTAssertEqual(events, [Event.mockEvaluation1])
    }
}
