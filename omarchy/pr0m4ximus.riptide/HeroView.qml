import QtQuick
import "Palette.js" as Palette

// The popup body: the TUI hero view (big rates, dotted waveform, totals).
// Free of shell imports so it can be rendered on its own.
Column {
  id: root

  property var stream: null
  property var strings: null
  property string fontFamily: "monospace"
  property real fontSize: 13
  property real cell: 6
  property real gap: 10
  property real waveHeight: 110
  property string version: "dev"
  // Animation: durations in ms (0 turns motion off); only animate while shown.
  property int easeMs: 220
  property int sampleMs: 250
  property int slideDuration: 250
  property bool active: true

  // Rates glide to each new sample instead of jumping.
  property real shownDown: stream ? stream.down : 0
  property real shownUp: stream ? stream.up : 0
  Behavior on shownDown { enabled: root.active; NumberAnimation { duration: root.easeMs; easing.type: Easing.OutCubic } }
  Behavior on shownUp { enabled: root.active; NumberAnimation { duration: root.easeMs; easing.type: Easing.OutCubic } }

  spacing: gap

  function tr(key, fallback) { return strings ? strings.t(key, fallback) : fallback }

  component Label: Text {
    textFormat: Text.PlainText
    font.family: root.fontFamily
    font.pixelSize: root.fontSize
    color: Palette.textDim
  }

  // Header: brand and interface
  Item {
    width: root.width
    height: brand.implicitHeight
    Row {
      spacing: root.fontSize * 0.5
      Label { id: brand; text: "riptide"; color: Palette.textBright; font.bold: true }
      Label { text: root.version }
    }
    Row {
      anchors.right: parent.right
      spacing: root.fontSize * 0.5
      Label {
        text: "●"
        color: (root.stream.down + root.stream.up) > 1000 ? Palette.mix(Palette.downStops, 0.7) : Palette.textDim
      }
      Label { text: root.stream.iface !== "" ? root.stream.iface : "—"; color: Palette.textMuted }
    }
  }

  // The two big rates
  Row {
    width: root.width
    Repeater {
      model: [
        { dl: true, bps: root.shownDown, peak: root.stream.peakDown, total: root.stream.sessionDown },
        { dl: false, bps: root.shownUp, peak: root.stream.peakUp, total: root.stream.sessionUp }
      ]
      delegate: Column {
        id: rate
        required property var modelData
        readonly property var split: Palette.splitRate(modelData.bps)
        readonly property var stops: modelData.dl ? Palette.downStops : Palette.upStops
        width: root.width / 2
        spacing: root.fontSize * 0.5

        BigNumber {
          anchors.horizontalCenter: parent.horizontalCenter
          text: rate.split.number
          cell: root.cell
          stops: rate.stops
          width: implicitWidth
          height: implicitHeight
        }
        Row {
          anchors.horizontalCenter: parent.horizontalCenter
          spacing: root.fontSize * 0.4
          Label { text: rate.modelData.dl ? "↓" : "↑"; color: Palette.mix(rate.stops, 0.6) }
          Label { text: rate.split.unit; color: Palette.textMuted }
          Label { text: "·" }
          Label {
            text: rate.modelData.dl ? root.tr("peak", "peak") : root.tr("session", "session")
            color: Palette.mix(rate.stops, 0.75)
          }
          Label {
            text: rate.modelData.dl
              ? Palette.splitRate(rate.modelData.peak).number + " " + Palette.splitRate(rate.modelData.peak).unit
              : Palette.formatBytes(rate.modelData.total)
            color: Palette.mix(rate.stops, 0.75)
            font.bold: true
          }
        }
      }
    }
  }

  DotWave {
    width: root.width
    height: root.waveHeight
    downPoints: root.stream.downHistory
    upPoints: root.stream.upHistory
    slots: root.stream.historySize
    sampleMs: root.sampleMs
    slideDuration: root.slideDuration
    easeMs: root.easeMs
    active: root.active
  }

  Item {
    width: root.width
    height: axisLeft.implicitHeight
    Label { id: axisLeft; text: "-" + Math.round(root.stream.historySize * root.sampleMs / 1000) + "s" }
    Label { anchors.right: parent.right; text: "now ▎" }
  }

  Rectangle { width: root.width; height: 1; color: Palette.border }

  Row {
    spacing: root.fontSize * 1.2
    Label { text: root.tr("today", "today") }
    Row {
      spacing: root.fontSize * 0.4
      Label { text: "↓"; color: Palette.mix(Palette.downStops, 0.6) }
      Label { text: Palette.formatBytes(root.stream.todayDown); color: Palette.textSoft; font.bold: true }
    }
    Row {
      spacing: root.fontSize * 0.4
      Label { text: "↑"; color: Palette.mix(Palette.upStops, 0.6) }
      Label { text: Palette.formatBytes(root.stream.todayUp); color: Palette.textSoft; font.bold: true }
    }
  }
}
