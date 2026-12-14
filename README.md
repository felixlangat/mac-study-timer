## Installation (macOS 15+)
1. Download `GlobalPillTimer.zip` from the [Releases](../../releases) page and unzip it.
2. Move `GlobalPillTimer.app` into your **Applications** folder.
3. Because this is an open-source build without a paid Apple Developer certificate, bypass macOS Gatekeeper on first launch using **either** method:
   - **System Settings:** Try opening the app once, click **Done**, then open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway**.
   - **Terminal:** Run:
     ```bash
     xattr -dr com.apple.quarantine /Applications/GlobalPillTimer.app
     ```
