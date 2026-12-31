import QtQuick 2.12

Item {
    id: bar
    objectName: "tableControls"
    default property alias content: controls.data
    property int controlHeight
    property bool collapsed: false
    property real exposure: collapsed ? 0 : 1
    readonly property int gripHeight: theme.wide ? 6 : 5
    width: parent.width
    height: gripHeight + (controlHeight + theme.gap - gripHeight) * exposure
    z: 1

    Behavior on exposure {
        NumberAnimation { duration: theme.motion; easing.type: Easing.OutCubic }
    }
    Item {
        anchors.fill: parent
        clip: true
        Item {
            id: controls
            width: bar.width; height: bar.controlHeight
            y: (bar.exposure - 1) * height
            opacity: bar.exposure
            enabled: !bar.collapsed
            visible: opacity > 0
        }
    }
    MouseArea {
        id: grip
        objectName: "tableGrip"
        width: bar.width
        height: Math.max(bar.height, theme.wide ? 18 : 14)
        visible: bar.exposure < 1
        enabled: bar.collapsed
        property real pressY
        onPressed: pressY = mouse.y
        onPositionChanged: if (pressed && mouse.y - pressY >= Qt.styleHints.startDragDistance) bar.collapsed = false
        onClicked: bar.collapsed = false
        Accessible.role: Accessible.Button
        Accessible.name: "展开工具栏"
        Accessible.onPressAction: bar.collapsed = false
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((bar.height - height) / 2)
            width: theme.wide ? 42 : 32; height: 3; radius: height / 2
            color: "#dce2e5"; opacity: (1 - bar.exposure) * 0.72
        }
    }
}
