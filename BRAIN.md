# BRAIN.md - Architecture and Decisions

## Core Architecture

ZenDisp is a native Swift menu bar application for macOS 13+ (Ventura and newer).

* **Language and Frameworks:** Swift 5.9+ with AppKit, ScreenCaptureKit, QuartzCore, Metal, and IOKit.
* **Virtual Display Engine:** Invokes `CGVirtualDisplayDescriptor`, `CGVirtualDisplayMode`, and `CGVirtualDisplay` via Objective-C runtime reflection (`NSClassFromString`). Unique serial identifiers prevent WindowServer mode caching.
* **Stream Viewer (PiP):** Uses ScreenCaptureKit (`SCStream`) with 60 fps `kCVPixelFormatType_32BGRA` zero-copy `IOSurface` frames bound to `CALayer` for GPU-accelerated scaling.
* **Input Translation:** Mouse coordinate mapping and synthetic event taps forward cursor and keyboard interactions to the virtual display.
* **DDC and Dimming:** `IOAVService` over I2C on Apple Silicon for hardware VCP 0x10 luminance control, with gamma table fallback via `CGSetDisplayTransferByTable`.

## Key Technical Decisions

* Zero third-party dependencies to keep memory consumption under 30 MB.
* Strict modularity with each source file under 200 lines (target under 180 lines).
* Dual Menu Bar and Dock presence (LSUIElement = false) with custom AppIcon.icns compiled from vector SVG.
* Frosted glass vibrancy (NSVisualEffectView with hudWindow material) and card-based modular component architecture for Preferences UI.
* Menu Bar Controller: Dedicated MenuBarController builds interactive status menus showing live virtual displays, individual window teardown controls, and seamless HiDPI hot-reloading with geometry preservation.
* Control Center Menu Popover: Native NSPopover with dark blurred vibrancy hosts ActiveDisplayCards with inline power toggle switches, 1x/2x/3x scale pills, custom layout deletion, and hotkey badges.
* Custom Layout Snapshots: Dynamic layout capture serializes active virtual monitors, their DPI states, and exact window coordinates into persistent LayoutGroups.
* Multi-Density Scale Architecture: Supports 1x Standard (110 DPI), 2x Retina HiDPI (220 DPI), and 3x Ultra HiDPI (330 DPI) with proportional framebuffer backing stores and live in-place hot-reloading.
* Recursive Tiled Virtual Displays: High-performance tiling engine hosting multiple independent virtual displays within a single unified studio window. Supports vertical (`⌃⌥V`) and horizontal (`⌃⌥H`) recursive splits up to 3 levels deep.
* 120fps Mock Resize Guide (`TileResizeGuideView`): Interactive draggable divider handle triggers a lightweight mock preview overlay during dragging, eliminating video layer thrashing and committing exact resolutions on mouse release.
* Border Adjacency Topology: `TileTopologyManager` applies `CGConfigureDisplayOrigin` mathematics to ensure adjacent virtual displays sit flush with zero pixel gap or coordinate overlap for seamless cursor traversal.
* Single-Window Split Templates: Replaces legacy multi-window groups with unified `SplitTemplate` models (Dual 50:50, Main & Sidebar 70:30, Stacked) launchable with a single click.
* Ad-hoc or local trusted keychain certificate code signing and manual bundle structure via `scripts/build_app.sh` allowing direct CLI compilation without requiring Xcode GUI.
* Static Landing Architecture (`landing/`): Built with VanillaSSG on Vite 6. Ships zero hydration overhead, compact 1:1 square OpenGraph preview (256x256 PNG under 5KB), and full SEO schema ready for Cloudflare Pages edge hosting.
* Adaptive Theme Engine: Centralized `ThemeManager` controls dynamic semantic color tokens across all AppKit controls, cards, and windows. Supports automatic macOS system appearance matching as well as permanent manual overrides (Auto, Light, Dark) persisted in `UserDefaults`.
* Screen Recording Permission Guard: Dedicated `PermissionPromptController` checks `CGPreflightScreenCaptureAccess()` on launch and displays an interactive modal setup window with deep linking to macOS Privacy & Security. A fallback notice view in `StreamView` prevents silent black screens when permission is pending, and a warning banner card appears in the Control Center popover.
* Homebrew Tap Distribution Protocol: ZenDisp is distributed via the official tap repository (`/Users/samseen/DEV/samseen/homebrew-apps`) under `Casks/zendisp.rb`. When a new release is prepared, build the DMG, calculate its SHA-256 checksum, update `Casks/zendisp.rb` with the new version and checksum, and push to `SamSeenX/homebrew-apps`. This lets users install via `brew install SamSeenX/apps/zendisp` without macOS Gatekeeper quarantine issues.
