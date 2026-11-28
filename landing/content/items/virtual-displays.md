---
id: virtual-displays
title: macOS Virtual Displays with Zero Copy Streaming
tagline: How ZenDisp leverages QuartzCore and ScreenCaptureKit for 60fps streaming.
description: Discover how ZenDisp renders zero latency virtual displays on Apple Silicon and Intel Macs with zero copy IOSurface pipelines.
category: Core Architecture
publishedDate: 2026-11-28
---

ZenDisp brings true native virtual displays to macOS without requiring physical dummy dongles or cumbersome external kernel extensions.

## Why Native Virtual Displays Matter

Traditional virtual monitor utilities often inject third-party display drivers or emulate network displays. This causes visual stutter, noticeable input latency, and high CPU usage.

ZenDisp adopts a lightweight approach built directly on Apple frameworks:

1. **Native CGVirtualDisplay API**: Creates system recognized virtual displays directly in macOS Display Settings.
2. **ScreenCaptureKit Pipeline**: Captures display frames with ultra low overhead.
3. **Zero Copy IOSurface**: Frame buffers stream straight into GPU memory using QuartzCore CALayers without intermediate CPU buffer copies.
4. **Hardware Synchronized 60fps**: Smooth rendering matching your primary display refresh rate.

```swift
// Direct virtual display descriptor initialization
let desc = CGVirtualDisplayDescriptor()
desc.name = "ZenDisp 1920x1080 (16:9)"
desc.maxPixelsWide = 1920
desc.maxPixelsHigh = 1080
```

## Picture in Picture Floating Preview

Every spawned display can be mirrored or viewed inside a floating Picture in Picture stream window. You can keep secondary apps, logs, terminal sessions, or reference documentation visible in a compact corner on your primary desktop.
