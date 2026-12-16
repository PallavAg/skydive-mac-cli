import CryptoKit
import Foundation

/// Install the three known files shipped next to the CLI. Never fetch installer code
/// or replace an edited skill. Repeat runs compare content, not timestamps.
enum Installer {
  static let name = "skydive-mac-cli"
  static let files = ["SKILL.md", "agents/openai.yaml", "scripts/run"]
  static var installed = [String]()

  static func digest(_ data: Data) -> String {
    SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
  }
  static func install(project: Bool) throws {
    let fm = FileManager.default
    guard let binary = Bundle.main.executableURL?.resolvingSymlinksInPath(),
      let homePath = ProcessInfo.processInfo.environment["HOME"], homePath.hasPrefix("/"),
      homePath != "/"
    else {
      throw Failure("Cannot locate the executable or user home.", 69, "installer")
    }
    let home = URL(fileURLWithPath: homePath, isDirectory: true)
    let base = project ? URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true) : home
    let source = binary.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("skills/" + name)
    var contents = [String: Data]()
    for file in files {
      guard let data = try? Data(contentsOf: source.appendingPathComponent(file)) else {
        throw Failure(
          "Missing bundled skill. Use the npm package or complete release directory. For desktop setup only, use --setup.",
          69, "skill_missing")
      }
      contents[file] = data
    }
    var folders = [".agents"]
    for folder in [".claude", ".cursor"] {
      var isDirectory: ObjCBool = false
      if fm.fileExists(atPath: home.appendingPathComponent(folder).path, isDirectory: &isDirectory)
        && isDirectory.boolValue
      {
        folders.append(folder)
      }
    }
    let paths = folders.map { $0 + "/skills/" + name }
    func matches(_ url: URL) -> Bool {
      files.allSatisfy { (try? Data(contentsOf: url.appendingPathComponent($0))) == contents[$0] }
    }
    for path in paths {
      let dest = base.appendingPathComponent(path)
      if fm.fileExists(atPath: dest.path) && !matches(dest) {
        throw Failure(
          "A different skill exists at \(path). Review it before updating. Use --setup to skip skill installation.",
          75, "skill_conflict")
      }
    }
    for path in paths {
      let dest = base.appendingPathComponent(path)
      if !matches(dest) {
        let tmp = dest.deletingLastPathComponent().appendingPathComponent(
          ".stage-" + UUID().uuidString)
        defer { try? fm.removeItem(at: tmp) }
        for file in files {
          let out = tmp.appendingPathComponent(file)
          try fm.createDirectory(
            at: out.deletingLastPathComponent(), withIntermediateDirectories: true)
          try contents[file]?.write(to: out, options: .withoutOverwriting)
        }
        try fm.setAttributes(
          [.posixPermissions: 0o755], ofItemAtPath: tmp.appendingPathComponent("scripts/run").path)
        try fm.moveItem(at: tmp, to: dest)
      }
      installed.append((project ? "./" : "~/") + path)
    }
    // Reuse the official npm executable without a second download. A source
    // build may differ, so cache it only when its hash matches the skill pin.
    if !project, let script = contents["scripts/run"], let bytes = try? Data(contentsOf: binary),
      String(decoding: script, as: UTF8.self).components(separatedBy: "\n").contains(
        "expected=" + digest(bytes))
    {
      let cache = home.appendingPathComponent("Library/Caches/" + name + "/" + version)
      let target = cache.appendingPathComponent(name)
      try fm.createDirectory(
        at: cache, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
      if !fm.fileExists(atPath: target.path) {
        let tmp = cache.appendingPathComponent(UUID().uuidString)
        defer { try? fm.removeItem(at: tmp) }
        try bytes.write(to: tmp, options: .withoutOverwriting)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: tmp.path)
        try fm.moveItem(at: tmp, to: target)
      }
    }
  }
}
