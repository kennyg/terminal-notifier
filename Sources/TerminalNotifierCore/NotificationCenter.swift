import Foundation
import UserNotifications
import AppKit

public class NotificationCenter: NSObject {
    private let center = UNUserNotificationCenter.current()
    private var isAuthorized = false
    
    public override init() {
        super.init()
        center.delegate = self
    }
    
    public func requestPermission() async throws {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge, .provisional]
        let granted = try await center.requestAuthorization(options: options)
        isAuthorized = granted
        
        if !granted {
            throw NotificationError.permissionDenied
        }
    }
    
    public func checkPermission() async -> Bool {
        let settings = await center.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        return isAuthorized
    }
    
    public func sendNotification(
        title: String = "Terminal",
        subtitle: String? = nil,
        message: String,
        sound: String? = nil,
        groupID: String? = nil,
        bundleID: String? = nil,
        openURL: String? = nil,
        executeCommand: String? = nil,
        appIconURL: String? = nil,
        contentImageURL: String? = nil
    ) async throws {
        
        // Ensure we have permission
        if !isAuthorized {
            let hasPermission = await checkPermission()
            if !hasPermission {
                try await requestPermission()
            }
        }
        
        // Remove existing notification with same group ID if specified
        if let groupID = groupID {
            await removeNotifications(withGroupID: groupID)
        }
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = title
        if let subtitle = subtitle {
            content.subtitle = subtitle
        }
        content.body = message
        
        // Set sound
        if let sound = sound {
            if sound == "default" {
                content.sound = .default
            } else {
                content.sound = UNNotificationSound(named: UNNotificationSoundName(sound))
            }
        }
        
        // Add user info for handling clicks
        var userInfo: [String: Any] = [:]
        if let bundleID = bundleID {
            userInfo["bundleID"] = bundleID
        }
        if let openURL = openURL {
            userInfo["openURL"] = openURL
        }
        if let executeCommand = executeCommand {
            userInfo["executeCommand"] = executeCommand
        }
        if let groupID = groupID {
            userInfo["groupID"] = groupID
        }
        content.userInfo = userInfo
        
        // Handle images
        if let appIconURL = appIconURL {
            if let attachment = await createImageAttachment(from: appIconURL, identifier: "app-icon") {
                content.attachments = [attachment]
            }
        } else if let contentImageURL = contentImageURL {
            if let attachment = await createImageAttachment(from: contentImageURL, identifier: "content-image") {
                content.attachments = [attachment]
            }
        }
        
        // Create request
        let identifier = groupID ?? UUID().uuidString
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil // Immediate delivery
        )
        
        // Schedule notification
        try await center.add(request)
    }
    
    public func removeNotifications(withGroupID groupID: String) async {
        if groupID.uppercased() == "ALL" {
            center.removeAllDeliveredNotifications()
            center.removeAllPendingNotificationRequests()
        } else {
            center.removeDeliveredNotifications(withIdentifiers: [groupID])
            center.removePendingNotificationRequests(withIdentifiers: [groupID])
        }
    }
    
    public func listNotifications(withGroupID groupID: String? = nil) async -> [NotificationInfo] {
        let deliveredNotifications = await center.deliveredNotifications()
        
        let filtered = deliveredNotifications.filter { notification in
            guard let groupID = groupID else { return true }
            if groupID.uppercased() == "ALL" { return true }
            return notification.request.identifier == groupID
        }
        
        return filtered.map { notification in
            NotificationInfo(
                groupID: notification.request.identifier,
                title: notification.request.content.title,
                subtitle: notification.request.content.subtitle,
                message: notification.request.content.body,
                deliveredAt: notification.date
            )
        }
    }
    
    private func createImageAttachment(from urlString: String, identifier: String) async -> UNNotificationAttachment? {
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(identifier)
                .appendingPathExtension("png")
            
            try data.write(to: tempURL)
            return try UNNotificationAttachment(identifier: identifier, url: tempURL, options: nil)
        } catch {
            print("Failed to create image attachment: \(error)")
            return nil
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationCenter: @preconcurrency UNUserNotificationCenterDelegate {
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        Task {
            var success = true
            
            // Handle bundle ID activation
            if let bundleID = userInfo["bundleID"] as? String {
                success = success && activateApp(withBundleID: bundleID)
            }
            
            // Handle URL opening
            if let openURL = userInfo["openURL"] as? String,
               let url = URL(string: openURL) {
                success = success && NSWorkspace.shared.open(url)
            }
            
            // Handle command execution
            if let executeCommand = userInfo["executeCommand"] as? String {
                let commandSuccess = await executeShellCommand(executeCommand)
                success = success && commandSuccess
            }
            
            // Log the interaction
            print("User activated notification:")
            if let groupID = userInfo["groupID"] as? String {
                print(" group ID: \(groupID)")
            }
            print("    title: \(response.notification.request.content.title)")
            print(" subtitle: \(response.notification.request.content.subtitle)")
            print("  message: \(response.notification.request.content.body)")
            
            completionHandler()
            
            // Exit with appropriate status
            exit(success ? 0 : 1)
        }
    }
    
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Always present the notification
        completionHandler([.banner, .sound])
    }
    
    private func activateApp(withBundleID bundleID: String) -> Bool {
        guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first else {
            // Try to launch the app if it's not running using modern API
            guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
                return false
            }
            
            let configuration = NSWorkspace.OpenConfiguration()
            var success = false
            NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { _, error in
                success = error == nil
            }
            return success
        }
        
        return app.activate(options: [.activateIgnoringOtherApps])
    }
    
    private func executeShellCommand(_ command: String) async -> Bool {
        let process = Process()
        process.launchPath = "/bin/sh"
        process.arguments = ["-c", command]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        
        do {
            try process.run()
            process.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8), !output.isEmpty {
                print("Command output:\n\(output)")
            }
            
            return process.terminationStatus == 0
        } catch {
            print("Failed to execute command: \(error)")
            return false
        }
    }
}

public struct NotificationInfo {
    public let groupID: String
    public let title: String
    public let subtitle: String
    public let message: String
    public let deliveredAt: Date
}

public enum NotificationError: Error {
    case permissionDenied
    case invalidURL
    case notificationFailed
}