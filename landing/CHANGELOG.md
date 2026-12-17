# CHANGELOG.md

All notable updates and milestones for ZenDisp are documented here.

## [0.8.1] - 2026-12-17
### Fixed
* Access Permission LED Indicator: Added an always-visible glowing LED status card in the Control Center popover showing green Access Permission when granted and amber Access Permission with a Fix button when missing.
* System Settings Window Layering: Temporarily lowers always-on-top virtual screen windows to normal level when opening Privacy & Security settings, restoring floating level once ZenDisp regains focus with permission granted.
* Light Mode Window Appearance: Removed hardcoded dark appearance and hudWindow material overrides in Settings and Setup windows so Auto, Light, and Dark themes render accurately without tab truncation.

## [0.8.0] - 2026-11-30
### Added
* Adaptive System Light and Dark Mode Theming: Built a unified ThemeManager supporting automatic system appearance synchronization and manual Light or Dark mode overrides, persisting user preference in UserDefaults.
* Theme Selector in Settings: Added a segmented theme selector (Auto, Light, Dark) in the General Preferences tab with real-time dynamic styling across all windows, popovers, cards, and input fields.
* Screen Recording Permission Onboarding: Created a dedicated floating setup window (PermissionPromptController) triggered on first launch or when permission is missing, providing step-by-step guidance and deep linking directly to macOS Privacy & Security settings.
* In-Stream Permission Fallback Notice: Replaced the silent black screen caused by Apple ScreenCaptureKit security restrictions with an informative interactive notice and quick settings button in StreamView.
* Control Center Permission Banner Card: Added an alert banner card to the top of the menu bar popover when Screen Recording permission is missing, guiding users to grant access and restart ZenDisp.

## [0.7.0] - 2026-11-29
### Added
* Recursive Single-Window Tiled Virtual Displays: Split any active virtual monitor vertically (`⌃⌥V`) or horizontally (`⌃⌥H`) into independent virtual displays hosted within a single unified window.
* Draggable Tile Divider with Real-Time Mock Preview: Interactive draggable divider handle between split tiles featuring an ultra-smooth 120fps preview guide (`TileResizeGuideView`) with live percentage and resolution badges.
* Atomic Mode Commit on Divider Release: Dragging the divider smoothly previews custom split ratios (such as 70/30 for YouTube and Code Editor), and on mouse release commits native resolutions to macOS WindowServer with zero stream flicker.
* Flush Virtual Display Topology Alignment: Seamless cursor traversal across screen boundaries using native `CGConfigureDisplayOrigin` mathematics, eliminating display overlap and cursor escaping.
* Single-Window Split Screen Templates: Replaced legacy multi-window workspace groups with unified `SplitTemplate` models (Dual 50:50, Main & Sidebar 70:30, Stacked Horizontal) in both the popover menu and Settings.
* Non-Destructive In-Place DPI Scaling: Toggling 1x, 2x Retina, and 3x Ultra scales on tiled displays updates WindowServer modes in place without ejecting displays into standalone windows.
* Streamlined HUD Overlay: Added quick keybind reference for `⌃⎋` (Release Cursor), integrated top-right close button, 10-second automatic fade timeout, and corner-hover gesture to re-summon the HUD.
* Expanded Studio Canvas: Increased default studio workspace dimensions to 1152px wide for comfortable reading and natural mouse movement.
* Enhanced Landing Page Accessibility: Upgraded color contrast tokens for full WCAG AA compliance, underlined inline reference links, and corrected footer heading hierarchy to ensure a 100 accessibility score.
* Homebrew Cask and Gatekeeper Resolution Guide: Added official Homebrew Cask distribution (`brew install SamSeenX/apps/zendisp && xattr -cr /Applications/ZenDisp.app`) with automatic quarantine attribute removal for immediate opening.

## [0.6.3] - 2026-11-28
### Added
* Built native StreamHUDOverlayView providing a frosted glass instruction overlay anchored to the bottom-right corner of each virtual display stream window.
* Added live global cursor tracking via CGEvent location to detect when the mouse pointer leaves a virtual display's bounds.
* Implemented per-screen targeted cursor warp shortcuts (Control + Option + 1 for Screen 1, Control + Option + 2 for Screen 2, up to 9 displays).
* Added automatic full-screen HUD discovery banner with a smooth 8-second auto-fade timer.
* Added Escape (⎋) shortcut to instantly exit full-screen mode and Option + D to dismiss instruction overlays.
* Updated Preferences Navigation & Shortcuts documentation tab with all new warp and overlay keybindings.

## [0.6.1] - 2026-11-28
### Added
* Built high-performance, zero-hydration static landing page in `landing/` powered by VanillaSSG with Vite 6.
* Configured edge deployment architecture ready for Cloudflare Pages with canonical domain `https://zendisp.samseen.dev`.
* Structured comprehensive product marketing sections highlighting zero-copy ScreenCaptureKit streaming, 1x/2x/3x HiDPI scaling, Control Center popover, layout groups, and rescue shortcuts.
* Created compact 1:1 square OpenGraph preview card (256x256 PNG under 5KB) with Twitter summary card metadata compliant with strict social preview standards.
* Added 3 architectural documentation guides in `landing/content/items/` covering virtual display mechanics, custom aspect ratios, and keyboard shortcuts.
* Added direct DMG download button linking to official GitHub release binary `https://github.com/SamSeenX/ZenDisp/releases/latest/download/ZenDisp.dmg`.

## [0.6.0] - 2026-11-16
### Added
* Added Individual Displays section to the Control Center popover, listing all display presets with clean icon launch buttons.
* Standardized action buttons with sleek circular icons (play.circle.fill) and hover tooltips ('Launch') across both the popover and Preferences tabs.
* Integrated trash icon buttons with hover tooltips ('Delete' and 'Delete Layout') across all preset cards and layout group rows.
* Wrapped popover body inside an NSScrollView for smooth vertical scrolling across active monitors, individual presets, and multi-display layout groups.

## [0.5.9] - 2026-11-16
### Added
* Replaced legacy text menu with a modern macOS Control Center popover (NSPopover with vibrant NSVisualEffectView).
* Built interactive ActiveDisplayCard with inline power toggle switches, live resolution labels, and 1x/2x/3x scale pills.
* Added Delete / Remove options for custom saved layouts both inside the Control Center popover and in the Preferences Layouts tab.
* Fixed Release Cursor menu keybind to properly display and register Control + Escape (⌃⎋).
* Published official GitHub Release v0.5.8 with downloadable ZenDisp.dmg binary asset.

## [0.5.8] - 2026-11-16
### Added
* Implemented multi-density DPI scaling with 1x Standard, 2x Retina HiDPI, and 3x Ultra HiDPI modes.
* Interactive 1x/2x/3x scale switcher in the menu bar dropdown under each running virtual display with instant live hot-reloading.
* Added 3-way segmented control in Preferences display cards and custom resolution form for configuring default scale factors.
* Proportional framebuffer backing store generation in VirtualDisplayManager (1920x1080 at 1x, 3840x2160 at 2x, 5760x3240 at 3x) for super-sampling.

## [0.5.7] - 2026-11-16
### Added
* Built MenuBarController providing interactive menu bar controls with live status indicators for running virtual displays.
* Added per-display submenus in the status menu with instant HiDPI toggles (2x Retina vs 1x) and individual window close buttons.
* Implemented live hot-reloading for running virtual displays, seamlessly recreating the display in the new DPI mode while preserving exact window positions.
* Added "Save Current Layout as Preset..." menu option with native modal naming dialog, snapshotting active displays and custom window coordinates into reusable layout groups.
* True 2x Retina backing store mode generation in VirtualDisplayManager for razor-sharp HiDPI text and UI rendering.
* Completely purged legacy tag metadata from git history and pushed clean annotated tags to origin.

## [0.5.6] - 2026-11-16
### Fixed
* Elevated SettingsWindowController window level above floating PiP stream windows (floatingWindow + 1) with orderFrontRegardless so Preferences and reference panels always appear in front of virtual displays.

## [0.5.5] - 2026-11-16
### Added
* Implemented individual HiDPI toggle for every display preset and custom resolution form, allowing independent switching between Retina 2x and 1x Standard DPI.
* Built automated DMG packaging pipeline in scripts/create_dmg.sh with /Applications symlink for 1-click drag-and-drop installation.
* Redesigned README.md as a consumer-facing product showcase with feature breakdowns, shortcuts cheat sheet, and precompiled DMG download links.

### Fixed
* Fixed background virtual display leak by adopting takeRetainedValue() on CoreGraphics Objective-C +alloc calls, ensuring displays automatically terminate from WindowServer and BetterDisplay immediately upon closing their PiP stream window.

## [0.5.4] - 2026-11-16
### Added
* Built WindowStateManager providing automatic window frame persistence for individual display presets and multi-screen layout group slots.
* StreamWindowController restores exact saved position, scale, and aspect ratio on spawn, and continuously persists window movements and live resizing.
* Added off-screen safety validation against NSScreen.screens to ensure windows never restore outside visible display bounds.
* Integrated cache clearing into panic reset (⌥⌘⌃R) so an emergency reset completely restores clean default auto-tiled layout geometry.

## [0.5.3] - 2026-11-16
### Fixed
* Fixed Light Mode theme inversion by enforcing darkAqua appearance on SettingsWindow so buttons, segmented tabs, and text fields always render with high contrast.
* Resolved inverted custom resolution form layout by wrapping the card container in a flipped NSView subclass.
* Fixed build script self-termination bug by using exact binary process targeting (pkill -x).

### Added
* Configured new default layout groups: Side-by-Side Dual Workstation (1:1 equal 1080p split) and Developer Coding Suite (3:2 coding IDE screen + 9:16 narrow tall vertical screen).
* Added 1920x1280 (Coding 3:2) and 1080x1920 (Tall Portrait 9:16) default display presets with dynamic aspect ratio labels.
* Upgraded StreamWindowController to calculate true aspect ratios (supporting portrait and 3:2) and automatically tile multi-screen windows side-by-side.

## [0.5.2] - 2026-11-16
### Fixed
* Converted PresetRowCard and custom container from NSBox to layer-backed NSView with flipped coordinates (isFlipped = true), completely removing AppKit NSBox bezel clipping.
* Re-architected typography contrast: pure white bold titles (#ffffff), silver subtitle tags (#d8d8d8), and vibrant electric-cyan headers (#70c4ff).
* Added rich dark backing layer (NSColor(red: 0.08, green: 0.10, blue: 0.14, alpha: 0.88)) behind window shell to eliminate desktop wallpaper bleed-through while preserving border frosted glass vibrancy.
* Standardized 64 pt card heights with generous 22 to 24 pt label frames, preventing font ascender truncation.

## [0.5.1] - 2026-11-16
### Fixed
* Resolved vertical text and button clipping inside PresetRowCard by expanding card height to 60 pt and rebalancing label coordinates.
* Expanded action button widths (Spawn 95 pt, Remove 98 pt) to prevent label truncation to "Remo...".
* Fixed clipping of "ADD CUSTOM RESOLUTION" container header by expanding box height to 140 pt with generous top margins.
* Suppressed unwanted green focus ring on segmented tab switcher by configuring focusRingType to none.

## [0.5.0] - 2026-11-16
### Added
* Compiled multi-resolution AppIcon.icns from vector SVG and integrated into application bundle.
* Configured Info.plist with CFBundleIconFile and enabled Dock presence (LSUIElement = false) so ZenDisp displays in the macOS Dock and application switcher.
* Implemented applicationShouldHandleReopen in AppDelegate to show Preferences upon clicking the Dock icon.
* Redesigned Preferences window using frosted glass vibrancy (NSVisualEffectView), custom segmented header, and dark translucent cards.
* Extracted PresetRowCard into a dedicated component with SF Symbol glyphs, specs pill tags, and styled action buttons.
* Styled Layouts and Navigation tabs with card containers, SF Symbols, and monospaced keycap badges.
* Maintained strict code modularity with all Swift files under 160 lines.

## [0.4.1] - 2026-11-16
### Added
* Built scrollable screen configurations list in DisplaysTabView with individual Spawn and Remove buttons.
* Added inline Add Custom Configuration form with custom Width, Height, and Name fields.
* Proactively modularized preferences into DisplaysTabView, LayoutsTabView, and NavigationTabView to keep all files under 170 lines.

## [0.4.0] - 2026-11-16
### Added
* Upgraded to Multi-Display architecture supporting multiple simultaneous virtual displays.
* Automatic PiP Stream Window creation for every newly spawned virtual monitor.
* Added PresetManager with custom resolution storage and one-click Layout Groups.
* Built tabbed Preferences window with Virtual Displays, Layout Groups, and Navigation controls.
* Created minimalist vector AppIcon.svg with dual nested displays in cyan and violet gradients.

## [0.3.2] - 2026-11-16
### Fixed
* Changed cursor release hotkey to Control + Escape (⌃⎋) to prevent conflicts with macOS Accessibility Spoken Content.
* Silenced startup Accessibility permission dialogs by removing forced prompts from applicationDidFinishLaunching.
* Added native SettingsWindowController for viewing shortcuts, navigation instructions, and privacy controls.

## [0.3.1] - 2026-11-16
### Fixed
* Generated and trusted local code signing certificate ZenDisp Local in login keychain to ensure macOS TCC permanently persists Screen Recording permissions across relaunches.
* Removed tccutil reset command from build script to prevent wiping user permissions during installs.
* Added NSEvent addLocalMonitorForEvents in AppDelegate to capture Option + Escape hotkey when the full-screen Stream Viewer is focused.
* Made releaseToHost in CursorRouter unconditional to guarantee mouse returns to primary display center.

## [0.3.0] - 2026-11-16
### Added
* Replaced synthetic event simulation with CursorRouter snap-to-virtual cursor teleportation.
* Added automatic cursor release to host display on three-finger Space swipe via NSWorkspace activeSpaceDidChangeNotification.
* Added manual cursor release hotkey (Option + Escape or Command + Escape) to jump cursor back to the host display instantly.
* Added Release Cursor to Main Screen menu item in status menu.

## [0.2.2] - 2026-11-14
### Fixed
* Fixed TCC permission loop by binding ad-hoc code signature directly to designated requirement identifier "com.samseen.ZenDisp".
* Added NSScreenCaptureUsageDescription to Info.plist.
* Updated build pipeline to install directly into /Applications/ZenDisp.app and strip Gatekeeper quarantine attributes (xattr -cr) to eliminate App Translocation.

## [0.2.1] - 2026-11-14
### Fixed
* Added preflight checks (CGPreflightScreenCaptureAccess and AXIsProcessTrusted) to prevent repetitive authorization prompts on launch once granted.
* Applied stable bundle identifier (com.samseen.ZenDisp) during ad-hoc codesigning to preserve macOS TCC permissions across builds.
* Refactored menu creation in AppDelegate to keep source files under 150 lines.

## [0.2.0] - 2026-11-14
### Added
* Enabled live mouse cursor capture on the PiP stream via ScreenCaptureKit.
* Implemented direct mouse click and drag forwarding in InputForwarder, translating local window coordinates to the virtual display global coordinate space.
* Added support for left click, right click, dragging, and scroll wheel directly inside the PiP stream window.

## [0.1.1] - 2026-11-14
### Fixed
* Replaced Swift protocol casting with native Key-Value Coding and direct C function pointers to resolve SIGABRT abort during virtual display instantiation.
* Added explicit macOS system authorization triggers for Screen Recording (CGRequestScreenCaptureAccess) and Accessibility (AXIsProcessTrustedWithOptions) on launch.

## [0.1.0] - 2026-11-14
### Added
* Dynamic CGVirtualDisplay engine supporting 1600x900, 1080p, and 1440p presets.
* ScreenCaptureKit stream receiver using zero-copy IOSurface frames.
* Picture-in-Picture floating window with GPU aspect-fit downscaling and full-screen toggle.
* NSStatusBar menu bar interface with dynamic state display and hotkey triggers.
* Emergency panic reset hotkey (Option + Command + Control + R) for teardown and ColorSync restore.
* Build script with ad-hoc signing producing standalone ZenDisp.app bundle.
