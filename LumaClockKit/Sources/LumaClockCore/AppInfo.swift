import Foundation

public enum AppInfo {
    public static let displayName = "LumaClock"
    public static let bundleIdentifier = "com.lumaclock.app"
    /// App Group shared by the app, its widgets and its Live Activity.
    public static let appGroupID = "group.com.lumaclock.app"
    public static let fallbackVersion = "1.0.0"

    public static var version: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? fallbackVersion
    }

    public static var build: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "1"
    }
}
