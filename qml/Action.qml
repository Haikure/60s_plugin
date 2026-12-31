import QtQuick 2.12

Pressable {
    id: button
    property string kind
    property string label
    property bool primary: false
    property bool selected: false
    property bool busy: false
    property color ink: primary ? "white" : selected ? theme.accent : theme.text
    accessibleName: label
    height: theme.control
    width: label ? content.width + (theme.wide ? 22 : 12) : height
    radius: label ? (theme.wide ? 10 : 8) : height / 2
    fill: primary ? theme.primary : selected ? theme.accentTint : theme.panel
    border.color: selected ? theme.accentLine : "transparent"
    pressedFill: primary ? theme.primaryPressed : theme.raised
    opacity: enabled || busy ? 1 : 0.55
    Row {
        id: content
        anchors.centerIn: parent
        spacing: theme.wide ? 6 : 3
        Glyph { visible: button.busy || !!button.kind; kind: button.busy ? "loader-circle" : button.kind; ink: button.ink; anchors.verticalCenter: parent.verticalCenter }
        Label { visible: !!button.label; text: button.label; color: button.ink
            font.pixelSize: theme.wide ? 14 : 11; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
    }
}
