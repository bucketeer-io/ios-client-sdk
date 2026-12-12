# Changelog

## [2.4.1](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.4.0...v2.4.1) (2026-12-12)


### Miscellaneous

* remove cocoapods support ([#158](https://github.com/bucketeer-io/ios-client-sdk/issues/158)) ([12427b6](https://github.com/bucketeer-io/ios-client-sdk/commit/12427b6e8ab361c7c871793ee5dd34eae77a2f09))

## [2.4.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.3.2...v2.4.0) (2026-12-11)


### Features

* add the HOLDOUT evaluation reason ([#152](https://github.com/bucketeer-io/ios-client-sdk/issues/152)) ([4d7b0fa](https://github.com/bucketeer-io/ios-client-sdk/commit/4d7b0fa6f3489b1c5743b31b0edadad288136be4))
* **example:** add a streaming switch and real-time update demo ([#142](https://github.com/bucketeer-io/ios-client-sdk/issues/142)) ([4a48e64](https://github.com/bucketeer-io/ios-client-sdk/commit/4a48e641fc7abf65daa1fa9fb5dde8777d6b8831))
* support SSE for update evaluation ([#145](https://github.com/bucketeer-io/ios-client-sdk/issues/145)) ([b52f46c](https://github.com/bucketeer-io/ios-client-sdk/commit/b52f46c187753847287fd0c82ab70514abae4241))


### Bug Fixes

* make the user holder safe to use from two threads ([#157](https://github.com/bucketeer-io/ios-client-sdk/issues/157)) ([e43d0a8](https://github.com/bucketeer-io/ios-client-sdk/commit/e43d0a8a0ac5ef5513e582bfc5f464cdb2d7d131))
* **scheduler:** switch tasks only when the app really leaves or returns ([#141](https://github.com/bucketeer-io/ios-client-sdk/issues/141)) ([2856c5d](https://github.com/bucketeer-io/ios-client-sdk/commit/2856c5d1eceaadaef3036618142e71101bb3eee4))

## [2.3.2](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.3.1...v2.3.2) (2026-06-18)


### Bug Fixes

* build failure when using scipio to build the sdk as an xcframework ([#125](https://github.com/bucketeer-io/ios-client-sdk/issues/125)) ([309d426](https://github.com/bucketeer-io/ios-client-sdk/commit/309d42666a520286df0e64e2bd93a0e9e2d1c4fb))

## [2.3.1](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.3.0...v2.3.1) (2026-05-13)


### Bug Fixes

* latency metrics should reflect only the most recent (final) network request attempt ([#122](https://github.com/bucketeer-io/ios-client-sdk/issues/122)) ([7b5fd12](https://github.com/bucketeer-io/ios-client-sdk/commit/7b5fd123e6599b34fd1e5f7b05ddd54f8431d6a4))

## [2.3.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.2.1...v2.3.0) (2026-04-28)


### Features

* add detailed reason error types ([#100](https://github.com/bucketeer-io/ios-client-sdk/issues/100)) ([43a38fb](https://github.com/bucketeer-io/ios-client-sdk/commit/43a38fb4ccd4399eff073cd406c1e6f004517a79))
* auto retry on deployment-related 499 errors ([#114](https://github.com/bucketeer-io/ios-client-sdk/issues/114)) ([ae98404](https://github.com/bucketeer-io/ios-client-sdk/commit/ae9840467fed9546b5a2c7e554dc279af91b63e6))
* thread-safe user attribute update tracking and safe reading/updating of evaluations ([#116](https://github.com/bucketeer-io/ios-client-sdk/issues/116)) ([b88f0a3](https://github.com/bucketeer-io/ios-client-sdk/commit/b88f0a339c54f6d4854d8cf6406004a0bbbc9288))


### Bug Fixes

* initialization request cancelled by poller on slow network ([#118](https://github.com/bucketeer-io/ios-client-sdk/issues/118)) ([ba775da](https://github.com/bucketeer-io/ios-client-sdk/commit/ba775daa0b9302cdcbbfd063e84ce3406ecce015))


### Miscellaneous

* allow to set wrapper SDK info (sourceId & version) ([#115](https://github.com/bucketeer-io/ios-client-sdk/issues/115)) ([ac73182](https://github.com/bucketeer-io/ios-client-sdk/commit/ac73182eee4409e15a99ffc23925e8301bcd5c52))


### Build System

* update the minimum development target vesion to 12.0 ([#110](https://github.com/bucketeer-io/ios-client-sdk/issues/110)) ([f2ec1c9](https://github.com/bucketeer-io/ios-client-sdk/commit/f2ec1c925713270c91f5c5c49b03c857721c0e44))

## [2.2.1](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.2.0...v2.2.1) (2024-11-01)


### Bug Fixes

* missing error message when reporting client's unknown error ([#94](https://github.com/bucketeer-io/ios-client-sdk/issues/94)) ([a0e47b1](https://github.com/bucketeer-io/ios-client-sdk/commit/a0e47b1bb770ae2bcb490ee72edde0a033db84a4))
* skip generating error events for unauthorized or forbidden errors ([#95](https://github.com/bucketeer-io/ios-client-sdk/issues/95)) ([1826db0](https://github.com/bucketeer-io/ios-client-sdk/commit/1826db0a72f3db0bd6d6789a3b5df36702d8f955))

## [2.2.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.5...v2.2.0) (2024-09-05)


### Features

* comply with new iOS third-party SDK requirements ([#86](https://github.com/bucketeer-io/ios-client-sdk/issues/86)) ([e11bb4b](https://github.com/bucketeer-io/ios-client-sdk/commit/e11bb4b250f81f8799b549733e8cbd08b01c248c))
* get variation details by variation type ([#90](https://github.com/bucketeer-io/ios-client-sdk/issues/90)) ([5a79914](https://github.com/bucketeer-io/ios-client-sdk/commit/5a79914dab736f8e60c977f7cb7c0fb2d636f56b))

## [2.1.5](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.4...v2.1.5) (2024-04-23)


### Miscellaneous

* add the source ID to the register events API request ([#84](https://github.com/bucketeer-io/ios-client-sdk/issues/84)) ([374218a](https://github.com/bucketeer-io/ios-client-sdk/commit/374218ad331bdf18edbf42110a2ecc4ff7742a06))

## [2.1.4](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.3...v2.1.4) (2024-03-22)


### Bug Fixes

* unknown error when handle invalid JSON responses ([#77](https://github.com/bucketeer-io/ios-client-sdk/issues/77)) ([ff7cec6](https://github.com/bucketeer-io/ios-client-sdk/commit/ff7cec6be5069aeaf4b1a88cab332f17fe8939ad))

## [2.1.3](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.2...v2.1.3) (2024-03-11)


### Miscellaneous

* unify public method completion to call on the main thread ([#71](https://github.com/bucketeer-io/ios-client-sdk/issues/71)) ([b02f90e](https://github.com/bucketeer-io/ios-client-sdk/commit/b02f90e1051693e1a5bdde930046685a0bd65373))
* update error metrics report ([#68](https://github.com/bucketeer-io/ios-client-sdk/issues/68)) ([4092c00](https://github.com/bucketeer-io/ios-client-sdk/commit/4092c007202d71e4f646fe6a0384946db1a7e9d5))

## [2.1.2](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.1...v2.1.2) (2023-12-19)


### Bug Fixes

* could not parser error when the body is a text or empty ([#51](https://github.com/bucketeer-io/ios-client-sdk/issues/51)) ([4a5dc0d](https://github.com/bucketeer-io/ios-client-sdk/commit/4a5dc0d14fc231aba74ee21442841da46028a42e))


### Miscellaneous

* reduce unnecessary API ([#49](https://github.com/bucketeer-io/ios-client-sdk/issues/49)) ([c790e2a](https://github.com/bucketeer-io/ios-client-sdk/commit/c790e2a3b353d289fd0b2437c91b8761965daf3b))


### Build System

* change Swiftlint not running when Carthage builds ([#54](https://github.com/bucketeer-io/ios-client-sdk/issues/54)) ([29938c9](https://github.com/bucketeer-io/ios-client-sdk/commit/29938c949bf9daebb46731cf5ed430661b828a14))
* clean up for Xcode project ([#57](https://github.com/bucketeer-io/ios-client-sdk/issues/57)) ([b59b226](https://github.com/bucketeer-io/ios-client-sdk/commit/b59b226d9725d5ea955637a4bc6c5fb1ad504c76))
* introduce XcodeGen ([#58](https://github.com/bucketeer-io/ios-client-sdk/issues/58)) ([b6cb562](https://github.com/bucketeer-io/ios-client-sdk/commit/b6cb5629814094a0d1a2394df6e235af860bdb17))
* remove "Test" of configuration ([#52](https://github.com/bucketeer-io/ios-client-sdk/issues/52)) ([7c77b7c](https://github.com/bucketeer-io/ios-client-sdk/commit/7c77b7c91e12a8d82b5b7e9b50559b08376d450b))

## [2.1.1](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.1.0...v2.1.1) (2023-10-02)


### Bug Fixes

* missing timeout value in the timeout error event ([#45](https://github.com/bucketeer-io/ios-client-sdk/issues/45)) ([5a19b80](https://github.com/bucketeer-io/ios-client-sdk/commit/5a19b802e56ff0653266c17c54ce5a91dd1c2bd7))


### Miscellaneous

* add sdk_version to the network requests ([#48](https://github.com/bucketeer-io/ios-client-sdk/issues/48)) ([8c29c18](https://github.com/bucketeer-io/ios-client-sdk/commit/8c29c183d416251e82a4bb59b3430617b9cfc1a3))
* change to use feature_id for the active evaluations map ([#44](https://github.com/bucketeer-io/ios-client-sdk/issues/44)) ([a3b308d](https://github.com/bucketeer-io/ios-client-sdk/commit/a3b308d032be592f9fab35e29ccc0045c2a7594f))


### Build System

* change to get api credentials from xcconfig file ([#46](https://github.com/bucketeer-io/ios-client-sdk/issues/46)) ([cb76294](https://github.com/bucketeer-io/ios-client-sdk/commit/cb7629479f4afc3a7d78fef36b55e016c609914e))

## [2.1.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.0.2...v2.1.0) (2023-09-08)

From this version, the SDK will only update the flags that have been updated on the server instead of deleting and inserting all flags every time a flag changes. This will improve response time and network traffic between the client and server.

### Features

* support for background mode iOS 13+ ([#28](https://github.com/bucketeer-io/ios-client-sdk/issues/28)) ([0161cdf](https://github.com/bucketeer-io/ios-client-sdk/commit/0161cdf905c2db405743db7e572582f9429eb611))
* change the API response format to improve the response time ([#19](https://github.com/bucketeer-io/ios-client-sdk/issues/19)) ([196c2c9](https://github.com/bucketeer-io/ios-client-sdk/commit/196c2c98501f5bb54548d7b9a71bf0fdf5c5fd38))

### Bug Fixes

* crash when flushing and destroy the client ([#40](https://github.com/bucketeer-io/ios-client-sdk/issues/40)) ([a2628f9](https://github.com/bucketeer-io/ios-client-sdk/commit/a2628f97948b806f914faf1b77dc664cbc197e78))
* evaluation scheduler not being reset when the request succeeds ([#37](https://github.com/bucketeer-io/ios-client-sdk/issues/37)) ([8df5ae3](https://github.com/bucketeer-io/ios-client-sdk/commit/8df5ae3955d31f74371351a055ecc66f318089e3))
* network error being reported as internal sdk error ([#39](https://github.com/bucketeer-io/ios-client-sdk/issues/39)) ([01d6119](https://github.com/bucketeer-io/ios-client-sdk/commit/01d6119e02869adabe261d2e072ad5db0767899b))

### Miscellaneous

* fix lint error in the podspec ([#41](https://github.com/bucketeer-io/ios-client-sdk/issues/41)) ([99fd16a](https://github.com/bucketeer-io/ios-client-sdk/commit/99fd16a9d7cbafaa6a8817f160af0444aa3cd37d))

## [2.0.2](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.0.1...v2.0.2) (2023-08-23)


### Bug Fixes

* evaluation polling interval setting ([#31](https://github.com/bucketeer-io/ios-client-sdk/issues/31)) ([64da192](https://github.com/bucketeer-io/ios-client-sdk/commit/64da19220ed2e3a2520a9644cc14320e39c8eb76))
* events not being sent to the server ([#30](https://github.com/bucketeer-io/ios-client-sdk/issues/30)) ([0bb11c8](https://github.com/bucketeer-io/ios-client-sdk/commit/0bb11c8f3749c286f359a5cd4562ae50c06edeed))

## [2.0.1](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.0.0...v2.0.1) (2023-08-09)


### Features

* support swift package manager ([#4](https://github.com/bucketeer-io/ios-client-sdk/issues/4)) ([276aa89](https://github.com/bucketeer-io/ios-client-sdk/commit/276aa89251fc85acdf98fcc6773dd34309d072e0))


### Bug Fixes

* concurrency while creating the client instance ([#11](https://github.com/bucketeer-io/ios-client-sdk/issues/11)) ([4b880a4](https://github.com/bucketeer-io/ios-client-sdk/commit/4b880a4c68ae3ed04b1d5e15d6f00517f9bc8ed4))
* functions are not accessible in the BKTUser struct ([#5](https://github.com/bucketeer-io/ios-client-sdk/issues/5)) ([c62bc8e](https://github.com/bucketeer-io/ios-client-sdk/commit/c62bc8ec0d76d175b182023ac9a390f1cb891074))
* sending duplicate events ([#24](https://github.com/bucketeer-io/ios-client-sdk/issues/24)) ([b84bb58](https://github.com/bucketeer-io/ios-client-sdk/commit/b84bb5840af722d02963c4b009f866961cff5461))


### Miscellaneous

* add variation name property to BKTEvaluation ([#12](https://github.com/bucketeer-io/ios-client-sdk/issues/12)) ([fb02f5a](https://github.com/bucketeer-io/ios-client-sdk/commit/fb02f5a6311a78ef31e2760438c0fa574eb8a155))
* added builder pattern to BKTConfig ([#13](https://github.com/bucketeer-io/ios-client-sdk/issues/13)) ([48dff87](https://github.com/bucketeer-io/ios-client-sdk/commit/48dff87dbe27791fde7dd47293741f4b64adebe2))
* added builder pattern to BKTUser ([#14](https://github.com/bucketeer-io/ios-client-sdk/issues/14)) ([b444efe](https://github.com/bucketeer-io/ios-client-sdk/commit/b444efee76559ee204c9deb0c76acae9ff190312))
* change background task id ([#22](https://github.com/bucketeer-io/ios-client-sdk/issues/22)) ([95ba45b](https://github.com/bucketeer-io/ios-client-sdk/commit/95ba45bb9dfbba44f6cc84b12e09a1c8a78627a1))
* change to throw an exception instead of using fatalError from BKTClient.shared ([#18](https://github.com/bucketeer-io/ios-client-sdk/issues/18)) ([881de7f](https://github.com/bucketeer-io/ios-client-sdk/commit/881de7fbd575fb1c01946ccbb62c13a179deea18))
* update bundle identifier ([#21](https://github.com/bucketeer-io/ios-client-sdk/issues/21)) ([7ec60d8](https://github.com/bucketeer-io/ios-client-sdk/commit/7ec60d82e9213e5f7fc4a21ef896f411ee8c406c))

## 2.0.0 (2023-05-31)


### Features

* add initial implementation ([5d85c6f](https://github.com/bucketeer-io/ios-client-sdk/commit/5d85c6fab1ddb47b32a689a4d6abf3ff79b7a779))
