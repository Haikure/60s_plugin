import QtQuick 2.15

Rectangle {
    id: table
    property var fields: []
    property var records: []
    property CollapsibleTableBar controlsBar
    property bool doubleLine: false
    property string emptyText: "暂无记录"
    function toBeginning() { grid.positionViewAtBeginning() }
    radius: theme.radius; color: theme.panel; clip: true
    TableLine {
        id: header
        width: parent.width; height: theme.wide ? 28 : 19
        heading: true; fields: table.fields
    }
    ListView {
        id: grid
        objectName: "tableRows"
        anchors.top: header.bottom; anchors.bottom: parent.bottom; width: parent.width
        model: table.records.length
        clip: true; pixelAligned: true; reuseItems: true
        boundsBehavior: Flickable.StopAtBounds
        readonly property bool atTop: atYBeginning
        onAtTopChanged: {
            if (atTop && table.controlsBar)
                table.controlsBar.collapsed = false
        }
        delegate: TableLine {
            width: grid.width; height: table.doubleLine ? (theme.wide ? 43 : 33) : (theme.wide ? 36 : 26)
            rowIndex: index; record: table.records[index] || ({}); fields: table.fields
        }
    }
    Item {
        anchors.fill: grid
        visible: !!table.controlsBar
        // Use scene coordinates because the table moves as its toolbar slides.
        PointHandler {
            target: null
            onPointChanged: {
                if (!active) return
                var dy = point.scenePosition.y - point.scenePressPosition.y
                var dx = point.scenePosition.x - point.scenePressPosition.x
                if (Math.abs(dy) <= Math.max(Qt.styleHints.startDragDistance, Math.abs(dx))) return
                if (dy < 0) table.controlsBar.collapsed = true
                else if (grid.atYBeginning) table.controlsBar.collapsed = false
            }
        }
    }
    Label {
        anchors.centerIn: grid; visible: !table.records.length
        text: table.emptyText; font.pixelSize: theme.small; color: theme.muted
    }
    ScrollMark { view: grid }
}
