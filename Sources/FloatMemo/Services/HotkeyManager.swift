import Foundation
import AppKit
import Carbon.HIToolbox

extension Notification.Name {
    static let createNewMemo = Notification.Name("createNewMemo")
    static let toggleAllMemos = Notification.Name("toggleAllMemos")
}

// Global event handler function for Carbon hotkey events
private func hotkeyHandler(nextHandler: EventHandlerCallRef?, event: EventRef?, userData: UnsafeMutableRawPointer?) -> OSStatus {
    var hotkeyID = EventHotKeyID()
    let status = GetEventParameter(
        event,
        EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID),
        nil,
        MemoryLayout<EventHotKeyID>.size,
        nil,
        &hotkeyID
    )

    guard status == noErr else { return status }

    DispatchQueue.main.async {
        switch hotkeyID.id {
        case 1: // New memo
            NotificationCenter.default.post(name: .createNewMemo, object: nil)
        case 2: // Toggle all
            NotificationCenter.default.post(name: .toggleAllMemos, object: nil)
        default:
            break
        }
    }

    return noErr
}

@MainActor
class HotkeyManager {
    private var newMemoHotkeyRef: EventHotKeyRef?
    private var toggleAllHotkeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    private static let newMemoHotkeyID = EventHotKeyID(signature: OSType(0x464D4E57), id: 1) // "FMNW"
    private static let toggleAllHotkeyID = EventHotKeyID(signature: OSType(0x464D4E57), id: 2)

    init(windowManager: WindowManager) {
        registerHotkeys()
    }

    private func registerHotkeys() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        // Install the event handler
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            hotkeyHandler,
            1,
            &eventType,
            nil,
            &eventHandler
        )

        guard status == noErr else {
            print("Failed to install event handler: \(status)")
            return
        }

        // Register Cmd+Shift+N for new memo
        let newMemoID = Self.newMemoHotkeyID
        var newMemoRef: EventHotKeyRef?
        let newMemoStatus = RegisterEventHotKey(
            UInt32(kVK_ANSI_N),
            UInt32(cmdKey | shiftKey),
            newMemoID,
            GetApplicationEventTarget(),
            0,
            &newMemoRef
        )

        if newMemoStatus == noErr {
            newMemoHotkeyRef = newMemoRef
        } else {
            print("Failed to register new memo hotkey: \(newMemoStatus)")
        }

        // Register Cmd+Shift+M for toggle all
        let toggleAllID = Self.toggleAllHotkeyID
        var toggleAllRef: EventHotKeyRef?
        let toggleAllStatus = RegisterEventHotKey(
            UInt32(kVK_ANSI_M),
            UInt32(cmdKey | shiftKey),
            toggleAllID,
            GetApplicationEventTarget(),
            0,
            &toggleAllRef
        )

        if toggleAllStatus == noErr {
            toggleAllHotkeyRef = toggleAllRef
        } else {
            print("Failed to register toggle all hotkey: \(toggleAllStatus)")
        }
    }

    deinit {
        if let ref = newMemoHotkeyRef {
            UnregisterEventHotKey(ref)
        }
        if let ref = toggleAllHotkeyRef {
            UnregisterEventHotKey(ref)
        }
        if let handler = eventHandler {
            RemoveEventHandler(handler)
        }
    }
}
