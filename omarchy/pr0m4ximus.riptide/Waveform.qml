import QtQuick

// Mirrored waveform: download above the axis, upload below, one shared scale.
Canvas {
  id: root

  property var downPoints: []
  property var upPoints: []
  property color downColor: "white"
  property color upColor: "white"
  property color axisColor: "gray"
  property int slots: 90

  antialiasing: true
  onDownPointsChanged: requestPaint()
  onUpPointsChanged: requestPaint()
  onDownColorChanged: requestPaint()
  onUpColorChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  function peak() {
    var p = 1024
    for (var i = 0; i < downPoints.length; i++) if (downPoints[i] > p) p = downPoints[i]
    for (var j = 0; j < upPoints.length; j++) if (upPoints[j] > p) p = upPoints[j]
    return p
  }

  function trace(ctx, pts, axis, half, scale, dir, color) {
    if (!pts || pts.length < 2) return
    var step = width / Math.max(1, slots - 1)
    var x0 = width - (pts.length - 1) * step
    ctx.beginPath()
    ctx.moveTo(x0, axis)
    for (var i = 0; i < pts.length; i++) {
      var h = Math.min(half, Math.sqrt(pts[i] / scale) * half)
      ctx.lineTo(x0 + i * step, axis + dir * h)
    }
    ctx.lineTo(width, axis)
    ctx.closePath()
    ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, 0.35)
    ctx.fill()
    ctx.strokeStyle = color
    ctx.lineWidth = 1.5
    ctx.stroke()
  }

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var axis = Math.round(height / 2)
    var half = axis - 2
    var scale = peak()
    trace(ctx, downPoints, axis, half, scale, -1, downColor)
    trace(ctx, upPoints, axis, half, scale, 1, upColor)
    ctx.strokeStyle = axisColor
    ctx.lineWidth = 1
    ctx.beginPath()
    ctx.moveTo(0, axis + 0.5)
    ctx.lineTo(width, axis + 0.5)
    ctx.stroke()
  }
}
