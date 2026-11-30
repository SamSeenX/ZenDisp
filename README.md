# ZenDisp

<p align="center">
  <img src="Resources/AppIcon.svg" width="128" height="128" alt="ZenDisp Logo" />
</p>

<p align="center">
  <b>High-Performance Virtual Displays and Picture-in-Picture Studio for macOS</b><br />
  Create custom virtual screens, tile multi-monitor coding layouts, and stream with zero-latency GPU acceleration.
</p>

<p align="center">
  <a href="https://github.com/SamSeenX/ZenDisp/releases/latest"><b>Download ZenDisp.dmg (Latest Release)</b></a>
</p>

---

## Highlights

* **Instant Virtual Monitors:** Spawn custom virtual screens up to 4K with customized aspect ratios and refresh rates.
* **Per-Display HiDPI Control:** Toggle between crisp 2x Retina rendering and native 1x Standard DPI independently for each monitor.
* **Zero-Copy GPU Streaming:** Smooth 60 FPS Picture-in-Picture windows powered by ScreenCaptureKit and zero-copy IOSurface CALayer rendering.
* **Developer Coding Suite:** Preconfigured multi-screen arrangements including a 3:2 coding canvas paired with a 9:16 narrow tall vertical screen for documentation and continuous terminal logs.
* **Fluid Cursor Teleportation:** Click inside any floating PiP window to snap your hardware mouse directly onto that virtual display. A simple three-finger swipe between Spaces releases your cursor back to your primary screen automatically.
* **Persistent Window Geometry:** Remembers your exact window placement and resize scaling across sessions, returning automatically to your preferred arrangement.
* **Auto-Disconnect Lifecycle:** Virtual displays automatically disconnect and terminate from macOS WindowServer the moment you close their floating PiP stream window.
* **Pure Native Swift:** Zero third-party dependencies, under 30 MB memory footprint, and fully optimized for Apple Silicon and modern macOS.

---

## Download and Installation

### Option 1: Homebrew (Recommended)

Install directly via the official SamSeen tap in one command (automatically clears macOS quarantine attributes):

```bash
brew install SamSeenX/apps/zendisp && xattr -cr /Applications/ZenDisp.app
```

To update in the future:

```bash
brew upgrade zendisp
```

---

### Option 2: Manual DMG Download

1. Download **[Latest ZenDisp.dmg](https://github.com/SamSeenX/ZenDisp/releases/latest)**.
2. Open `ZenDisp.dmg` and drag **ZenDisp.app** into your **Applications** folder.
3. Launch ZenDisp from Applications or Spotlight (`⌘Space`).

#### Resolving macOS Gatekeeper ("Apple could not verify...")

Because ZenDisp is a free open-source tool built with ad-hoc signing rather than an annual $99 Apple Developer subscription, macOS Sequoia and Sonoma will flag browser downloads on first launch:

1. Open **System Settings** on your Mac.
2. Navigate to **Privacy & Security** and scroll down to the **Security** section.
3. You will see: *"ZenDisp was blocked from use because it is not from an identified developer."*
4. Click **Open Anyway**, authenticate with Touch ID or your Mac password, and launch the app.

Alternatively, remove the quarantine flag instantly in Terminal:

```bash
xattr -cr /Applications/ZenDisp.app
```

---

### Permissions Setup
On initial launch, macOS will request:
* **Screen Recording:** Required by Apple ScreenCaptureKit to stream virtual displays into floating PiP windows.

---

## Keyboard Shortcuts

| Shortcut | Action | Description |
| :--- | :--- | :--- |
| `⌃ ⎋` (Control + Escape) | **Release Cursor** | Instantly teleports your pointer back to your primary screen center |
| `⌥ ⌘ ⌃ R` | **Panic Reset** | Emergency reset that releases stuck input and restores default window tiling |
| Three-Finger Swipe | **Auto-Release** | Swiping between macOS Spaces frees the cursor automatically |
| Click in PiP | **Snap to Display** | Snaps hardware mouse directly to that virtual monitor coordinate space |

---

## Multi-Screen Layout Groups

ZenDisp includes curated multi-screen layouts that launch with a single click:

* **Side-by-Side Dual Workstation (1:1):** Spawns two equal 1080p widescreen monitors tiled side-by-side.
* **Developer Coding Suite:** Opens a 3:2 coding IDE display on the left and a 9:16 vertical portrait screen on the right for full-page code review and terminal streaming.

---

## Building from Source (Optional)

ZenDisp compiles entirely with standard macOS command-line tools without requiring the full Xcode IDE:

```bash
git clone https://github.com/SamSeenX/ZenDisp.git
cd ZenDisp
./scripts/build_app.sh
```

To build a distributable `.dmg`:

```bash
./scripts/create_dmg.sh
```

---

## System Requirements

* macOS 13.0 (Ventura) or later
* Apple Silicon (M1/M2/M3/M4) or Intel Mac

---

## License

MIT License. Designed and maintained by SamSeenX.
