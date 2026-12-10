import QtQuick
import Quickshell.Io

// Runs `riptide --json-stream` and keeps a bounded history of samples.
// Output is untrusted: every field is validated and clamped before use.
Item {
  id: root

  property string pluginDir: ""
  property bool running: true
  // Four samples a second keeps the popup fluid; the history spans 60 s.
  property int intervalMs: 250
  property int historySize: 240

  property real down: 0
  property real up: 0
  property real peakDown: 0
  property real peakUp: 0
  property string iface: ""
  property string downHuman: ""
  property string upHuman: ""
  property real todayDown: 0
  property real todayUp: 0
  property real sessionDown: 0
  property real sessionUp: 0
  property bool online: false
  property var downHistory: []
  property var upHistory: []

  readonly property real maxRate: 1e12
  readonly property int maxLine: 4096

  function num(v) {
    var n = Number(v)
    if (!isFinite(n) || n < 0) return 0
    return Math.min(n, maxRate)
  }

  function clean(s, limit) {
    return String(s === undefined || s === null ? "" : s).replace(/[^\w .:\/\-]/g, "").slice(0, limit)
  }

  function push(list, v) {
    var next = list.concat([v])
    if (next.length > historySize) next = next.slice(next.length - historySize)
    return next
  }

  function ingest(line) {
    if (line.length > maxLine) return
    var s
    try { s = JSON.parse(line) } catch (e) { return }
    if (!s || s.status !== "ok") return
    root.down = num(s.download_bps)
    root.up = num(s.upload_bps)
    root.peakDown = num(s.peak_down_bps)
    root.peakUp = num(s.peak_up_bps)
    root.todayDown = num(s.today_down_bytes)
    root.todayUp = num(s.today_up_bytes)
    root.sessionDown = num(s.session_down_bytes)
    root.sessionUp = num(s.session_up_bytes)
    root.iface = clean(s.interface, 24)
    root.downHuman = clean(s.download_human, 16)
    root.upHuman = clean(s.upload_human, 16)
    root.downHistory = push(root.downHistory, root.down)
    root.upHistory = push(root.upHistory, root.up)
    root.online = true
    staleTimer.restart()
  }

  // No sample for a few seconds means the engine or the link is gone.
  Timer {
    id: staleTimer
    interval: 5000
    onTriggered: root.online = false
  }

  Timer {
    id: restartTimer
    interval: 3000
    onTriggered: if (root.running) proc.running = true
  }

  Process {
    id: proc
    running: root.running
    command: ["sh", "-c",
      "d=\"$1\"; if [ -x \"$d/bin/riptide\" ]; then exec \"$d/bin/riptide\" --json-stream --refresh " + root.intervalMs + "ms --no-color; fi; exec riptide --json-stream --refresh " + root.intervalMs + "ms --no-color",
      "_", root.pluginDir]
    stdout: SplitParser {
      splitMarker: "\n"
      onRead: function(data) { root.ingest(data) }
    }
    onExited: {
      root.online = false
      if (root.running) restartTimer.start()
    }
  }
}
