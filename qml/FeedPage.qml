import QtQuick 2.15

PageSurface {
    id: feed
    readonly property bool single: app.rows.length === 1
    readonly property bool showReader: single || theme.wide || app.page === "reader"
    readonly property bool showList: !single && (theme.wide || app.page !== "reader")
    HeadlineModel { id: titles }

    function updateHeadlines(records, keepPosition) {
        var atStart = headlines.atYBeginning
        var moving = headlines.moving
        var anchorKey = ""
        var offset = 0
        if (keepPosition && !atStart && !moving) {
            var index = headlines.indexAt(1, headlines.contentY + headlines.spacing)
            var first = index < 0 ? null : headlines.itemAtIndex(index)
            if (first) {
                anchorKey = titles.get(index).articleKey
                offset = headlines.contentY - first.y
            }
        }
        if (!titles.update(records)) return
        headlines.forceLayout()
        if (keepPosition && moving) return
        if (!keepPosition || atStart) {
            headlines.positionViewAtBeginning()
        } else if (anchorKey) {
            var target = titles.indexOfKey(anchorKey, 0)
            if (target < 0) return
            headlines.positionViewAtIndex(target, ListView.Beginning)
            var item = headlines.itemAtIndex(target)
            if (item) {
                var bottom = headlines.originY + Math.max(0, headlines.contentHeight - headlines.height)
                headlines.contentY = Math.max(headlines.originY, Math.min(bottom, item.y + offset))
            }
        }
    }
    Item {
        id: body
        anchors.fill: parent; anchors.leftMargin: theme.pad; anchors.rightMargin: theme.pad; anchors.bottomMargin: theme.gap
        visible: app.rows.length > 0
        ListView {
            id: headlines
            objectName: "headlines"
            visible: feed.showList
            width: theme.wide ? Math.floor((body.width - theme.gap) * 0.45) : body.width
            height: parent.height; clip: true; spacing: theme.gap
            boundsBehavior: Flickable.StopAtBounds
            pixelAligned: true
            reuseItems: true
            cacheBuffer: Math.max(0, Math.ceil(height * 2))
            model: titles
            delegate: Pressable {
                id: line
                objectName: "headline-" + index
                readonly property bool chosen: theme.wide && app.selected === index
                readonly property color tone: app.accent
                width: headlines.width; height: Math.max(theme.wide ? 44 : 33, heading.implicitHeight + (theme.wide ? 17 : 10))
                accessibleName: model.headline
                fill: chosen ? app.tint : theme.panel
                border.color: chosen ? Qt.darker(tone, 1.55) : "transparent"
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter; x: 1
                    width: 2; height: parent.height / 2; radius: 1
                    visible: line.chosen; color: line.tone
                }
                Rectangle {
                    x: theme.wide ? 10 : 6; anchors.verticalCenter: parent.verticalCenter
                    width: theme.wide ? 27 : 21; height: theme.wide ? 22 : 18
                    radius: 5; color: index < 3 ? app.tint : "transparent"
                    Label {
                        anchors.centerIn: parent; color: index < 3 || line.chosen ? line.tone : theme.faint
                        text: index + 1; font.pixelSize: theme.small; font.weight: Font.DemiBold
                    }
                }
                Label {
                    id: heading
                    x: theme.wide ? 46 : 34; width: parent.width - x - (theme.wide ? 11 : 20)
                    anchors.verticalCenter: parent.verticalCenter
                    text: model.headline; font.weight: Font.Medium
                    font.pixelSize: theme.body; wrapMode: Text.Wrap; maximumLineCount: 2
                }
                Glyph { visible: !theme.wide; width: 12; anchors.right: parent.right; anchors.rightMargin: 5
                    anchors.verticalCenter: parent.verticalCenter; kind: "chevron-right"; ink: theme.faint }
                onClicked: app.selectRow(index)
            }
        }
        ReaderPane {
            visible: feed.showReader
            x: feed.showList && theme.wide ? headlines.width + theme.gap : 0
            width: parent.width - x; height: parent.height
            record: app.selectedRecord
            contextLabel: app.rows.length > 1 ? (app.selected + 1) + " / " + app.rows.length : ""
        }
        ScrollMark { view: headlines; visible: headlines.visible; anchors.right: headlines.right }
    }
    Loader {
        id: reportView
        objectName: "reportView"
        anchors.fill: body
        readonly property var payload: app.report ? app.report.data : ({})
        source: app.report ? app.report.view : ""
        transform: Translate { id: reportOffset }
        onLoaded: arrive.restart()
        NumberAnimation {
            id: arrive; target: reportOffset; property: "y"
            from: theme.wide ? 9 : 5; to: 0; duration: theme.motion; easing.type: Easing.OutCubic
        }
    }
    StatusPane {
        anchors.fill: parent; visible: !app.hasContent
        loading: !!app.phase
        message: app.phase || app.error || "暂无内容"
        canRetry: !loading
        canConfigure: !loading && !!app.error
        onRetry: app.reload(true)
    }
}
