// MeetingDetector.swift
// EyeGuardian — Smart Meeting Detection [PRO]

import Foundation
import AppKit
import CoreAudio

// MARK: - MeetingDetector

/// Detects active meetings via running apps + mic-in-use heuristics.
@MainActor @Observable
final class MeetingDetector {

    // MARK: - State

    private(set) var isMeetingDetected: Bool = false
    private(set) var detectedAppName: String?
    private var pollingTask: Task<Void, Never>?
    private var gracePeriodTask: Task<Void, Never>?

    // MARK: - Known Meeting App Bundle IDs

    private let meetingBundleIDs: [String: String] = [
        "com.tinyspeck.slackmacgap": "Slack",
        "com.microsoft.teams2": "Teams",
        "com.microsoft.teams": "Teams",
        "us.zoom.xos": "Zoom",
        "com.apple.facetime": "FaceTime",
        "com.google.Chrome": "Chrome"
    ]

    // MARK: - Start / Stop

    func start() {
        guard EntitlementManager.shared.canUseSmartMeeting else { return }
        stop()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.checkForMeeting()
                try? await Task.sleep(for: .seconds(5))
            }
        }
    }

    func stop() {
        pollingTask?.cancel()
        pollingTask = nil
        gracePeriodTask?.cancel()
        gracePeriodTask = nil
        isMeetingDetected = false
        detectedAppName = nil
    }

    // MARK: - Detection Logic

    private func checkForMeeting() {
        let runningApps = NSWorkspace.shared.runningApplications
        let runningBundleIDs = Set(runningApps.compactMap(\.bundleIdentifier))

        // Check if any known meeting app is running
        var foundApp: String?
        for (bundleID, name) in meetingBundleIDs {
            if runningBundleIDs.contains(bundleID) {
                foundApp = name
                break
            }
        }

        // Check if mic is in use (simplified heuristic)
        let micActive = isMicrophoneActive()

        let meetingActive = foundApp != nil && micActive

        if meetingActive {
            gracePeriodTask?.cancel()
            gracePeriodTask = nil

            if !isMeetingDetected {
                isMeetingDetected = true
                detectedAppName = foundApp
            }
        } else if isMeetingDetected {
            // Grace period: wait 30 seconds before declaring meeting over
            if gracePeriodTask == nil {
                gracePeriodTask = Task { [weak self] in
                    try? await Task.sleep(for: .seconds(30))
                    guard !Task.isCancelled else { return }
                    self?.isMeetingDetected = false
                    self?.detectedAppName = nil
                }
            }
        }
    }

    // MARK: - Microphone Check

    /// Checks if any audio input device is currently active.
    private func isMicrophoneActive() -> Bool {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var deviceID: AudioDeviceID = 0
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)

        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0, nil,
            &size, &deviceID
        )

        guard status == noErr, deviceID != kAudioObjectUnknown else { return false }

        // Check if device is running (has active streams)
        var isRunning: UInt32 = 0
        var runningSize = UInt32(MemoryLayout<UInt32>.size)
        var runningAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        let runStatus = AudioObjectGetPropertyData(
            deviceID,
            &runningAddress,
            0, nil,
            &runningSize, &isRunning
        )

        return runStatus == noErr && isRunning != 0
    }
}
