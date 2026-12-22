//
//  DetectSnapshotViews.swift
//
//  Created on 23.08.2023.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import SwiftUI

/// A view component that provides a toggle for the user to enable or disable snapshot functionality upon system wake up.
struct UseSnapshotOnWakeUpView: View {
    @Binding var isUseSnapshotOnWakeUp: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnWakeUp) {
            Text("SnapshotOnWakeUp")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.wakeUpToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnWakeUp)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that provides a toggle for the user to enable or disable snapshot functionality upon system login.
struct UseSnapshotOnLoginView: View {
    @Binding var isUseSnapshotOnLogin: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnLogin) {
            Text("SnapshotOnLogin")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.loginToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnLogin)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that provides a toggle for the user to enable or disable snapshot functionality when the wrong password is entered.
struct UseSnapshotOnWrongPasswordView: View {
    @Binding var isUseSnapshotOnWrongPassword: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnWrongPassword) {
            Text("SnapshotOnWrongPassword")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.wrongPasswordToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnWrongPassword)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that provides a toggle for the user to enable or disable snapshot functionality when the system switches to battery power.
struct UseSnapshotOnSwitchToBatteryPowerView: View {
    @Binding var isUseSnapshotOnSwitchToBatteryPower: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnSwitchToBatteryPower) {
            Text("SnapshotOnSwitchToBatteryPower")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.batteryToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnBattery)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A view component that provides a toggle for the user to enable or disable snapshot functionality when a USB is mounted.
struct UseSnapshotOnUSBMountView: View {
    @Binding var isUseSnapshotOnUSBMount: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnUSBMount) {
            Text("SnapshotOnUSBMount")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.usbToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnUSB)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// A toggle for taking a snapshot when a display is attached while the Mac is locked.
struct UseSnapshotOnDisplayAttachView: View {
    @Binding var isUseSnapshotOnDisplayAttach: Bool
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnDisplayAttach) {
            Text("SnapshotOnDisplayAttach")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.displayAttachToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnDisplayAttach)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
    }
}

/// The value text and stepper at the trailing edge of a tuning row.
struct TuningStepper: View {
    let text: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        HStack(spacing: DesignSystem.Spacing.sm) {
            Text(text)
                .monospacedDigit()
                .foregroundStyle(DesignSystem.Colors.secondaryText)
            Stepper(value: $value, in: range) {
                EmptyView()
            }
            .labelsHidden()
        }
    }
}

/// A toggle for taking a snapshot when the Mac moves while locked, and the distance row under it.
/// Two form rows, so the caller attaches modifiers to a row, not to the pair.
@MainActor
struct UseSnapshotOnLocationChangeView: View {
    @Binding var isUseSnapshotOnLocationChange: Bool
    @Binding var locationChangeDistance: Int
    @State private var isDistanceInfoShown = false
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnLocationChange) {
            Text("SnapshotOnLocationChange")
        }
        .help(Text("SnapshotOnLocationChangeHelp"))
        .accessibilityIdentifier(AccessibilityID.Settings.locationChangeToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnLocationChange)
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        
        let distanceValue = String(format: NSLocalizedString("LocationChangeDistanceValue %d", comment: "Distance in meters"), locationChangeDistance)
        LabeledContent {
            HStack(spacing: DesignSystem.Spacing.sm) {
                TuningStepper(text: distanceValue, value: $locationChangeDistance, range: TriggerSettings.locationChangeDistanceRange)
                    .disabled(!isUseSnapshotOnLocationChange)
                    .accessibilityIdentifier(AccessibilityID.Settings.locationChangeDistanceStepper)
                    .accessibilityLabel(AccessibilityLabel.Settings.locationChangeDistance)
                    .accessibilityValue(distanceValue)
                // Stays enabled with the trigger off, so the ranges can be read before turning it on.
                Button {
                    isDistanceInfoShown.toggle()
                } label: {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier(AccessibilityID.Settings.locationChangeDistanceInfoButton)
                .accessibilityLabel(AccessibilityLabel.Settings.locationChangeDistanceInfo)
                .popover(isPresented: $isDistanceInfoShown, arrowEdge: .trailing) {
                    LocationChangeDistanceInfoView()
                }
            }
        } label: {
            Text("LocationChangeDistance")
        }
    }
}

/// Explains what each distance range detects and how often it misfires.
struct LocationChangeDistanceInfoView: View {
    private static let ranges: [(title: LocalizedStringKey, detail: LocalizedStringKey)] = [
        ("LocationDistanceRange1", "LocationDistanceRange1Info"),
        ("LocationDistanceRange2", "LocationDistanceRange2Info"),
        ("LocationDistanceRange3", "LocationDistanceRange3Info"),
        ("LocationDistanceRange4", "LocationDistanceRange4Info"),
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
            Text("LocationDistanceInfoTitle")
                .font(.headline)
            ForEach(Self.ranges.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
                    Text(Self.ranges[index].title)
                        .fontWeight(.semibold)
                    Text(Self.ranges[index].detail)
                        .foregroundStyle(DesignSystem.Colors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        // The popover inherits trailing alignment from the form row that presents it.
        .multilineTextAlignment(.leading)
        .padding(DesignSystem.Spacing.lg)
        .frame(width: 320, alignment: .leading)
    }
}

/// A toggle for taking a snapshot on keyboard or mouse input while the Mac is locked, and the delay row under it.
/// Two form rows, so the caller attaches modifiers to a row, not to the pair.
@MainActor
struct UseSnapshotOnLockedInputView: View {
    @Binding var isUseSnapshotOnLockedInput: Bool
    @Binding var lockedInputDelay: Int
    
    var body: some View {
        Toggle(isOn: $isUseSnapshotOnLockedInput) {
            // The delay has its own row below, so the title carries no count.
            Text("SnapshotOnLockedInput")
        }
        .accessibilityIdentifier(AccessibilityID.Settings.lockedInputToggle)
        .accessibilityLabel(AccessibilityLabel.Settings.snapshotOnLockedInput(lockedInputDelay))
        .accessibilityHint(AccessibilityHint.Settings.toggleHint)
        
        let delayValue = PluralLocalization.string("AccessibilityLockedInputDelayValue %d", count: lockedInputDelay)
        LabeledContent(AccessibilityLabel.Settings.lockedInputDelay) {
            TuningStepper(text: delayValue, value: $lockedInputDelay, range: TriggerSettings.lockedInputDelayRange)
        }
        .disabled(!isUseSnapshotOnLockedInput)
        .accessibilityIdentifier(AccessibilityID.Settings.lockedInputDelayStepper)
        .accessibilityValue(delayValue)
    }
}

#if DEBUG
    #Preview("Detect snapshot rows") {
        @Previewable @State var onWakeUp = true
        @Previewable @State var onLogin = true
        @Previewable @State var onWrongPassword = false
        @Previewable @State var onBattery = true
        @Previewable @State var onUSB = false
        @Previewable @State var onDisplayAttach = true
        @Previewable @State var onLocationChange = false
        @Previewable @State var locationChangeDistance = 25
        @Previewable @State var onLockedInput = true
        @Previewable @State var lockedInputDelay = 3
        
        Form {
            Section {
                UseSnapshotOnWakeUpView(isUseSnapshotOnWakeUp: $onWakeUp)
                UseSnapshotOnLoginView(isUseSnapshotOnLogin: $onLogin)
                UseSnapshotOnWrongPasswordView(isUseSnapshotOnWrongPassword: $onWrongPassword)
                UseSnapshotOnSwitchToBatteryPowerView(isUseSnapshotOnSwitchToBatteryPower: $onBattery)
                UseSnapshotOnUSBMountView(isUseSnapshotOnUSBMount: $onUSB)
                UseSnapshotOnDisplayAttachView(isUseSnapshotOnDisplayAttach: $onDisplayAttach)
                UseSnapshotOnLocationChangeView(isUseSnapshotOnLocationChange: $onLocationChange, locationChangeDistance: $locationChangeDistance)
                UseSnapshotOnLockedInputView(isUseSnapshotOnLockedInput: $onLockedInput, lockedInputDelay: $lockedInputDelay)
            }
        }
        .formStyle(.grouped)
        .frame(width: 480)
    }
#endif

// MARK: - Test Info

// @test-file: Tests/Utils/PluralLocalizationTests.swift
// @related-tests: Tests/ViewModels/SettingsViewModelTests.swift
// @test-coverage: Locked-input visible, spoken, and stepper-value counts use plural variants.
