//
//  GeofenceListenerTests.swift
//
//  Created on 08.10.2026.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import CoreLocation
import XCTest
@testable import Lock_Watcher

/// @test-required
@MainActor
final class GeofenceListenerTests: XCTestCase {
    private var detector: MockLockDetector!
    private var monitor: MockLocationMonitor!
    private var clock: StubValue<Date>!
    private var sut: GeofenceListener!
    
    private let origin = CLLocationCoordinate2D(latitude: 50.4501, longitude: 30.5234)
    
    override func setUp() async throws {
        try await super.setUp()
        let clock = StubValue(Date(timeIntervalSince1970: 1_000_000))
        self.clock = clock
        detector = MockLockDetector()
        monitor = MockLocationMonitor()
        sut = GeofenceListener(logger: LogMock(), lockDetector: detector, monitor: monitor, now: { clock.value }, threshold: 100)
    }
    
    override func tearDown() async throws {
        sut.stop()
        sut = nil
        monitor = nil
        detector = nil
        clock = nil
        try await super.tearDown()
    }
    
    /// A fix `meters` north of `origin`, taken now unless `age` says otherwise.
    private func fix(north meters: CLLocationDistance, accuracy: CLLocationAccuracy = 10, age: TimeInterval = 0) -> CLLocation {
        let coordinate = CLLocationCoordinate2D(latitude: origin.latitude + meters / 111_320, longitude: origin.longitude)
        return CLLocation(coordinate: coordinate, altitude: 0, horizontalAccuracy: accuracy, verticalAccuracy: -1, timestamp: clock.value.addingTimeInterval(-age))
    }
    
    private func tick(_ locked: Bool) {
        clock.value = clock.value.addingTimeInterval(1)
        detector.tick(locked: locked)
    }
    
    private func finish(_ stream: AsyncStream<ListenerEvent>) async -> [TriggerType] {
        sut.stop()
        return await collectTriggers(stream)
    }
    
    // MARK: - Movement
    
    /// Emits one fix per element, one second apart, so each has a later timestamp.
    private func emit(north distances: CLLocationDistance...) {
        for meters in distances {
            clock.value = clock.value.addingTimeInterval(1)
            monitor.emit(fix(north: meters))
        }
    }
    
    private func triggers(movingTo distances: [CLLocationDistance], threshold: CLLocationDistance) async -> [TriggerType] {
        let clock = clock!
        sut = GeofenceListener(logger: LogMock(), lockDetector: detector, monitor: monitor, now: { clock.value }, threshold: threshold)
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0))
        tick(true)
        for meters in distances {
            emit(north: meters)
        }
        return await finish(stream)
    }
    
    func testConfirmedMoveYieldsOnce() async {
        let result = await triggers(movingTo: [120, 120, 240, 240], threshold: 100)
        XCTAssertEqual(result, [.locationChanged])
    }
    
    func testMoveBelowThresholdYieldsNothing() async {
        let result = await triggers(movingTo: [90, 90], threshold: 100)
        XCTAssertEqual(result, [])
    }
    
    func testSameMoveFiresForAShorterThreshold() async {
        let result = await triggers(movingTo: [30, 30], threshold: 25)
        XCTAssertEqual(result, [.locationChanged])
    }
    
    func testSingleOutlierYieldsNothing() async {
        let result = await triggers(movingTo: [120, 0, 120, 0], threshold: 100)
        XCTAssertEqual(result, [])
    }
    
    func testCandidateRequestsAFixAndIgnoresItsOwnRepeat() async {
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0))
        tick(true)
        let requestsBefore = monitor.requestFixCount
        
        let outlier = fix(north: 120)
        monitor.emit(outlier)
        monitor.emit(outlier)
        
        XCTAssertEqual(monitor.requestFixCount, requestsBefore + 1)
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testUnlockClearsTheCandidate() async {
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0))
        tick(true)
        emit(north: 120)
        tick(false)
        monitor.emit(fix(north: 0))
        tick(true)
        emit(north: 120)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testFixesWhileUnlockedOnlyMoveTheBaseline() async {
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0))
        clock.value = clock.value.addingTimeInterval(GeofenceRule.baselineWindow + 1)
        monitor.emit(fix(north: 600))
        tick(true)
        emit(north: 650, 650)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testFixBeforeFirstTickIsDropped() async {
        let stream = sut.start()
        monitor.emit(fix(north: 0))
        tick(false)
        tick(true)
        emit(north: 600, 600)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testStartedMidLockHasNoBaseline() async {
        let stream = sut.start()
        tick(true)
        monitor.emit(fix(north: 0))
        emit(north: 600, 600)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testStaleFixIsNotABaseline() async {
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0, age: 86_400))
        tick(true)
        emit(north: 600, 600)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testFailedUnlockFixLeavesNoBaseline() async {
        let stream = sut.start()
        tick(false)
        monitor.emit(fix(north: 0))
        tick(true)
        tick(false)
        tick(true)
        emit(north: 600, 600)
        
        let triggers = await finish(stream)
        XCTAssertEqual(triggers, [])
    }
    
    func testUnlockRequestsAFix() {
        _ = sut.start()
        tick(false)
        XCTAssertEqual(monitor.requestFixCount, 1)
        tick(false)
        XCTAssertEqual(monitor.requestFixCount, 1)
    }
    
    // MARK: - Authorization
    
    func testUnauthorizedStatusesDoNotMonitor() {
        for status: CLAuthorizationStatus in [.denied, .restricted, .notDetermined] {
            let monitor = MockLocationMonitor()
            monitor.authorizationStatus = status
            let listener = GeofenceListener(logger: LogMock(), lockDetector: detector, monitor: monitor, now: { Date() }, threshold: 100)
            
            _ = listener.start()
            
            XCTAssertFalse(listener.isRunning, "status \(status.rawValue)")
            XCTAssertEqual(monitor.startCount, 0, "status \(status.rawValue)")
            listener.stop()
        }
    }
    
    func testLateGrantStartsAndRevokeStopsMonitoring() {
        monitor.authorizationStatus = .notDetermined
        _ = sut.start()
        XCTAssertFalse(sut.isRunning)
        
        monitor.changeAuthorization(to: .authorizedAlways)
        XCTAssertTrue(sut.isRunning)
        XCTAssertEqual(monitor.startCount, 1)
        
        monitor.changeAuthorization(to: .denied)
        XCTAssertFalse(sut.isRunning)
        XCTAssertEqual(monitor.stopCount, 1)
    }
    
    func testRestrictionStopsActiveMonitoring() {
        _ = sut.start()
        XCTAssertTrue(sut.isRunning)
        
        monitor.changeAuthorization(to: .restricted)
        
        XCTAssertFalse(sut.isRunning)
        XCTAssertEqual(monitor.stopCount, 1)
    }
    
    func testStartIsIdempotentAndStopEndsMonitoring() {
        _ = sut.start()
        _ = sut.start()
        XCTAssertTrue(sut.isRunning)
        XCTAssertEqual(monitor.startCount - monitor.stopCount, 1)
        
        sut.stop()
        XCTAssertFalse(sut.isRunning)
        XCTAssertEqual(monitor.startCount, monitor.stopCount)
        XCTAssertNil(monitor.onFix)
    }
    
    // MARK: - Rule
    
    func testRuleRejectsInaccurateOrStaleFixes() {
        let now = clock.value
        XCTAssertTrue(GeofenceRule.isUsable(fix(north: 0), now: now))
        XCTAssertFalse(GeofenceRule.isUsable(fix(north: 0, accuracy: -1), now: now))
        XCTAssertFalse(GeofenceRule.isUsable(fix(north: 0, accuracy: 101), now: now))
        XCTAssertFalse(GeofenceRule.isUsable(fix(north: 0, age: 121), now: now))
    }
    
    func testRuleComparesTheRawDistance() {
        let start = fix(north: 0, accuracy: 90)
        let end = fix(north: 50, accuracy: 90)
        let distance = end.distance(from: start)
        
        XCTAssertTrue(GeofenceRule.hasMoved(from: start, to: end, threshold: distance))
        XCTAssertFalse(GeofenceRule.hasMoved(from: start, to: end, threshold: distance + 0.1))
    }
    
    func testBaselineWeightsAccurateFixesMore() throws {
        let fixes = [fix(north: 100, accuracy: 100), fix(north: 0, accuracy: 10)]
        
        let baseline = try XCTUnwrap(GeofenceRule.baseline(from: fixes, now: clock.value))
        
        XCTAssertEqual(baseline.distance(from: fix(north: 0)), 1, accuracy: 0.1)
    }
    
    func testBaselineSkipsFixesOutsideTheWindow() throws {
        let fixes = [fix(north: 500, age: 61), fix(north: 0, age: 2), fix(north: 10, age: 1)]
        
        let baseline = try XCTUnwrap(GeofenceRule.baseline(from: fixes, now: clock.value))
        
        XCTAssertEqual(baseline.distance(from: fix(north: 5)), 0, accuracy: 0.1)
    }
    
    func testBaselineFallsBackToTheNewestFix() {
        let old = fix(north: 0, age: 100)
        XCTAssertEqual(GeofenceRule.baseline(from: [old], now: clock.value), old)
        XCTAssertNil(GeofenceRule.baseline(from: [], now: clock.value))
    }
    
    func testBaselineAveragesAcrossThe180Meridian() throws {
        let fixes = [CLLocation(latitude: 0, longitude: 179.9999), CLLocation(latitude: 0, longitude: -179.9999)].map {
            CLLocation(coordinate: $0.coordinate, altitude: 0, horizontalAccuracy: 10, verticalAccuracy: -1, timestamp: clock.value)
        }
        
        let baseline = try XCTUnwrap(GeofenceRule.baseline(from: fixes, now: clock.value))
        
        XCTAssertEqual(abs(baseline.coordinate.longitude), 180, accuracy: 0.00001)
    }
}

// MARK: - Source Info

// @source-file: Source/Listeners/GeofenceListener.swift
