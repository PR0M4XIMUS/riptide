import QtQuick
import "Palette.js" as Palette

// The hero waveform: download dots rise from a center axis, upload dots fall
// from it, both on one shared scale and shaded by height.
Canvas {
  id: root

  property var downPoints: []
  property var upPoints: []
  property int slots: 60
  property real pitchX: 4
  property real pitchY: 4
  property real dotSize: 2

  antialiasing: true
  onDownPointsChanged: requestPaint()
  onUpPointsChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  function scaleOf() {
    var p = 10240
    for (var i = 0; i < downPoints.length; i++) if (downPoints[i] > p) p = downPoints[i]
    for (var j = 0; j < upPoints.length; j++) if (upPoints[j] > p) p = upPoints[j]
    return p
  }

  // Sample at a fractional slot (0 = oldest slot of the window).
  function at(list, pos) {
    var idx = pos - (slots - list.length)
    if (idx < 0) return -1
    var lo = Math.floor(idx)
    var hi = Math.min(list.length - 1, lo + 1)
    var f = idx - lo
    return list[lo] + (list[hi] - list[lo]) * f
  }

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var cols = Math.max(2, Math.floor(width / pitchX))
    var rows = Math.max(1, Math.floor((height / 2 - 2) / pitchY))
    var axis = Math.round(height / 2)
    var scale = scaleOf()

    // axis
    ctx.fillStyle = Palette.border
    ctx.fillRect(0, axis, width, 1)

    for (var c = 0; c < cols; c++) {
      var x = c * pitchX + pitchX / 2
      var pos = (slots - 1) - (cols - 1 - c) * (slots - 1) / (cols - 1)
      for (var side = 0; side < 2; side++) {
        var v = at(side === 0 ? downPoints : upPoints, pos)
        var lit = v < 0 ? 0 : Math.ceil(Math.sqrt(Math.min(1, v / scale)) * rows)
        var stops = side === 0 ? Palette.downStops : Palette.upStops
        for (var r = 0; r < rows; r++) {
          var y = side === 0 ? axis - 3 - r * pitchY : axis + 4 + r * pitchY
          if (r < lit) {
            ctx.fillStyle = Palette.mix(stops, r / Math.max(1, rows - 1))
            ctx.globalAlpha = 1
          } else if (r === 0 && v >= 0) {
            ctx.fillStyle = Palette.textDim
            ctx.globalAlpha = 0.35
          } else {
            continue
          }
          ctx.fillRect(x - dotSize / 2, y - dotSize / 2, dotSize, dotSize)
        }
      }
    }
    ctx.globalAlpha = 1
  }
}
