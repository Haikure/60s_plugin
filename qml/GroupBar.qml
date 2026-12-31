import QtQuick 2.12
import "Catalog.js" as Catalog

Item {
    id: bar
    readonly property int gap: theme.wide ? 3 : 2
    readonly property int tabs: Catalog.groups.length
    readonly property int cellWidth: theme.wide ? width : Math.floor((width - (tabs - 1) * gap) / tabs)
    readonly property int cellHeight: theme.wide ? Math.min(38, Math.floor((height - (tabs - 1) * gap) / tabs)) : height
    readonly property var icons: ["compass", "newspaper", "list-ordered", "sunrise", "wrench", "sparkles"]

    Rectangle {
        id: indicator
        objectName: "categoryIndicator"
        x: theme.wide ? 0 : app.group * (bar.cellWidth + bar.gap)
        y: theme.wide ? app.group * (bar.cellHeight + bar.gap) : 0
        width: bar.cellWidth; height: bar.cellHeight
        radius: theme.wide ? 9 : 7
        color: theme.accentTint; border.color: theme.accentLine
        Behavior on x { enabled: bar.visible && !theme.wide; NumberAnimation { duration: theme.motion; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: bar.visible && theme.wide; NumberAnimation { duration: theme.motion; easing.type: Easing.OutCubic } }
        Rectangle {
            visible: theme.wide; x: 1
            anchors.verticalCenter: parent.verticalCenter
            width: 2; height: Math.round(parent.height / 2); radius: 1; color: theme.accent
        }
    }
    Repeater {
        model: Catalog.groups
        Pressable {
            id: tab
            objectName: "group-" + index
            readonly property bool chosen: app.group === index
            x: theme.wide ? 0 : index * (bar.cellWidth + bar.gap)
            y: theme.wide ? index * (bar.cellHeight + bar.gap) : 0
            width: bar.cellWidth; height: bar.cellHeight; radius: indicator.radius
            fill: "transparent"; pressedFill: theme.raised
            accessibleName: modelData
            Row {
                anchors.centerIn: parent; spacing: 8
                Glyph {
                    visible: theme.wide; width: 17
                    anchors.verticalCenter: parent.verticalCenter
                    kind: bar.icons[index]; ink: tab.chosen ? theme.accent : theme.muted
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter; text: modelData
                    font.weight: tab.chosen ? Font.DemiBold : Font.Normal
                    font.pixelSize: theme.wide ? 14 : 12; color: tab.chosen ? theme.accent : theme.muted
                }
            }
            onClicked: app.chooseGroup(index)
        }
    }
}
