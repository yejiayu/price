import AppKit
import Carbon

extension Notification.Name {
    static let toggleQueryPanel = Notification.Name("toggleQueryPanel")
    static let focusQueryInput = Notification.Name("focusQueryInput")
    static let dismissQueryPanel = Notification.Name("dismissQueryPanel")
}

final class HotKeyManager {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    func registerOptionSpace() {
        var eventSpec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: OSType(kEventHotKeyPressed))

        let callback: EventHandlerUPP = { _, eventRef, _ in
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                eventRef,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )

            if status == noErr && hotKeyID.id == 1 {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .toggleQueryPanel, object: nil)
                }
            }
            return noErr
        }

        InstallEventHandler(GetApplicationEventTarget(), callback, 1, &eventSpec, nil, &eventHandler)

        let hotKeyID = EventHotKeyID(signature: OSType(0x50524b59), id: 1) // PRKY
        RegisterEventHotKey(UInt32(kVK_Space), UInt32(optionKey), hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }
}
