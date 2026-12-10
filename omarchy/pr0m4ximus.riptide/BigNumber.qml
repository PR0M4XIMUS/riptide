import QtQuick
import "Palette.js" as Palette

// Five-by-five block digits, the way the TUI draws its big rates. Each digit
// row is two half-cells shaded from the bright end of the gradient at the top
// to the dark end at the bottom.
Canvas {
  id: root

  property string text: "0"
  property var stops: []
  property real cell: 7

  readonly property var patterns: ({
    "0": ["11111","11011","11011","11011","11111"],
    "1": ["00011","00011","00011","00011","00011"],
    "2": ["11111","00011","11111","11000","11111"],
    "3": ["11111","00011","11111","00011","11111"],
    "4": ["11011","11011","11111","00011","00011"],
    "5": ["11111","11000","11111","00011","11111"],
    "6": ["11111","11000","11111","11011","11111"],
    "7": ["11111","00011","00011","00011","00011"],
    "8": ["11111","11011","11111","11011","11111"],
    "9": ["11111","11011","11111","00011","11111"]
  })

  function columns() {
    var c = 0
    for (var i = 0; i < text.length; i++) {
      if (i > 0) c += 1
      c += text[i] === "." ? 2 : 5
    }
    return c
  }

  implicitWidth: columns() * cell
  implicitHeight: 10 * cell
  antialiasing: false

  onTextChanged: requestPaint()
  onStopsChanged: requestPaint()
  onCellChanged: requestPaint()

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    if (!stops || stops.length < 2) return
    var half = cell
    var x = 0
    for (var i = 0; i < text.length; i++) {
      if (i > 0) x += cell
      var ch = text[i]
      if (ch === ".") {
        ctx.fillStyle = Palette.mix(stops, 1 / 9)
        ctx.fillRect(x, 8 * half, 2 * cell, half + 0.5)
        ctx.fillStyle = Palette.mix(stops, 0)
        ctx.fillRect(x, 9 * half, 2 * cell, half + 0.5)
        x += 2 * cell
        continue
      }
      var rows = patterns[ch]
      if (!rows) { x += 5 * cell; continue }
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          if (rows[r][c] !== "1") continue
          ctx.fillStyle = Palette.mix(stops, (9 - r * 2) / 9)
          ctx.fillRect(x + c * cell, r * 2 * half, cell + 0.5, half + 0.5)
          ctx.fillStyle = Palette.mix(stops, (8 - r * 2) / 9)
          ctx.fillRect(x + c * cell, (r * 2 + 1) * half, cell + 0.5, half + 0.5)
        }
      }
      x += 5 * cell
    }
  }
}
