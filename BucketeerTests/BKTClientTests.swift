import XCTest
@testable import Bucketeer

// swiftlint:disable type_body_length file_length
final class BKTClientTests: XCTestCase {

    func testMainThreadNotRequired() throws {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4

        let config = BKTConfig.mock1
        let user = try BKTUser.Builder().with(id: USER_ID).build()
        let threadQueue = DispatchQueue(label: "threads")

        threadQueue.async {
            do {
                try BKTClient.initialize(
                    config: config,
                    user: user, completion: { _ in
                        // should call back in a main thread
                        XCTAssertTrue(Thread.isMainThread)
                    }
                )
                expectation.fulfill()
            } catch {
                XCTFail()
            }

            DispatchQueue.main.sync {
                do {
                    try BKTClient.initialize(
                        config: config,
                        user: user, completion: { _ in
                        }
                    )
                    // Should success and fullfill
                    expectation.fulfill()
                } catch {
                    XCTFail()
                }
            }

            do {
                try BKTClient.destroy()
                expectation.fulfill()
            } catch {
                XCTFail()
            }

            DispatchQueue.main.sync {
                do {
                    try BKTClient.destroy()
                    // Should success and fullfill
                    expectation.fulfill()
                } catch {
                    XCTFail()
                }
            }
        }

        wait(for: [expectation], timeout: 1)
    }

    func testCurrentUser() {
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        XCTAssertEqual(client.currentUser()?.id, User.mock1.toBKTUser().id)
        XCTAssertEqual(client.currentUser()?.attr, User.mock1.toBKTUser().attr)
    }

    func testUpdateUserAttributes() {
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        let attributes: [String: String] = ["key": "updated"]
        client.updateUserAttributes(attributes: attributes)
        XCTAssertEqual(client.currentUser()?.attr, attributes)
    }

    func testUpdateUserAttributesShouldNotResetEvaluationId() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 2
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (_, _, _, _, handler) in
                handler?(.success(.init(
                    evaluations: .mock1,
                    userEvaluationsId: "id",
                    seconds: 2,
                    sizeByte: 3,
                    featureTag: "feature"
                )))
                expectation.fulfill()
            })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { error in
            XCTAssertEqual(error, nil)
            XCTAssertEqual(dataModule.evaluationStorage.currentEvaluationsId, "id")
            let attributes: [String: String] = ["key": "updated"]
            // `UpdateUserAttributesWillResetEvaluationId` ~ It was old requirement, but now it should be
            // updateUserAttributes will not clear `userEvaluationsID`
            // `userEvaluationsID` only clear if the featureTag changes
            client.updateUserAttributes(attributes: attributes)
            XCTAssertEqual(dataModule.evaluationStorage.currentEvaluationsId, "id")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 0.1)
    }

    // https://github.com/bucketeer-io/android-client-sdk/issues/69
    // userAttributesUpdated: when the user attributes change via the customAttributes interface,
    // the userAttributesUpdated field must be set to true in the next request.
    func testUpdateUserAttributesWillSetUserAttributesUpdatedTrue() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 5
        expectation.assertForOverFulfill = true
        var requestCount = 1
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (_, _, _, condition, handler) in
                if requestCount == 2 {
                    // the userAttributesUpdated field must be set to true in the 2nd request.
                    XCTAssertEqual(condition.userAttributesUpdated, true, "the userAttributesUpdated field must be set to true in the 2nd request.")
                    expectation.fulfill()
                }
                handler?(.success(.init(
                    evaluations: .mock1,
                    userEvaluationsId: "id",
                    seconds: 2,
                    sizeByte: 3,
                    featureTag: "feature"
                )))
                expectation.fulfill()
            })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { error in
            XCTAssertEqual(error, nil)
            XCTAssertEqual(dataModule.evaluationStorage.currentEvaluationsId, "id")
            let attributes: [String: String] = ["key": "updated"]
            client.updateUserAttributes(attributes: attributes)
            // mark the next request ready
            requestCount = 2
            XCTAssertEqual(
                dataModule.evaluationStorage.userAttributesState.isUpdated,
                true, "userAttributesUpdated should be true")
            client.fetchEvaluations(timeoutMillis: nil) { error in
                XCTAssertEqual(error, nil)
                expectation.fulfill()
            }
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 0.1)
    }

    func testFetchEvaluationsSuccess() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 3
        var count = 0
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, userEvaluationsId, timeoutMillis, _, handler) in
                XCTAssertEqual(user, .mock1)
                XCTAssertEqual(userEvaluationsId, "")
                XCTAssertEqual(timeoutMillis, nil)
                handler?(.success(.init(
                    evaluations: .mock1,
                    userEvaluationsId: "id",
                    seconds: 2,
                    sizeByte: 3,
                    featureTag: "feature"
                )))
                expectation.fulfill()
            }),
            eventSQLDao: MockEventSQLDao(addEventsHandler: { events in
                XCTAssertEqual(events, [
                    Event(
                        id: "mock1",
                        event: .metrics(.init(
                            timestamp: 1,
                            event: .responseLatency(.init(
                                apiId: .getEvaluations,
                                labels: ["tag": "feature"],
                                latencySecond: .init(2)
                            )),
                            type: .responseLatency,
                            sourceId: .ios,
                            sdk_version: "0.0.2",
                            metadata: [
                                "app_version": "1.2.3",
                                "os_version": "16.0",
                                "device_model": "iPhone14,7",
                                "device_type": "mobile"
                            ]
                        )),
                        type: .metrics
                    ),
                    Event(
                        id: "mock2",
                        event: .metrics(.init(
                            timestamp: 1,
                            event: .responseSize(.init(
                                apiId: .getEvaluations,
                                labels: ["tag": "feature"],
                                sizeByte: 3
                            )),
                            type: .responseSize,
                            sourceId: .ios,
                            sdk_version: "0.0.2",
                            metadata: [
                                "app_version": "1.2.3",
                                "os_version": "16.0",
                                "device_model": "iPhone14,7",
                                "device_type": "mobile"
                            ]
                        )),
                        type: .metrics
                    )
                ])
                expectation.fulfill()
            }),
            idGenerator: MockIdGenerator(identifier: {
                count += 1
                return "mock\(count)"
            }),
            clock: MockClock(timestamp: 1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { error in
            // should call back in a main thread
            XCTAssertTrue(Thread.isMainThread)

            XCTAssertEqual(error, nil)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testFetchEvaluationsFailure() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 3
        var count = 0
        let expectedTimeoutMillis: Int64 = 3500
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, userEvaluationsId, timeoutMillis, _, handler) in
                XCTAssertEqual(user, .mock1)
                XCTAssertEqual(userEvaluationsId, "")
                XCTAssertEqual(timeoutMillis, expectedTimeoutMillis)
                handler?(
                    .failure(
                        error: .timeout(
                            message: "timeout",
                            error: NSError(domain: "test", code: -1, userInfo: nil),
                            timeoutMillis: timeoutMillis ?? 0),
                        featureTag: "feature"
                    )
                )
                expectation.fulfill()
            }),
            eventSQLDao: MockEventSQLDao(addEventsHandler: { events in
                XCTAssertEqual(events.count, 1)
                let expected = Event(
                    id: "mock1",
                    event: .metrics(.init(
                        timestamp: 1,
                        event: .timeoutError(
                            .init(
                                apiId: .getEvaluations,
                                labels: [
                                    "tag": "feature",
                                    "timeout":"\(3.5)"
                                ]
                            )
                        ),
                        type: .timeoutError,
                        sourceId: .ios,
                        sdk_version: "0.0.2",
                        metadata: [
                            "app_version": "1.2.3",
                            "os_version": "16.0",
                            "device_model": "iPhone14,7",
                            "device_type": "mobile"
                        ]
                    )),
                    type: .metrics
                )
                XCTAssertEqual(expected, events.first)
                expectation.fulfill()
            }),
            idGenerator: MockIdGenerator(identifier: {
                count += 1
                return "mock\(count)"
            }),
            clock: MockClock(timestamp: 1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: expectedTimeoutMillis) { error in
            XCTAssertEqual(
                error,
                .timeout(
                    message: "timeout",
                    error: NSError(domain: "test", code: -1, userInfo: nil),
                    timeoutMillis: expectedTimeoutMillis
                )
            )
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testFlushSuccess() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 3
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(registerEventsHandler: { events, handler in
                XCTAssertEqual(events, [.mockGoal1, .mockEvaluation1])
                handler?(.success(.init(errors: [:])))
                expectation.fulfill()
            }),
            eventSQLDao: MockEventSQLDao(getEventsHandler: {
                defer {
                    // It will call 2 times.
                    // 1- for prepare for flushing
                    // 3- for prepare send update to the listener
                    expectation.fulfill()
                }
                return [.mockGoal1, .mockEvaluation1]
            })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.flush { error in
            // should call back in a main thread
            XCTAssertTrue(Thread.isMainThread)

            XCTAssertEqual(error, nil)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testFlushFailure() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(registerEventsHandler: { events, handler in
                XCTAssertEqual(events, [.mockGoal1, .mockEvaluation1])
                handler?(.failure(.apiServer(message: "unknown")))
                expectation.fulfill()
            }),
            eventSQLDao: MockEventSQLDao(getEventsHandler: {
                defer {
                    // It will call 3 times.
                    // 1- for prepare for flushing
                    // 2- for checking duplicate
                    // 3- for prepare send update to the listener
                    expectation.fulfill()
                }
                return [.mockGoal1, .mockEvaluation1]
            })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.flush { error in
            XCTAssertEqual(error, .apiServer(message: "unknown"))
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testEvaluationDetailsEmpty() {
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        let evaluation = client.evaluationDetails(featureId: "feature")
        XCTAssertEqual(evaluation, nil)
    }

    func testEvaluationDetails() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 6
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                expectation.fulfill()
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock1, userEvaluationsId: "new")))
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("should not reach here")
                    return []
                },
                updateHandler: { evaluations, archivedFeautureIds, evaluatedAt in
                    XCTAssertEqual(archivedFeautureIds, [])
                    XCTAssertEqual(evaluations, [.mock1, .mock2])
                    XCTAssertEqual(evaluatedAt, UserEvaluations.mock1.createdAt)
                    expectation.fulfill()
                    return true
                }, getByFeatureIdHandler: { featureId in
                    if (featureId == "feature1") {
                        expectation.fulfill()
                        return .mock1
                    }
                    return nil
                })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let evaluation = client.evaluationDetails(featureId: "feature1")
            let expected = BKTEvaluation(
                id: "feature1:1:user1",
                featureId: "feature1",
                featureVersion: 1,
                userId: User.mock1.id,
                variationId: "variation1",
                variationName: "variation name1",
                variationValue: "variation_value1",
                reason: .rule
            )

            XCTAssertEqual(evaluation, expected)

            XCTAssertEqual(
                client.stringVariationDetails(featureId: "feature1", defaultValue: "")
                , .init(
                    featureId: "feature1",
                    featureVersion: 1,
                    userId: User.mock1.id,
                    variationId: "variation1",
                    variationName: "variation name1",
                    variationValue: "variation_value1",
                    reason: .rule
                )
            )

            XCTAssertEqual(
                client.objectVariationDetails(featureId: "feature1", defaultValue: .boolean(false))
                , .init(
                    featureId: "feature1",
                    featureVersion: 1,
                    userId: User.mock1.id,
                    variationId: "variation1",
                    variationName: "variation name1",
                    variationValue: .string("variation_value1"),
                    reason: .rule
                )
            )

            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 100)
    }

    func testTrackGoal() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 1
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            eventSQLDao: MockEventSQLDao(addEventsHandler: { events in
                XCTAssertEqual(events.count, 1)
                XCTAssertEqual(events.first, Event(
                    id: "id",
                    event: .goal(.init(
                        timestamp: 1,
                        goalId: "goalId",
                        userId: User.mock1.id,
                        value: 20,
                        user: .mock1,
                        tag: "featureTag1",
                        sourceId: .ios,
                        sdkVersion: "0.0.2",
                        metadata: [
                            "app_version": "1.2.3",
                            "os_version": "16.0",
                            "device_model": "iPhone14,7",
                            "device_type": "mobile"
                        ]
                    )),
                    type: .goal
                ))
                expectation.fulfill()
            }),
            idGenerator: MockIdGenerator(identifier: "id"),
            clock: MockClock(timestamp: 1)
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.track(goalId: "goalId", value: 20)
        wait(for: [expectation], timeout: 0.1)
    }

    func testStringVariationAsDefault() {
        let dataModule = MockDataModule()
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        let string = client.stringVariation(featureId: "feature1", defaultValue: "")
        XCTAssertEqual(string, "")
    }

    func testStringVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock1, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock1.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock1.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock1.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature1")
                    return .mock1
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let string = client.stringVariation(featureId: "feature1", defaultValue: "")
            XCTAssertEqual(string, "variation_value1")
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testIntVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock1, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock1.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock1.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock1.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature2")
                    return .mock2
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let value = client.intVariation(featureId: "feature2", defaultValue: 0)
            XCTAssertEqual(value, 2)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testDoubleVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 5
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock2, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock2.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock2.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock2.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature3")
                    return .mock3
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let doubleValue = client.doubleVariation(featureId: "feature3", defaultValue: 0.0)
            XCTAssertEqual(doubleValue, 3.1)
            let intValue = client.intVariation(featureId: "feature3", defaultValue: 0)
            XCTAssertEqual(intValue, 3)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testBoolVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock2, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock2.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock2.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock2.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature4")
                    return .mock4
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let value = client.boolVariation(featureId: "feature4", defaultValue: false)
            XCTAssertEqual(value, true)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testJSONVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock2, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock2.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock2.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock2.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature5")
                    return .mock5
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let value = client.jsonVariation(featureId: "feature5", defaultValue: [:])
            XCTAssertEqual(value, ["key": "value"])
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testObjectVariation() {
        let expectation = self.expectation(description: "")
        expectation.expectedFulfillmentCount = 4
        expectation.assertForOverFulfill = true
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            apiClient: MockApiClient(getEvaluationsHandler: { (user, _, _, _, handler) in
                XCTAssertEqual(user, .mock1)
                handler?(.success(.init(evaluations: .mock2, userEvaluationsId: "new")))
                expectation.fulfill()
            }),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getHandler: {
                    XCTFail("Should not call")
                    return []
                }, updateHandler: { evalutions, archivedFeatureIds, evaluedAt in
                    expectation.fulfill()
                    XCTAssertEqual(evalutions, UserEvaluations.mock2.evaluations)
                    XCTAssertEqual(archivedFeatureIds, UserEvaluations.mock2.archivedFeatureIds)
                    XCTAssertEqual(evaluedAt, UserEvaluations.mock2.createdAt)
                    return true
                }, getByFeatureIdHandler: { featureId in
                    expectation.fulfill()
                    XCTAssertEqual(featureId, "feature5")
                    return .mock5
                }
            )
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        client.fetchEvaluations(timeoutMillis: nil) { _ in
            let value = client.objectVariation(featureId: "feature5", defaultValue: .dictionary([:]))
            XCTAssertEqual(value, .dictionary(["key": .string("value")]))
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 0.1)
    }

    func testEvaluationDetailsHoldout() {
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getByFeatureIdHandler: { featureId in
                    if (featureId == "holdoutEvaluation") {
                        return .holdoutEvaluation
                    }
                    return nil
                })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        let evaluation = client.evaluationDetails(featureId: "holdoutEvaluation")
        let expected = BKTEvaluation(
            id: "holdoutEvaluation:1:user1",
            featureId: "holdoutEvaluation",
            featureVersion: 1,
            userId: User.mock1.id,
            variationId: "variation holdout",
            variationName: "variation name holdout",
            variationValue: "holdout variation value",
            reason: .holdout
        )
        XCTAssertEqual(evaluation, expected)
    }

    func testEvaluationDetailsUnknownReason() {
        // A reason this version does not know is read as `errorException`,
        // which the deprecated `BKTEvaluation.Reason` does not have
        let unknownReasonEvaluation = Evaluation(
            id: "unknownReasonEvaluation:1:user1",
            featureId: "unknownReasonEvaluation",
            featureVersion: 1,
            userId: User.mock1.id,
            variationId: "variation unknown reason",
            variationName: "variation name unknown reason",
            variationValue: "unknown reason variation value",
            reason: .init(type: .errorException, ruleId: "")
        )
        let dataModule = MockDataModule(
            userHolder: .init(user: .mock1),
            evaluationStorage: MockEvaluationStorage(
                userId: User.mock1.id,
                getByFeatureIdHandler: { featureId in
                    if (featureId == "unknownReasonEvaluation") {
                        return unknownReasonEvaluation
                    }
                    return nil
                })
        )
        let client = BKTClient(dataModule: dataModule, dispatchQueue: .global())
        let evaluation = client.evaluationDetails(featureId: "unknownReasonEvaluation")
        let expected = BKTEvaluation(
            id: "unknownReasonEvaluation:1:user1",
            featureId: "unknownReasonEvaluation",
            featureVersion: 1,
            userId: User.mock1.id,
            variationId: "variation unknown reason",
            variationName: "variation name unknown reason",
            variationValue: "unknown reason variation value",
            reason: .default
        )
        XCTAssertEqual(evaluation, expected)
    }
}
// swiftlint:enable type_body_length file_length
