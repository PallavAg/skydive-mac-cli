import AppKit
import ApplicationServices
import Carbon.HIToolbox

// MARK: - Command line

let version = "1.0.0"
let help = """
  skydive-mac-cli  ·  Send a desktop task to Skydive and print the answer

    skydive-mac-cli setup          Install the agent skill and prepare Skydive
    skydive-mac-cli setup --project  Install only in the current project
    skydive-mac-cli [options] "task"
    skydive-mac-cli [options] -    Read the task from stdin
    skydive-mac-cli --demo         Solve a fresh on-screen problem
    skydive-mac-cli --setup        Request permissions and start Skydive
    skydive-mac-cli --check        Check readiness without sending a task

    --no-launch         Require a running Skydive and suppress permission requests
    --panel             Keep a small reply panel visible instead of using a shortcut
    --timeout SECONDS   Response deadline (default 90, or SKY_TIMEOUT)
    --json              Emit one JSON object, including on failure
    --timing            Print milestone times to stderr
    --quiet             Suppress interactive progress
    --version           Print the version
    -h, --help          Show this help

    skydive-mac-cli "Which tab is selected in Safari?"
    skydive-mac-cli --json --timeout 120 "Find the first train from Boston to Providence tomorrow"

  Run one trusted task at a time on an unlocked Mac with macOS 26+.
  The CLI starts Skydive through ChatGPT when needed.
  Requires Accessibility. Skydive can see and control your real desktop.
  The CLI temporarily reserves Control-Option-Command-J to open a reply field.
  If unavailable, it uses --panel. Press Ctrl-C to cancel. Voice may start
  briefly when opening Skydive. Keep the keyboard free while it works.
  """

func now() -> Double { ProcessInfo.processInfo.systemUptime }
func pauseFor(_ seconds: Double) { RunLoop.current.run(until: Date(timeIntervalSinceNow: seconds)) }
func stderrWrite(_ text: String) { FileHandle.standardError.write(Data(text.utf8)) }

struct Failure: Error {
  let message: String
  let code: Int32
  let kind: String
  init(_ message: String, _ code: Int32 = 1, _ kind: String? = nil) {
    self.kind =
      kind
      ?? ([
        64: "usage", 69: "app_unavailable", 75: "busy", 77: "permission", 130: "cancelled",
        2: "unconfirmed", 3: "demo_failed", 4: "blocked",
      ][code] ?? "local_error")
    self.message = message
    self.code = code
  }
}

struct Options {
  var setup = false, noLaunch = false, install = false, project = false
  var demo = false, check = false, panel = false, timing = false, quiet = false, json = false
  var task = ""
  let timeout: Double
  init(_ args: [String]) throws {
    var seconds = ProcessInfo.processInfo.environment["SKY_TIMEOUT"] ?? "90"
    var positional = [String]()
    var flags = true
    var it = args.makeIterator()
    while let arg = it.next() {
      if !flags {
        positional.append(arg)
        continue
      }
      switch arg {
      case "--": flags = false
      case "--panel": panel = true
      case "--json": json = true
      case "--check": check = true
      case "--timing": timing = true
      case "--quiet": quiet = true
      case "setup":
        install = true
        setup = true
      case "--project": project = true
      case "--setup": setup = true
      case "--no-launch": noLaunch = true
      case "--demo": demo = true
      case "--timeout":
        guard let next = it.next() else { throw Failure("Expected seconds after --timeout.", 64) }
        seconds = next
      default:
        if arg.hasPrefix("-") && arg != "-" {
          throw Failure("Unknown option. See skydive-mac-cli --help.", 64)
        }
        positional.append(arg)
      }
    }
    guard let n = Double(seconds), n.isFinite, n > 0 else {
      throw Failure("Timeout must be a positive number.", 64)
    }
    timeout = n
    let modes = [check, demo, setup].filter { $0 }.count
    guard !project || install, !(setup && noLaunch), positional.count + modes == 1 else {
      throw Failure(
        "Provide one quoted task, - for stdin, --demo, --setup or --check. See skydive-mac-cli --help.",
        64)
    }
    if check || setup || demo { return }
    if positional[0] == "-" {
      var data = Data()
      while data.count <= 65536 {
        guard let part = try FileHandle.standardInput.read(upToCount: 65537 - data.count),
          !part.isEmpty
        else { break }
        data.append(part)
      }
      guard data.count <= 65536, let text = String(data: data, encoding: .utf8) else {
        throw Failure("Expected UTF-8 input up to 64 KiB.", 64)
      }
      task = text
    } else {
      task = positional[0]
    }
    task = task.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !task.isEmpty, task.utf8.count <= 65536 else {
      throw Failure("Task must be nonempty and at most 64 KiB.", 64)
    }
    // Never turn a line of user input into a separate Return event.
    task = task.components(separatedBy: .newlines).joined(separator: " ").replacingOccurrences(
      of: "\t", with: " ")
    guard task.rangeOfCharacter(from: .controlCharacters) == nil else {
      throw Failure("Unsupported control character in task.", 64)
    }
  }
}

// Terminal output never interprets control sequences from an agent or web page.
func clean(_ text: String) -> String {
  let canonical = text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(
    of: "\r", with: "\n")
  return String(
    canonical.unicodeScalars.filter { u in
      u == "\n" || u == "\t"
        || (u.value >= 32 && !(127...159).contains(u.value) && !(0x202A...0x202E).contains(u.value)
          && !(0x2066...0x2069).contains(u.value))
    }
  ).trimmingCharacters(in: .whitespacesAndNewlines)
}

final class Console {
  let start = now()
  var timing = false, interactive = false
  var mode: String?
  var drawn = false
  var ms: Int { Int((now() - start) * 1000) }
  func erase() {
    if drawn {
      stderrWrite("\r\u{1b}[2K")
      drawn = false
    }
  }
  func stage(_ event: String, live: String? = nil) {
    erase()
    if timing {
      stderrWrite("\(ms) ms  \(event)\n")
    } else if interactive, let line = live {
      stderrWrite("\r  ◌  \(line)  ·  ^C cancel")
      drawn = true
    }
  }
  func note(_ text: String) {
    erase()
    stderrWrite(text + "\n")
  }
  func emit(_ fields: [String: Any]) {
    erase()
    var obj = fields
    obj["version"] = version
    obj["submitted"] = submitted
    if let mode { obj["mode"] = mode }
    if !Installer.installed.isEmpty { obj["skill_paths"] = Installer.installed }
    obj["elapsed_ms"] = ms
    if var data = try? JSONSerialization.data(
      withJSONObject: obj, options: [.sortedKeys, .withoutEscapingSlashes])
    {
      data.append(10)
      FileHandle.standardOutput.write(data)
    }
  }
}

var submitted = false
let console = Console()
let arguments = Array(CommandLine.arguments.dropFirst())
let preFlags = arguments.prefix(while: { $0 != "--" })
let wantsJSON = preFlags.contains("--json")
var interrupted = false
var signals = [DispatchSourceSignal]()
func installSignals() {
  for number in [SIGINT, SIGTERM] {
    signal(number, SIG_IGN)
    let source = DispatchSource.makeSignalSource(signal: number, queue: .main)
    source.setEventHandler { interrupted = true }
    source.resume()
    signals.append(source)
  }
}
func checkInterrupt() throws {
  if interrupted { throw Failure("Cancelled.", 130) }
}
@discardableResult
func waitFor(
  _ seconds: Double, every interval: Double = 0.025, cleanup: Bool = false, _ done: () -> Bool
) -> Bool {
  let deadline = now() + seconds
  repeat {
    if !cleanup && interrupted { return false }
    if done() { return true }
    pauseFor(interval)
  } while now() < deadline
  return done()
}
func acquireLock() throws {
  let url = FileManager.default.temporaryDirectory.appendingPathComponent(
    "skydive-mac-cli-\(getuid()).lock")
  let fd = open(url.path, O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0o600)
  guard fd >= 0 else { throw Failure("Cannot open the local Skydive lock.") }
  guard flock(fd, LOCK_EX | LOCK_NB) == 0 else {
    throw Failure("Another Skydive command is running.", 75)
  }
  // Held until process exit, including cleanup. Never remove a locked inode.
}
