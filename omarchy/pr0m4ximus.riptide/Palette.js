.pragma library

// Riptide's own palette, taken from the original flow "atelier" theme so the
// popup reads like the TUI hero view.
var textDim = "#a5bbb7"
var textMuted = "#d0e0dc"
var textSoft = "#e2eeeb"
var textBright = "#f3fbf8"
var border = "#405a56"

var downStops = ["#4fa991", "#69c49b", "#91d588", "#c0e795", "#f0f7b0"]
var upStops = ["#489fc0", "#5ebfd1", "#7fd8d8", "#a8ebe0", "#e0fcef"]

function hex(n) { var s = Math.round(n).toString(16); return s.length < 2 ? "0" + s : s }

// t in 0..1: 0 is the dark end of the gradient, 1 the bright end.
function mix(stops, t) {
  t = Math.max(0, Math.min(1, t))
  var pos = t * (stops.length - 1)
  var i = Math.min(stops.length - 2, Math.floor(pos))
  var f = pos - i
  var a = stops[i], b = stops[i + 1]
  var out = "#"
  for (var k = 0; k < 3; k++) {
    var ca = parseInt(a.substr(1 + k * 2, 2), 16)
    var cb = parseInt(b.substr(1 + k * 2, 2), 16)
    out += hex(ca + (cb - ca) * f)
  }
  return out
}

// Port of splitHeroNumber: decimal units, at most four characters.
function splitRate(bytesPerSecond) {
  var val = Number(bytesPerSecond)
  if (!isFinite(val) || val < 0) val = 0
  var units = ["B/s", "KB/s", "MB/s", "GB/s", "TB/s", "PB/s"]
  var ui = 0
  while (val >= 1000 && ui < units.length - 1) { val /= 1000; ui++ }
  if (val > 9999) val = 9999
  var num
  if (val >= 100) num = val.toFixed(0)
  else if (val >= 10) num = val.toFixed(1)
  else if (val > 0.05) num = val.toFixed(2)
  else num = "0"
  if (num !== "0" && num.indexOf(".") >= 0) {
    num = num.replace(/0+$/, "").replace(/\.$/, "")
    if (num === "") num = "0"
  }
  if (num.length > 4) num = val.toFixed(0)
  return { number: num, unit: units[ui] }
}

function formatBytes(b) {
  var v = Number(b)
  if (!isFinite(v) || v < 0) v = 0
  var units = ["B", "KB", "MB", "GB", "TB"]
  var i = 0
  while (v >= 1000 && i < units.length - 1) { v /= 1000; i++ }
  return (i === 0 ? v.toFixed(0) : v.toFixed(1)) + " " + units[i]
}
