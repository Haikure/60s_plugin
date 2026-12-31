import QtQuick 2.12

Item {
    id: status
    property string message
    property bool loading: false
    property bool canRetry: false
    property bool canConfigure: false
    signal retry()
    property bool revealed: false
    Timer {
        interval: 150
        running: status.visible && status.loading
        onTriggered: status.revealed = true
    }
    onLoadingChanged: if (!loading) revealed = false
    onVisibleChanged: if (!visible) revealed = false

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * theme.pad, theme.wide ? 340 : 242)
        height: content.height + 2 * theme.pad
        radius: theme.radius
        color: theme.panel
        border.color: theme.line
        opacity: status.loading && !status.revealed ? 0 : 1
        scale: opacity ? 1 : 0.94
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Column {
            id: content
            anchors.centerIn: parent
            width: parent.width - theme.pad * 2; spacing: theme.gap
            Glyph {
                kind: status.loading ? "loader-circle" : "info"
                ink: status.loading ? theme.accent : theme.muted
                width: theme.wide ? 26 : 20; anchors.horizontalCenter: parent.horizontalCenter
            }
            Label {
                width: parent.width; text: status.message; horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap; maximumLineCount: theme.wide ? 4 : 3
                font.pixelSize: theme.wide ? 16 : 12; color: theme.muted
            }
            Row {
                visible: status.canRetry || status.canConfigure
                anchors.horizontalCenter: parent.horizontalCenter; spacing: theme.gap
                Action { visible: status.canRetry; label: "重试"; kind: "refresh-cw"; primary: true; onClicked: status.retry() }
                Action { visible: status.canConfigure; label: "设置"; kind: "settings"; onClicked: app.openSettings() }
            }
        }
    }
}
