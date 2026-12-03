//
//  ESPCurrentWifiStatus.swift
//  ESPProvision
//
//  Created by el.zhao on 2026/12/3.
//  Copyright © 2026 Espressif. All rights reserved.
//

import Foundation

/// A snapshot read from the device's prov-config endpoint.
public struct ESPCurrentWifiStatus {
    public let connected: Bool
    public let ssid: String?
    public let ipAddress: String?

    public init(connected: Bool, ssid: String?, ipAddress: String?) {
        self.connected = connected
        self.ssid = ssid
        self.ipAddress = ipAddress
    }
}
