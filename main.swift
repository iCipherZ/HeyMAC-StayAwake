// Stay Awake: click the cup in the menu bar to keep the Mac awake, click again to stop. Right-click for options.
import AppKit
import IOKit.pwr_mgt
import ServiceManagement

final class StayAwake: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private var assertion = IOPMAssertionID(0)
    private(set) var isOn = false
    private var screenToo: Bool {
        get { UserDefaults.standard.object(forKey: "screenToo") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "screenToo") }
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "StayAwake"
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        draw()
        if CommandLine.arguments.contains("--test") { test() }
    }
    func applicationWillTerminate(_ n: Notification) { release() }

    @objc private func clicked() {
        let e = NSApp.currentEvent
        if e?.type == .rightMouseUp || (e?.type == .leftMouseUp && e?.modifierFlags.contains(.control) == true) { showMenu() } else { toggle() }
    }
    @objc private func toggle() { isOn ? release() : hold(); draw() }

    private func hold() {
        let type = screenToo ? kIOPMAssertionTypePreventUserIdleDisplaySleep : kIOPMAssertionTypePreventUserIdleSystemSleep
        isOn = IOPMAssertionCreateWithName(type as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                           "Stay Awake is on" as CFString, &assertion) == kIOReturnSuccess
        if !isOn { NSSound.beep() }
    }
    private func release() {
        if isOn { IOPMAssertionRelease(assertion) }
        isOn = false; assertion = 0
    }
    private func draw() {
        let text = isOn ? "Stay Awake: on" : "Stay Awake: off"
        let image = NSImage(systemSymbolName: isOn ? "cup.and.saucer.fill" : "cup.and.saucer", accessibilityDescription: text)
        image?.isTemplate = true
        item.button?.image = image
        item.button?.toolTip = text + ". Click to switch, right-click for options."
    }

    private func showMenu() {
        let m = NSMenu(); m.delegate = self
        func add(_ title: String, _ action: Selector, _ checked: Bool = false) {
            let i = m.addItem(withTitle: title, action: action, keyEquivalent: ""); i.target = self; i.state = checked ? .on : .off
        }
        add("Stay Awake", #selector(toggle), isOn)
        m.addItem(.separator())
        add("Keep Screen On Too", #selector(toggleScreen), screenToo)
        add("Open at Login", #selector(toggleLogin), SMAppService.mainApp.status == .enabled)
        m.addItem(.separator())
        add("Quit", #selector(quit))
        item.menu = m; item.button?.performClick(nil)
    }
    func menuDidClose(_ menu: NSMenu) { item.menu = nil }   // so a plain click toggles again
    @objc private func toggleScreen() { screenToo.toggle(); if isOn { release(); hold(); draw() } }
    @objc private func toggleLogin() {
        do { if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() } }
        catch { NSApp.activate(); NSAlert(error: error).runModal() }
    }
    @objc private func quit() { NSApp.terminate(nil) }

    private func test() {   // really clicks the button and asks macOS what is held
        func held() -> Bool {
            let p = Process(), out = Pipe(); p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset"); p.arguments = ["-g", "assertions"]; p.standardOutput = out
            try? p.run(); let s = String(decoding: out.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            return s.contains("pid \(getpid())(") && s.contains("Stay Awake is on")
        }
        print("start held:", held()); item.button?.performClick(nil); print("after click 1: on \(isOn), held \(held())")
        item.button?.performClick(nil); print("after click 2: on \(isOn), held \(held())"); fflush(stdout); NSApp.terminate(nil)
    }
}

let app = NSApplication.shared, delegate = StayAwake()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
