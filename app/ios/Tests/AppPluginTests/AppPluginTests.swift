import AppPlugin
import Capacitor
import UIKit
import XCTest

final class AppPluginTests: XCTestCase {
    func testExample() throws {
        // XCTest Documentation
        // https://developer.apple.com/documentation/xctest

        // Defining Test Cases and Test Methods
        // https://developer.apple.com/documentation/xctest/defining_test_cases_and_test_methods
    }

    /// Preserves the permission to open a document in place in the emitted URL event.
    func testURLOpenPreservesTrueOpenInPlace() throws {
        // Given a URL opened with permission to access the document in place.
        let options: [UIApplication.OpenURLOptionsKey: Any] = [.openInPlace: true]

        // When the plugin receives the native URL notification.
        let event = try receiveURLOpenEvent(options: options)

        // Then the listener receives a boolean true.
        XCTAssertEqual(event["iosOpenInPlace"] as? Bool, true)
    }

    /// Preserves the requirement to copy a document in the emitted URL event.
    func testURLOpenPreservesFalseOpenInPlace() throws {
        // Given a URL opened without permission to access the document in place.
        let options: [UIApplication.OpenURLOptionsKey: Any] = [.openInPlace: false]

        // When the plugin receives the native URL notification.
        let event = try receiveURLOpenEvent(options: options)

        // Then the listener receives a boolean false.
        XCTAssertEqual(event["iosOpenInPlace"] as? Bool, false)
    }

    /// Uses UIKit's copy-required default when the open-in-place option is absent.
    func testURLOpenDefaultsOpenInPlaceToFalse() throws {
        // Given a URL notification without an open-in-place option.
        let options: [UIApplication.OpenURLOptionsKey: Any] = [:]

        // When the plugin receives the native URL notification.
        let event = try receiveURLOpenEvent(options: options)

        // Then the listener receives a boolean false rather than an empty string.
        XCTAssertEqual(event["iosOpenInPlace"] as? Bool, false)
    }

    /// Preserves boolean values bridged from Objective-C as NSNumber.
    func testURLOpenPreservesNSNumberOpenInPlace() throws {
        // Given each boolean value in its Objective-C representation.
        for expected in [true, false] {
            let options: [UIApplication.OpenURLOptionsKey: Any] = [.openInPlace: NSNumber(value: expected)]

            // When the plugin receives the native URL notification.
            let event = try receiveURLOpenEvent(options: options)

            // Then the listener receives the corresponding boolean.
            XCTAssertEqual(event["iosOpenInPlace"] as? Bool, expected)
        }
    }

    private func receiveURLOpenEvent(options: [UIApplication.OpenURLOptionsKey: Any]) throws -> [String: Any] {
        let plugin = AppPlugin()
        plugin.load()
        var event: [String: Any]?
        let listener = try XCTUnwrap(CAPPluginCall(
            callbackId: "url-open-test",
            methodName: "addListener",
            options: ["eventName": "appUrlOpen"],
            success: { result, _ in event = result?.data },
            error: { _ in XCTFail("Unable to listen for URL events") }
        ))
        plugin.addListener(listener)

        NotificationCenter.default.post(name: .capacitorOpenURL, object: [
            "url": URL(fileURLWithPath: "/tmp/document.txt"),
            "options": options
        ])

        return try XCTUnwrap(event)
    }
}
