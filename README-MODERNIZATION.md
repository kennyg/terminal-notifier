# Terminal Notifier - Swift Modernization

This is a modernized version of the original [terminal-notifier](https://github.com/julienXX/terminal-notifier) project, rewritten in Swift using modern macOS APIs.

## 🚀 What's New in v3.0

### Major Changes
- **Complete Swift rewrite** using modern Swift Package Manager
- **UserNotifications framework** instead of deprecated NSUserNotification
- **No private APIs** - all functionality uses public APIs only
- **macOS 11+ support** with modern async/await patterns
- **Better error handling** and permission management
- **Maintained CLI compatibility** with original version

### Breaking Changes
- **Minimum macOS version**: Now requires macOS 11.0+
- **Permission required**: Users must explicitly allow notifications
- **No private API features**: Some advanced features removed for stability
- **Bundle structure**: Still requires app bundle but built differently

## 🛠 Building from Source

### Prerequisites
- Xcode 13.0+ or Swift 5.5+
- macOS 11.0+

### Build Instructions

1. **Clone the repository**:
   ```bash
   git clone https://github.com/kennyg/terminal-notifier.git
   cd terminal-notifier
   ```

2. **Build the app bundle**:
   ```bash
   ./Scripts/build-app.sh
   ```

3. **Use the built binary**:
   ```bash
   ./terminal-notifier.app/Contents/MacOS/terminal-notifier -m "Hello World!"
   ```

### Swift Package Manager

You can also use this as a Swift package:

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/kennyg/terminal-notifier.git", from: "3.0.0")
]
```

## 📱 Usage

### Basic notification
```bash
./terminal-notifier.app/Contents/MacOS/terminal-notifier -m "Deployment complete!"
```

### With title and subtitle
```bash
./terminal-notifier.app/Contents/MacOS/terminal-notifier \
  -t "Build Status" \
  --subtitle "Production Deploy" \
  -m "Successfully deployed version 2.1.0"
```

### With sound
```bash
./terminal-notifier.app/Contents/MacOS/terminal-notifier \
  -m "Process finished" \
  -s "default"
```

### Open URL when clicked
```bash
./terminal-notifier.app/Contents/MacOS/terminal-notifier \
  -m "Check the results" \
  -o "https://github.com/kennyg/terminal-notifier"
```

### Execute command when clicked
```bash
./terminal-notifier.app/Contents/MacOS/terminal-notifier \
  -m "Click to open Terminal" \
  -e "open -a Terminal"
```

## 🔧 Command Line Options

| Option | Description |
|--------|-------------|
| `-m, --message` | The notification message (required) |
| `-t, --title` | The notification title (default: "Terminal") |
| `--subtitle` | The notification subtitle |
| `-s, --sound` | Sound to play ("default" or sound name) |
| `-g, --group` | Group ID for notification management |
| `-a, --activate` | Bundle ID of app to activate on click |
| `--sender` | Bundle ID of app to use as sender |
| `--appIcon` | URL of image to use as app icon |
| `--contentImage` | URL of image to attach to notification |
| `-o, --open` | URL to open when notification is clicked |
| `-e, --execute` | Shell command to run when clicked |
| `-r, --remove` | Remove notifications with group ID |
| `-l, --list` | List notifications with group ID |
| `--help` | Show help information |
| `--version` | Show version information |

## 🔐 Permissions

The modern UserNotifications framework requires explicit permission from the user:

1. **First run**: The app will request notification permission
2. **If denied**: You'll see an error message
3. **To re-enable**: Go to System Preferences → Notifications → terminal-notifier

## 🔄 Migration from v2.0

Most command-line options remain the same, but note:

- **Minimum macOS**: Now requires macOS 11.0+
- **Permissions**: Users must approve notifications
- **Private APIs**: Features using private APIs have been removed
- **Bundle path**: Use the new app bundle structure

## 🏗 Architecture

The modernized version consists of:

- **TerminalNotifierCore**: Swift package with notification logic
- **terminal-notifier**: Command-line executable using ArgumentParser
- **App Bundle**: Required for UserNotifications framework
- **Swift Package Manager**: Modern build system

## 🤝 Contributing

1. Fork this repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project maintains the same MIT license as the original:

```
Copyright (C) 2012-2024 Eloy Durán, Julien Blanchard, Kenny G

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 🙏 Credits

- Original authors: Eloy Durán and Julien Blanchard
- Swift modernization: Kenny G
- Built with Swift ArgumentParser and UserNotifications framework