import Foundation
import ArgumentParser
import TerminalNotifierCore

@main
struct TerminalNotifierCLI: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "terminal-notifier",
        abstract: "Send User Notifications on macOS from the command-line.",
        version: "3.0.0"
    )
    
    @Option(name: .shortAndLong, help: "The notification message.")
    var message: String?
    
    @Option(name: .shortAndLong, help: "The notification title. Defaults to 'Terminal'.")
    var title: String = "Terminal"
    
    @Option(name: [.customLong("subtitle")], help: "The notification subtitle.")
    var subtitle: String?
    
    @Option(name: .shortAndLong, help: "The name of a sound to play. Use 'default' for the default notification sound.")
    var sound: String?
    
    @Option(name: .shortAndLong, help: "A string which identifies the group the notifications belong to. Old notifications with the same ID will be removed.")
    var group: String?
    
    @Option(name: .shortAndLong, help: "The bundle identifier of the application to activate when the user clicks the notification.")
    var activate: String?
    
    @Option(name: [.customLong("sender")], help: "The bundle identifier of the application that should be shown as the sender.")
    var sender: String?
    
    @Option(name: .long, help: "The URL of an image to display instead of the application icon.")
    var appIcon: String?
    
    @Option(name: .long, help: "The URL of an image to display attached to the notification.")
    var contentImage: String?
    
    @Option(name: .shortAndLong, help: "The URL of a resource to open when the user clicks the notification.")
    var open: String?
    
    @Option(name: .shortAndLong, help: "A shell command to perform when the user clicks the notification.")
    var execute: String?
    
    @Option(name: .shortAndLong, help: "Remove a previous notification with the specified 'group' ID. Use 'ALL' to remove all notifications.")
    var remove: String?
    
    @Option(name: .shortAndLong, help: "List details about the specified 'group' ID. Use 'ALL' to list all notifications.")
    var list: String?
    
    @Flag(name: .long, help: "Display this help information.")
    var help = false
    
    @Flag(name: .long, help: "Display version information.")
    var version = false
    
    mutating func run() async throws {
        // Handle version flag
        if version {
            print("terminal-notifier 3.0.0 (Modern Swift version)")
            return
        }
        
        let notificationCenter = TerminalNotifierCore.NotificationCenter()
        
        // Handle list command
        if let listID = list {
            let notifications = await notificationCenter.listNotifications(
                withGroupID: listID.uppercased() == "ALL" ? nil : listID
            )
            
            if notifications.isEmpty {
                print("No notifications found.")
            } else {
                print("GroupID\tTitle\tSubtitle\tMessage\tDelivered At")
                for notification in notifications {
                    print("\(notification.groupID)\t\(notification.title)\t\(notification.subtitle)\t\(notification.message)\t\(notification.deliveredAt)")
                }
            }
            return
        }
        
        // Handle remove command
        if let removeID = remove {
            await notificationCenter.removeNotifications(withGroupID: removeID)
            print("Removed notifications with group ID: \(removeID)")
            
            // If no message specified after remove, exit
            if message == nil && !hasStdinData() {
                return
            }
        }
        
        // Get message from stdin if not provided and available
        var finalMessage = message
        if finalMessage == nil && hasStdinData() {
            finalMessage = readStdinData()
        }
        
        // Require message for notification
        guard let notificationMessage = finalMessage else {
            print("Error: No message provided. Use -m/--message or pipe data to terminal-notifier.")
            throw ExitCode.failure
        }
        
        // Validate URLs
        if let openURL = open {
            guard isValidURL(openURL) else {
                print("Error: '\(openURL)' is not a valid URL.")
                throw ExitCode.failure
            }
        }
        
        do {
            // Send notification
            try await notificationCenter.sendNotification(
                title: title,
                subtitle: subtitle,
                message: notificationMessage,
                sound: sound,
                groupID: group,
                bundleID: activate,
                openURL: open,
                executeCommand: execute,
                appIconURL: appIcon,
                contentImageURL: contentImage
            )
            
            // Keep the app running briefly to ensure notification is delivered
            try await Task.sleep(nanoseconds: 500_000_000) // 500ms
            
        } catch NotificationError.permissionDenied {
            print("Error: Notification permission denied. Please allow notifications in System Preferences.")
            throw ExitCode.failure
        } catch {
            print("Error: Failed to send notification - \(error)")
            throw ExitCode.failure
        }
    }
    
    private func hasStdinData() -> Bool {
        return !isatty(STDIN_FILENO)
    }
    
    private func readStdinData() -> String? {
        let data = FileHandle.standardInput.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func isValidURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }
        
        // Allow file URLs
        if url.isFileURL { return true }
        
        // Require scheme and host for web URLs
        return url.scheme != nil && url.host != nil
    }
}

// C function binding for isatty
private func isatty(_ fd: Int32) -> Bool {
    return Darwin.isatty(fd) == 1
}