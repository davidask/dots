import Foundation

// Runs sync-appearance whenever the macOS appearance changes. The theme-changed notification
// does not always arrive, so a poll of the appearance setting backs it up; both sync only when
// the appearance differs from the last one synced.
func currentAppearance() -> String {
    CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
    let style = CFPreferencesCopyAppValue("AppleInterfaceStyle" as CFString, kCFPreferencesAnyApplication) as? String
    return style == "Dark" ? "dark" : "light"
}

var synced = ""

func syncIfChanged() {
    let appearance = currentAppearance()
    guard appearance != synced else { return }
    synced = appearance
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["zsh", "-c", "/Users/davidask/.dotfiles/bin/sync-appearance"]
    try? process.run()
}

DistributedNotificationCenter.default().addObserver(
    forName: Notification.Name("AppleInterfaceThemeChangedNotification"),
    object: nil,
    queue: nil
) { _ in
    // The notification can arrive before AppleInterfaceStyle is written.
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { syncIfChanged() }
}

Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in syncIfChanged() }
syncIfChanged()

RunLoop.main.run()
