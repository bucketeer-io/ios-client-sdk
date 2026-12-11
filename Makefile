APP_NAME=Bucketeer

BUILD_SETTINGS ?= CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
CONFIGURATION ?= Debug
SCHEME ?= $(APP_NAME)
DEVICE ?= "iPhone\ 16"

XCODEBUILD=xcodebuild

OPTIONS=\
	-project $(APP_NAME).xcodeproj \
	-scheme $(SCHEME)

EXAMPLE_OPTIONS=\
	-project $(APP_NAME).xcodeproj \
	-scheme Example

DESTINATION_IPHONE=-destination "name=$(DEVICE)"
# CI sets SIMULATOR_OS. macos-15 runners no longer ship the iOS 18.2 runtime
# that Xcode 16.2 used, and iOS 18.4 simulator networking is broken.
SIMULATOR_OS ?=
ifeq ($(SIMULATOR_OS),)
DESTINATION=-destination 'platform=iOS Simulator,name=iPhone 16'
else
DESTINATION=-destination 'platform=iOS Simulator,name=iPhone 16,OS=$(SIMULATOR_OS)'
endif

CLEAN=rm -rf build
SHOW_BUILD_SETTINGS=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	-showBuildSettings
BUILD=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	build
BUILD_FOR_TESTING=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	build-for-testing
TEST_WITHOUT_BUILDING=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	-skip-testing:BucketeerTests/E2EBKTClientForceUpdateTests \
	-skip-testing:BucketeerTests/E2EEvaluationTests \
	-skip-testing:BucketeerTests/E2EEventTests \
	-skip-testing:BucketeerTests/E2EMetricsEventTests \
	-skip-testing:BucketeerTests/E2EEventWrapperSourceIdTests \
	-skip-testing:BucketeerTests/E2EHoldoutTests \
	-skip-testing:BucketeerTests/E2EStreamingProxyTests \
	-skip-testing:BucketeerTests/E2EStreamingDirectTests \
	test-without-building
E2E_WITHOUT_BUILDING=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	-only-testing:BucketeerTests/E2EBKTClientForceUpdateTests \
	-only-testing:BucketeerTests/E2EEvaluationTests \
	-only-testing:BucketeerTests/E2EEventTests \
	-only-testing:BucketeerTests/E2EMetricsEventTests \
	-only-testing:BucketeerTests/E2EEventWrapperSourceIdTests \
	-only-testing:BucketeerTests/E2EHoldoutTests \
	-only-testing:BucketeerTests/E2EStreamingProxyTests \
	-only-testing:BucketeerTests/E2EStreamingDirectTests \
	test-without-building E2E_API_ENDPOINT=$(E2E_API_ENDPOINT) E2E_API_KEY=$(E2E_API_KEY) E2E_PUBLIC_API_KEY=$(E2E_PUBLIC_API_KEY)
ALL_TEST_WITHOUT_BUILDING=$(XCODEBUILD) $(BUILD_SETTINGS) $(OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	test-without-building
BUILD_EXAMPLE=$(XCODEBUILD) $(BUILD_SETTINGS) $(EXAMPLE_OPTIONS) $(DESTINATION) \
	-configuration $(CONFIGURATION) \
	build

.PHONY: clean
clean:
	$(CLEAN)

.PHONY: settings
settings:
	$(SHOW_BUILD_SETTINGS)

.PHONY: build
build:
	$(BUILD)

.PHONY: build-for-testing
build-for-testing:
	$(BUILD_FOR_TESTING)

.PHONY: install-mint
install-mint:
	./hack/mint.sh --install

.PHONY: bootstrap-mint
bootstrap-mint:
	./hack/mint.sh --bootstrap

.PHONY: run-lint
run-lint:
	./hack/lint.sh --run

.PHONY: test-without-building
test-without-building:
	$(TEST_WITHOUT_BUILDING)

.PHONY: e2e-without-building
e2e-without-building:
	$(E2E_WITHOUT_BUILDING)

.PHONY: all-test-without-building
all-test-without-building:
	$(ALL_TEST_WITHOUT_BUILDING)

.PHONY: build-example
build-example:
	$(BUILD_EXAMPLE)

.PHONY: environment-setup
environment-setup:
	./hack/environment-setup.sh

.PHONY: generate-project-file
generate-project-file:
	./hack/xcodegen.sh --generate

.PHONY: create-xcframework-zip
create-xcframework-zip:
	./hack/create-xcframework.sh --zip

.PHONY: create-xcframework-scipio
create-xcframework-scipio:
	./hack/create-xcframework-scipio.sh --run

.PHONY: sort-proj
sort-proj:
	./hack/sort-Xcode-project-file $(APP_NAME).xcodeproj
