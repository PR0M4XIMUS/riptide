import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "pr0m4ximus.riptide"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  function close() { popupOpen = false }

  readonly property string pluginDir: String(Qt.resolvedUrl(".")).replace(/^file:\/\//, "").replace(/\/$/, "")

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  RiptideStream {
    id: stream
    pluginDir: root.pluginDir
    // Only run while the widget exists; it dies with the plugin.
    running: true
  }

  function rate(bps) {
    var units = ["B/s", "KB/s", "MB/s", "GB/s"]
    var v = bps
    var i = 0
    while (v >= 1024 && i < units.length - 1) { v /= 1024; i++ }
    return Commons.I18n.formatNumber(v, i === 0 ? 0 : 1) + " " + units[i]
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F078D}"
    active: !stream.online
    opacity: stream.online ? 0.55 + 0.45 * Math.min(1, (stream.down + stream.up) / 262144) : 1
    Behavior on opacity { NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic } }
    tooltipText: stream.online
      ? strings.t("tooltip").arg(root.rate(stream.down)).arg(root.rate(stream.up))
      : strings.t("offline")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.popupOpen = false
        root.bar.run("omarchy-launch-tui riptide")
      } else {
        root.popupOpen = !root.popupOpen
      }
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(300))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)

      Row {
        width: parent.width
        Text {
          textFormat: Text.PlainText
          width: parent.width / 2
          text: strings.t("title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }
        Text {
          textFormat: Text.PlainText
          width: parent.width / 2
          horizontalAlignment: Text.AlignRight
          text: stream.iface !== "" ? strings.t("interface").arg(stream.iface) : ""
          color: Commons.Color.popups.text
          opacity: 0.7
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
      }

      Waveform {
        width: parent.width
        height: Style.space(90)
        downPoints: stream.downHistory
        upPoints: stream.upHistory
        slots: stream.historySize
        downColor: Commons.Color.accent
        upColor: Commons.Color.warning
        axisColor: Qt.rgba(Commons.Color.popups.text.r, Commons.Color.popups.text.g, Commons.Color.popups.text.b, 0.25)
      }

      Row {
        width: parent.width
        Column {
          width: parent.width / 2
          Text {
            textFormat: Text.PlainText
            text: "↓ " + root.rate(stream.down)
            color: Commons.Color.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            text: strings.t("peak").arg(root.rate(stream.peakDown))
            color: Commons.Color.popups.text
            opacity: 0.6
            font.family: Style.font.family
            font.pixelSize: Style.font.caption !== undefined ? Style.font.caption : Style.font.body
          }
        }
        Column {
          width: parent.width / 2
          Text {
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            width: parent.width
            text: "↑ " + root.rate(stream.up)
            color: Commons.Color.warning
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
          }
          Text {
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            width: parent.width
            text: strings.t("peak").arg(root.rate(stream.peakUp))
            color: Commons.Color.popups.text
            opacity: 0.6
            font.family: Style.font.family
            font.pixelSize: Style.font.caption !== undefined ? Style.font.caption : Style.font.body
          }
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: stream.online ? strings.t("hint") : strings.t("waiting")
        color: Commons.Color.popups.text
        opacity: 0.5
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
    }
  }
}
