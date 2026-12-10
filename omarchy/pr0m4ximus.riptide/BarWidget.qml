import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Palette.js" as Palette

BarWidget {
  id: root
  moduleName: "pr0m4ximus.riptide"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property string version: "dev"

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
      ? strings.t("tooltip", "↓ %1  ↑ %2").arg(root.rate(stream.down)).arg(root.rate(stream.up))
      : strings.t("offline", "No network data")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.popupOpen = false
        root.bar.run("omarchy-launch-tui '" + root.pluginDir + "/bin/riptide'")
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
    contentWidth: popup.fittedContentWidth(Style.space(480))
    contentHeight: popup.fittedContentHeight(hero.implicitHeight)

    HeroView {
      id: hero
      width: parent.width
      stream: stream
      strings: strings
      version: root.version
      fontFamily: Style.font.family
      fontSize: Style.font.body
      cell: Style.spaceReal(6)
      gap: Style.space(10)
      waveHeight: Style.space(110)
      active: popup.open
      easeMs: Style.duration(220)
      sampleMs: stream.intervalMs
      slideDuration: Style.duration(stream.intervalMs)
    }
  }
}
