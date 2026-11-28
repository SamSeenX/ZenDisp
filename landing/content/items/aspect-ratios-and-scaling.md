---
id: aspect-ratios-and-scaling
title: Custom Aspect Ratios and Multi Density HiDPI Scaling
tagline: Super sampling at 1x, 2x Retina, and 3x Ultra HiDPI across 16:9, 16:10, 3:2, and 9:16.
description: Learn how ZenDisp provides crystal sharp text rendering with 1x Standard, 2x Retina, and 3x Ultra HiDPI scaling modes.
category: Display Engineering
publishedDate: 2026-11-28
---

Screen real estate is only useful when text and interface elements remain razor sharp. ZenDisp delivers precision resolution scaling for any productivity workflow.

## Density Modes Explained

ZenDisp supports three distinct framebuffer density profiles:

* **1x Standard (110 DPI)**: Optimal for compact setups, lightweight mirroring, and minimal GPU memory usage.
* **2x Retina HiDPI (220 DPI)**: The macOS standard for crisp typography, retina rendering, and clean UI elements. Backing stores are rendered at double resolution (for example 3840x2160 for a 1080p target).
* **3x Ultra HiDPI (330 DPI)**: Extreme super sampling mode designed for ultra dense text work, code inspection, and 4K or 5K display emulation.

```
+------------------------------------------------------+
| 1x Standard  : 1920 x 1080 Backing Store (110 DPI)  |
| 2x Retina    : 3840 x 2160 Backing Store (220 DPI)  |
| 3x Ultra     : 5760 x 3240 Backing Store (330 DPI)  |
+------------------------------------------------------+
```

## Tailored Aspect Ratios

ZenDisp includes presets tailored for developer, designer, and content creator workflows:

* **16:9 Modern Widescreen**: 1920x1080 and 2560x1440 for standard media and app testing.
* **16:10 Productivity**: 1920x1200 and 2560x1600 matching MacBook Pro native screen proportions.
* **3:2 Developer Suite**: 2160x1440 offering extra vertical lines for IDEs and code navigation.
* **9:16 Tall Mobile Portrait**: 1080x1920 for mobile app emulation, responsive testing, and documentation reading.
