# Store screenshots

Each store requires screenshots. Capture them from the running app, then drop
the PNG/JPEG files here (or straight into the store console / fastlane).

## Capture

```bash
# Web (any window size) — quickest for placeholder shots:
flutter run -d chrome

# Real device frames:
flutter run -d <deviceId>     # then use the OS screenshot tool
```

Good screens to show: the **home / program card**, a **flash** in progress,
the **"which vehicle?"** step, the **radial "where was the sign?"** step, the
**results** screen, and the **progress chart**.

## Required sizes (as of 2026 — verify in each console)

### Google Play
- Phone: min 2, up to 8. 16:9 or 9:16, each side 320–3840 px.
- (Optional) 7" and 10" tablet screenshots.
- Feature graphic: **1024 × 500** PNG/JPEG (required).
- App icon: 512 × 512 (generated from our launcher icon).

### Apple App Store (required sizes depend on device support)
- iPhone 6.9" (e.g. 1320 × 2868) — required.
- iPhone 6.5" (1242 × 2688) — commonly required.
- iPad 13" (2064 × 2752) — required if you ship iPad.
- 3–10 screenshots per size.

### Microsoft Store
- At least 1 screenshot, **1366 × 768** or larger. Up to 10.

### Linux (Snap Store / Flathub)
- 1–5 screenshots, referenced from the AppStream metainfo `<screenshots>` block
  (add these once hosted).

## Tip
The app is fully responsive, so a single browser session resized to each target
aspect ratio can produce all the raw images if you don't have every device.
