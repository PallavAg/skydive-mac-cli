// A local demo with invented train services. No network or external data.
import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let window = NSWindow(
  contentRect: NSRect(x: 0, y: 0, width: 630, height: 306), styleMask: [.borderless],
  backing: .buffered, defer: false)
window.level = .floating
window.title = "Departures"
window.center()
window.backgroundColor = .clear
window.isOpaque = false
window.isMovableByWindowBackground = true
window.hasShadow = true
let view = window.contentView!
view.wantsLayer = true
view.layer?.cornerRadius = 19
view.layer?.backgroundColor = NSColor(srgbRed: 0.065, green: 0.092, blue: 0.14, alpha: 1).cgColor
let blue = NSColor(srgbRed: 0.45, green: 0.85, blue: 0.96, alpha: 1)
let muted = NSColor(srgbRed: 0.65, green: 0.72, blue: 0.81, alpha: 1)
func label(
  _ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: NSColor,
  _ weight: NSFont.Weight = .regular, _ mono: Bool = false
) {
  let field = NSTextField(labelWithString: s)
  field.textColor = color
  field.font =
    mono
    ? .monospacedSystemFont(ofSize: size, weight: weight)
    : .systemFont(ofSize: size, weight: weight)
  field.sizeToFit()
  field.setFrameOrigin(NSPoint(x: x, y: 306 - y - field.frame.height / 2))
  view.addSubview(field)
}
let icon = NSImageView(frame: NSRect(x: 27, y: 254, width: 27, height: 28))
icon.image = NSImage(systemSymbolName: "tram.fill", accessibilityDescription: "Train")
icon.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 21, weight: .medium)
icon.contentTintColor = blue
view.addSubview(icon)
label("Departures", 62, 37, 24, .white, .semibold)
label("SAMPLE STATION", 479, 37, 13, muted, .medium, true)
let columns: [CGFloat] = [27, 147, 346, 502]
for (i, s) in ["TIME", "DESTINATION", "SERVICE", "PLATFORM"].enumerated() {
  label(s, columns[i], 87, 13, muted, .medium, true)
}
for (i, row) in [
  ["08:52", "Bayside", "Express", "05"], ["09:03", "Oak Park", "Local", "02"],
  ["09:16", "Harbor Point", "Express", "07"], ["09:40", "Bayside", "Express", "04"],
].enumerated() {
  let y = 132 + CGFloat(i) * 45
  let line = NSBox(frame: NSRect(x: 28, y: 306 - y + 22, width: 574, height: 1))
  line.boxType = .custom
  line.borderWidth = 0
  line.fillColor = NSColor.white.withAlphaComponent(0.13)
  view.addSubview(line)
  for (j, s) in row.enumerated() {
    label(
      s, columns[j] + (j == 3 ? 32 : 0), y, j == 0 ? 19 : 17, j == 0 ? blue : .white,
      j == 1 ? .medium : .regular, j == 0 || j == 3)
  }
}
window.orderFrontRegardless()
print(window.windowNumber)
fflush(stdout)
DispatchQueue.main.asyncAfter(deadline: .now() + 60) { exit(0) }
app.run()
