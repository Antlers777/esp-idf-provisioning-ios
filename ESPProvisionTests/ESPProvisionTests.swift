// Copyright 2020 Espressif Systems
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
//  ESPProvisionTests.swift
//  ESPProvisionTests
//
//

import Foundation
import XCTest
@testable import ESPProvision

final class ESPProvisionTests: XCTestCase {
    private func response(state: WifiStationState, connected: WifiConnectedState? = nil,
                          status: Status = .success,
                          messageType: NetworkConfigMsgType = .typeRespGetWifiStatus) throws -> Data {
        var body = RespGetWifiStatus()
        body.status = status
        body.wifiStaState = state
        if let connected = connected { body.wifiConnected = connected }
        var payload = NetworkConfigPayload()
        payload.msg = messageType
        payload.respGetWifiStatus = body
        return try payload.serializedData()
    }

    func testConnectedResponseDecodesUtf8SsidAndIp() throws {
        var wifi = WifiConnectedState()
        wifi.ssid = Data("办公室-2.4G".utf8)
        wifi.ip4Addr = "192.168.1.108"
        let value = try ESPDevice.parseCurrentWifiStatusResponse(
            response(state: .connected, connected: wifi))
        XCTAssertTrue(value.connected)
        XCTAssertEqual(value.ssid, "办公室-2.4G")
        XCTAssertEqual(value.ipAddress, "192.168.1.108")
    }

    func testDisconnectedResponseDoesNotExposeNetworkDetails() throws {
        let value = try ESPDevice.parseCurrentWifiStatusResponse(response(state: .disconnected))
        XCTAssertFalse(value.connected)
        XCTAssertNil(value.ssid)
        XCTAssertNil(value.ipAddress)
    }

    func testUnexpectedMessageTypeIsRejected() throws {
        XCTAssertThrowsError(try ESPDevice.parseCurrentWifiStatusResponse(
            response(state: .disconnected, messageType: .typeRespApplyWifiConfig)))
    }

    func testFailedProtocolStatusIsRejected() throws {
        XCTAssertThrowsError(try ESPDevice.parseCurrentWifiStatusResponse(
            response(state: .disconnected, status: .invalidSession)))
    }

    func testConnectedWithoutNetworkDetailsIsRejected() throws {
        XCTAssertThrowsError(try ESPDevice.parseCurrentWifiStatusResponse(response(state: .connected)))
    }

    func testMalformedProtobufIsRejected() {
        XCTAssertThrowsError(try ESPDevice.parseCurrentWifiStatusResponse(Data([0xff])))
    }
}
