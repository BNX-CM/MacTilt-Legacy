#!/bin/bash
set -e
cd "$HOME"
[ -e mactilt-ventura ] && { echo "Remove or rename ~/mactilt-ventura first."; exit 1; }
git clone https://github.com/lqSky7/iphone-duo-macos-animation.git mactilt-ventura
cd mactilt-ventura
git checkout -q b4941a064197dd9b8aaf089efc4fe4e22ef1f5e0
python3 - <<'PY'
import pathlib, re

def sub(path, old, new, count=1):
    p = pathlib.Path(path)
    s = p.read_text()
    assert s.count(old) >= count, f"{path}: {old}"
    p.write_text(s.replace(old, new))

sub("build.sh", "apple-macos14.0", "apple-macos13.0", 2)
sub("Info.plist", "<string>14.0</string>", "<string>13.0</string>")
sub("Sources/LiquidGlassView.swift", "{ _, newValue in", "{ newValue in")
f = "Sources/ScreenCapture.swift"
sub(f, "if let _ = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config) {",
       "if CGDisplayCreateImage(content.displays[0].displayID) != nil {")
sub(f, "return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)",
       "return Self.legacyCapture(display.displayID)")
sub(f, "    private func freshShareableContent()", """    private static func legacyCapture(_ displayID: CGDirectDisplayID) -> CGImage? {
        let pid = ProcessInfo.processInfo.processIdentifier
        let info = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []
        var ids: [UnsafeRawPointer?] = info.compactMap { window in
            guard (window[kCGWindowOwnerPID as String] as? Int32) != pid,
                  let number = window[kCGWindowNumber as String] as? UInt32 else { return nil }
            return UnsafeRawPointer(bitPattern: UInt(number))
        }
        guard let array = CFArrayCreate(kCFAllocatorDefault, &ids, ids.count, nil) else { return nil }
        return CGImage(windowListFromArrayScreenBounds: CGDisplayBounds(displayID), windowArray: array, imageOption: .bestResolution)
    }

    private func freshShareableContent()""")
PY
bash build.sh
open /Applications/macTilt.app
