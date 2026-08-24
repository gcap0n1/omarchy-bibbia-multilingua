import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root
  moduleName: "gcap0n1.bibbia"

  // ---- verse data state -------------------------------------------------
  property var rows: []                 // flat verses of the current book
  property int rowIndex: -1             // index into rows
  property string translationId: {
    var id = String(setting("translationId", "riveduta"))
    return Model.isValidTranslation(id) ? id : "riveduta"
  }
  property int bookNr: 19               // start in the Psalms
  property var order: []                // shuffled visit order of rows
  property int orderIndex: -1
  property bool hovered: false
  property bool popupOpen: false
  property bool loading: true

  // ---- ticker tuning (mirrors manifest defaults) -------------------------
  readonly property int rotationIntervalSec: clampedInteger("rotationIntervalSec", 30, 10, 300)
  readonly property int maxLabelWidth: clampedInteger("maxWidth", 420, 200, 800)
  readonly property int scrollSpeed: clampedInteger("scrollSpeed", 45, 20, 120)
  readonly property bool pauseOnHover: Boolean(setting("pauseOnHover", true))
  readonly property bool interactionPaused: popupOpen || (pauseOnHover && hovered)

  readonly property var currentRow: (rowIndex >= 0 && rowIndex < rows.length) ? rows[rowIndex] : null
  readonly property string displayText: currentRow ? Model.displayText(currentRow) : "…"
  readonly property real travelDistance: tickerClip.width + tickerText.implicitWidth
  readonly property int naturalMarqueeDuration: Math.round(travelDistance / scrollSpeed * 1000)
  readonly property int marqueeDuration: Math.max(1000, Math.min(naturalMarqueeDuration, rotationIntervalSec * 900))

  implicitWidth: vertical ? barSize : maxLabelWidth + Style.space(16)
  implicitHeight: barSize

  function clampedInteger(key, fallback, minimum, maximum) {
    var value = Math.round(Number(setting(key, fallback)))
    if (!isFinite(value)) value = fallback
    return Math.max(minimum, Math.min(maximum, value))
  }

  // Plugin source directory, resolved from this QML file's location.
  readonly property string pluginDir: Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, "")

  // ---- book loading ------------------------------------------------------
  property var pendingBook: null         // FileView instance while switching books

  function loadBook(nr) {
    if (pendingBook) { pendingBook.destroy(); pendingBook = null }
    loading = true
    pendingBook = fileViewComponent.createObject(root, { path: Model.bookUrl(pluginDir, translationId, nr) })
    if (!pendingBook) { onBookFailed(); return }
    pendingBook.reload()
  }

  Component {
    id: fileViewComponent
    FileView {
      printErrors: false
      onLoaded: root.onBookLoaded(text())
      onLoadFailed: root.onBookFailed()
    }
  }

  function onBookLoaded(raw) {
    try {
      rows = Model.parseBook(raw)
      order = []
      orderIndex = -1
      loading = false
      if (rows.length) {
        advance(true)
      } else {
        rowIndex = -1
      }
    } catch (e) {
      onBookFailed()
    }
  }

  function onBookFailed() {
    rows = []
    rowIndex = -1
    loading = false
  }

  function setTranslation(id) {
    if (!Model.isValidTranslation(id) || id === root.translationId) return
    root.translationId = id
    bookNr = Math.min(bookNr, 66)
    loadBook(bookNr)
  }

  // ---- verse navigation ---------------------------------------------------
  function advance(forceReshuffle) {
    if (!rows.length) return
    var previousRowIndex = orderIndex >= 0 && orderIndex < order.length ? order[orderIndex] : -1
    var needsShuffle = forceReshuffle === true || !order.length || orderIndex >= order.length - 1 || order.length !== usableCount()
    if (needsShuffle) {
      var pool = []
      for (var i = 0; i < rows.length; i++) if (Model.tickerFriendly(rows[i])) pool.push(i)
      if (!pool.length) for (var j = 0; j < rows.length; j++) pool.push(j)
      order = shuffleIndexes(pool)
      orderIndex = -1
      if (previousRowIndex >= 0 && order.length > 1 && order[0] === previousRowIndex) {
        order[0] = order[1]; order[1] = previousRowIndex
      }
    }
    orderIndex += 1
    rowIndex = order[orderIndex]
    rotationTimer.restart()
  }

  function usableCount() {
    var n = 0
    for (var i = 0; i < rows.length; i++) if (Model.tickerFriendly(rows[i])) n++
    return n
  }

  function shuffleIndexes(pool) {
    for (var cursor = pool.length - 1; cursor > 0; cursor--) {
      var swapWith = Math.floor(Math.random() * (cursor + 1))
      var held = pool[cursor]
      pool[cursor] = pool[swapWith]
      pool[swapWith] = held
    }
    return pool
  }

  function nextBook(delta) {
    var nr = ((bookNr - 1 + delta + 66) % 66) + 1
    bookNr = nr
    loadBook(nr)
  }

  function close() { popupOpen = false }

  function togglePopup() {
    if (bar) bar.hideTooltip(root)
    popupOpen = !popupOpen
  }

  function restartMarquee() {
    marquee.stop()
    tickerText.x = tickerClip.width
    if (!vertical && !interactionPaused && currentRow) {
      Qt.callLater(function() {
        if (!root.vertical && !root.interactionPaused && root.currentRow) marquee.start()
      })
    }
  }

  onCurrentRowChanged: restartMarquee()
  onVerticalChanged: restartMarquee()
  onMaxLabelWidthChanged: restartMarquee()
  onScrollSpeedChanged: restartMarquee()
  onInteractionPausedChanged: {
    if (interactionPaused) marquee.stop()
    else restartMarquee()
  }

  Component.onCompleted: loadBook(bookNr)

  Timer {
    id: rotationTimer
    interval: root.rotationIntervalSec * 1000
    repeat: true
    running: root.currentRow !== null && !root.interactionPaused
    onTriggered: root.advance(false)
  }

  // ---- bar visuals --------------------------------------------------------
  Item {
    id: tickerClip
    visible: !root.vertical
    anchors.fill: parent
    anchors.leftMargin: Style.space(8)
    anchors.rightMargin: Style.space(8)
    clip: true

    Text {
      id: tickerText
      anchors.verticalCenter: parent.verticalCenter
      text: root.displayText
      color: root.bar ? root.bar.barForeground : Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.body
      renderType: Text.NativeRendering
    }
  }

  Text {
    visible: root.vertical
    anchors.centerIn: parent
    text: "󰂺"
    color: root.bar ? root.bar.barForeground : Color.foreground
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: Style.font.body
    renderType: Text.NativeRendering
  }

  NumberAnimation {
    id: marquee
    target: tickerText
    property: "x"
    from: tickerClip.width
    to: -tickerText.implicitWidth
    duration: root.marqueeDuration
    loops: Animation.Infinite
    easing.type: Easing.Linear
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onEntered: {
      root.hovered = true
      if (root.bar) {
        root.bar.showTooltip(root, root.displayText + "\n" + qsTr("Left-click: read · Right-click: next · Wheel: previous/next"))
      }
    }
    onExited: {
      root.hovered = false
      if (root.bar) root.bar.hideTooltip(root)
    }
    onClicked: function(mouse) {
      if (mouse.button === Qt.RightButton) root.advance(false)
      else root.togglePopup()
    }
    onWheel: function(wheel) {
      if (wheel.angleDelta.y > 0) root.advance(false)
      else if (wheel.angleDelta.y < 0) {
        if (root.orderIndex > 0) { root.orderIndex -= 1; root.rowIndex = root.order[root.orderIndex]; root.restartMarquee() }
      }
    }
  }

  // ---- reading popup ------------------------------------------------------
  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(460))
    contentHeight: popup.fittedContentHeight(passageColumn.implicitHeight)

    Column {
      id: passageColumn
      anchors.fill: parent
      spacing: Style.space(10)

      // Language / translation selector: one chip per translation, the
      // active one outlined with the accent color.
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(4)
        Repeater {
          model: Model.TRANSLATIONS
          delegate: Rectangle {
            required property var modelData
            readonly property bool isSelected: modelData.id === root.translationId
            width: chipText.implicitWidth + Style.space(14)
            height: chipText.implicitHeight + Style.space(8)
            radius: height / 2
            color: chipMouse.containsMouse ? Qt.rgba(Color.accent.r, Color.accent.g, Color.accent.b, 0.15) : "transparent"
            border.width: isSelected ? 1 : 0
            border.color: Color.accent

            Text {
              id: chipText
              anchors.centerIn: parent
              text: modelData.flag
              font.pixelSize: Style.font.bodySmall
              renderType: Text.NativeRendering
            }

            MouseArea {
              id: chipMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.setTranslation(modelData.id)
            }
          }
        }
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.currentRow ? Model.reference(root.currentRow) : "…"
        color: Color.popups.text
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
        renderType: Text.NativeRendering
      }

      Text {
        width: parent.width
        text: root.currentRow ? root.currentRow.text : ""
        color: Color.popups.text
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.body
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.currentRow ? Model.translationLabel(root.translationId) : ""
        color: Qt.darker(Color.popups.text, 1.4)
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        renderType: Text.NativeRendering
      }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.space(8)

        Button {
          text: qsTr("Previous")
          iconText: "󰒮"
          foreground: Color.popups.text
          bordered: true
          enabled: root.orderIndex > 0
          opacity: enabled ? 1.0 : 0.4
          onClicked: { if (root.orderIndex > 0) { root.orderIndex -= 1; root.rowIndex = root.order[root.orderIndex]; root.restartMarquee() } }
        }

        Button {
          text: qsTr("Next")
          iconText: "󰒭"
          foreground: Color.popups.text
          bordered: true
          enabled: root.rows.length > 0
          opacity: enabled ? 1.0 : 0.4
          onClicked: root.advance(false)
        }

        Button {
          text: qsTr("Previous book")
          foreground: Color.popups.text
          bordered: true
          enabled: root.rows.length > 0
          opacity: 1.0
          onClicked: root.nextBook(-1)
        }

        Button {
          text: qsTr("Next book")
          foreground: Color.popups.text
          bordered: true
          enabled: root.rows.length > 0
          opacity: 1.0
          onClicked: root.nextBook(1)
        }
      }
    }
  }
}
