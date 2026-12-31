import QtQuick 2.12
import "Catalog.js" as Catalog

Pressable {
    id: tile
    property var entry
    property bool tinted: false
    readonly property color accent: Catalog.accents[entry.group]
    readonly property int inset: theme.wide ? (tinted ? 9 : 12) : 7
    readonly property int badge: theme.wide ? (tinted ? 32 : 36) : 25
    accessibleName: entry.title
    objectName: "tile-" + entry.path
    fill: tinted ? Catalog.fills[entry.group] : theme.panel
    border.color: pressed ? theme.accentLine : "transparent"
    Rectangle {
        id: badgeBox
        x: tile.inset; anchors.verticalCenter: parent.verticalCenter
        width: tile.badge; height: width; radius: width * 0.32
        color: tinted ? Qt.lighter(tile.fill, 1.22) : Catalog.fills[entry.group]
        Glyph { anchors.centerIn: parent; width: theme.wide ? 22 : 16; kind: tile.entry.icon; ink: tile.accent }
    }
    Column {
        x: badgeBox.x + badgeBox.width + tile.inset
        width: Math.max(0, (chevron.visible ? chevron.x - 4 : parent.width - tile.inset) - x)
        anchors.verticalCenter: parent.verticalCenter
        spacing: theme.wide ? 2 : 0
        Label { width: parent.width; text: tile.entry.title; font.pixelSize: theme.wide ? 17 : 12; font.weight: Font.DemiBold }
        Label { width: parent.width; text: tile.entry.note; color: theme.muted; font.pixelSize: theme.small }
    }
    Glyph {
        id: chevron
        visible: !tile.tinted
        anchors.right: parent.right; anchors.rightMargin: tile.inset
        anchors.verticalCenter: parent.verticalCenter
        width: theme.wide ? 14 : 11; kind: "chevron-right"; ink: theme.faint
    }
}
