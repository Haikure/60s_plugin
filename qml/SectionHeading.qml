import QtQuick 2.12

Item {
    id: heading
    property string title
    property string icon
    property string note
    property color ink: theme.accent
    implicitHeight: theme.wide ? 25 : 18
    height: implicitHeight
    Glyph {
        id: glyph
        visible: !!heading.icon
        width: theme.wide ? 17 : 13; anchors.verticalCenter: parent.verticalCenter
        kind: heading.icon; ink: heading.ink
    }
    Label {
        id: title
        x: glyph.visible ? glyph.width + theme.gap : 0
        width: Math.min(implicitWidth, parent.width - x)
        anchors.verticalCenter: parent.verticalCenter
        text: heading.title; font.pixelSize: theme.wide ? 16 : 12; font.weight: Font.DemiBold
    }
    Label {
        anchors.left: title.right; anchors.leftMargin: theme.gap; anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight
        text: heading.note; color: theme.muted; font.pixelSize: theme.small
    }
}
