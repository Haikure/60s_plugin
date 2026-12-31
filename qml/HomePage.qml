import QtQuick 2.12
import "Catalog.js" as Catalog

PageSurface {
    id: home
    function changeGroup() {
        scroll.contentY = 0
        enterGroup.restart()
    }
    readonly property int columns: theme.wide ? 3 : 2
    readonly property real columnWidth: Math.floor((scroll.width - (columns - 1) * theme.gap) / columns)
    readonly property var shortcuts: [
        {path:"@hot", title:"全网热榜", note:"查看各站排行", icon:"flame", group:2},
        Catalog.byPath("weather"), Catalog.byPath("history"), Catalog.byPath("hitokoto")
    ]
    GroupBar {
        id: categories
        x: theme.pad; width: theme.wide ? 100 : parent.width - 2 * x
        height: theme.wide ? Math.max(0, parent.height - theme.gap) : 24
    }
    Rectangle {
        id: divider
        visible: theme.wide
        x: categories.x + categories.width + theme.gap
        width: 1; height: categories.height; color: theme.line; opacity: 0.5
    }
    Flickable {
        id: scroll
        objectName: "homeScroll"
        anchors.left: theme.wide ? divider.right : parent.left
        anchors.leftMargin: theme.wide ? theme.gap : theme.pad
        anchors.right: parent.right; anchors.rightMargin: theme.pad
        anchors.top: theme.wide ? parent.top : categories.bottom
        anchors.topMargin: theme.wide ? 0 : 4
        anchors.bottom: parent.bottom; clip: true; pixelAligned: true
        contentWidth: width; contentHeight: stack.height + theme.pad
        boundsBehavior: Flickable.StopAtBounds
        Column {
            id: stack
            width: scroll.width
            spacing: theme.gap
            transform: Translate { id: groupOffset }
            NumberAnimation {
                id: enterGroup; target: groupOffset; property: "y"
                from: theme.wide ? 8 : 5; to: 0; duration: 200; easing.type: Easing.OutCubic
            }
            Item {
                width: parent.width
                height: theme.wide ? 106 : 66
                visible: app.group === 0
                Pressable {
                    id: lead
                    objectName: "openDaily"
                    width: Math.round(parent.width * (theme.wide ? 0.45 : 0.535))
                    height: parent.height
                    fill: theme.accentTint; pressedFill: theme.accentLine
                    border.color: theme.accentLine
                    clip: true
                    accessibleName: "阅读每日简报"
                    onClicked: app.openEntry(Catalog.byPath("60s"))
                    Glyph {
                        kind: "dial"
                        id: clockFace
                        width: theme.wide ? 79 : 53; height: width
                        anchors.right: parent.right; anchors.rightMargin: theme.wide ? 10 : 5
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Column {
                        x: theme.wide ? 15 : 9
                        width: Math.max(0, clockFace.x - x - theme.gap)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: theme.wide ? 2 : 1
                        Label { width: parent.width; text: app.previewDate; visible: !!text; color: theme.accent
                            font.pixelSize: theme.small; font.letterSpacing: 0.5 }
                        Label { width: parent.width; text: "每日简报"; font.pixelSize: theme.wide ? 24 : 18; font.weight: Font.Bold }
                        Label { width: parent.width; text: app.previewTitle || "每天 60 秒读懂世界"; color: theme.text
                            wrapMode: Text.Wrap; maximumLineCount: theme.wide ? 2 : 1; font.pixelSize: theme.wide ? 13 : 10 }
                    }
                }
                Grid {
                    x: lead.width + theme.gap
                    width: parent.width - x; height: parent.height
                    columns: theme.wide ? 2 : 1
                    rowSpacing: theme.gap; columnSpacing: theme.gap
                    Repeater {
                        model: theme.wide ? home.shortcuts : home.shortcuts.slice(0, 2)
                        Tile {
                            entry: modelData; tinted: true
                            width: Math.floor((parent.width - (parent.columns - 1) * theme.gap) / parent.columns)
                            height: (parent.height - theme.gap) / 2
                            onClicked: entry.path === "@hot" ? app.chooseGroup(2) : app.openEntry(entry)
                        }
                    }
                }
            }
            Grid {
                width: parent.width; columns: home.columns
                columnSpacing: theme.gap; rowSpacing: theme.gap
                Repeater {
                    model: Catalog.inGroup(app.group)
                    Tile {
                        entry: modelData
                        width: home.columnWidth; height: theme.wide ? 54 : (app.group === 0 ? 36 : 42)
                        onClicked: app.openEntry(entry)
                    }
                }
            }
        }
    }
    ScrollMark { view: scroll }
}
