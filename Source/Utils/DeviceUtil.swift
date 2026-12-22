//
//  DeviceUtil.swift
//
//  Created on 23.05.2022.
//  Copyright © 2026 Agnidia. All rights reserved.
//

import Darwin.sys.sysctl
import Foundation

/// Enumeration of supported device types.
enum Devices {
    /// Represents macOS laptop devices (like MacBook, MacBook Pro, and MacBook Air).
    case laptop
    /// Represents non-laptop macOS devices (like iMac, Mac Mini, etc.).
    case nonLaptop
}

/// Classifies the Mac this process runs on.
protocol DeviceUtilProtocol {
    /// Fetches the device type based on the hardware model.
    func device() -> Devices
}

/// `DeviceUtil` is a utility class that helps identify the type of macOS device.
public class DeviceUtil: DeviceUtilProtocol {
    /// Classifies the hardware model. A name without `MacBook` is matched against a hand-kept list of
    /// identifiers, so a laptop missing from it reads as `.nonLaptop`.
    ///
    /// - Returns: `.nonLaptop` also when the model cannot be read.
    func device() -> Devices {
        var size: size_t = 0
        let name = "hw.model"
        
        var res = sysctlbyname(name, nil, &size, nil, 0)
        
        if res != 0 {
            return .nonLaptop
        }
        
        var ret = [CChar](repeating: 0, count: size + 1)
        
        res = sysctlbyname(name, &ret, &size, nil, 0)
        
        let device: String? = if res == 0 {
            ret.withUnsafeBufferPointer { buffer in
                buffer.baseAddress.map { String(cString: $0) }
            }
        } else {
            nil
        }
        
        return if device?.contains("MacBook") == true ||
        device?.contains("Mac14,5") == true || device?.contains("Mac14,6") == true || device?.contains("Mac14,7") == true ||
        device?.contains("Mac14,9") == true || device?.contains("Mac14,10") == true || device?.contains("Mac14,15") == true ||
        device?.contains("Mac15,3") == true || device?.contains("Mac15,6") == true || device?.contains("Mac15,8") == true ||
        device?.contains("Mac15,9") == true || device?.contains("Mac15,10") == true || device?.contains("Mac15,11") == true ||
        device?.contains("Mac15,12") == true || device?.contains("Mac15,13") == true ||
        device?.contains("Mac16,1") == true || device?.contains("Mac16,5") == true || device?.contains("Mac16,6") == true ||
        device?.contains("Mac16,7") == true || device?.contains("Mac16,8") == true || device?.contains("Mac15,12") == true ||
        device?.contains("Mac16,13") == true {
            .laptop
        } else {
            .nonLaptop
        }
    }
}
