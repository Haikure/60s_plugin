import QtQuick 2.12

Rectangle {
    id: surface
    property color fill: theme.panel
    property color pressedFill: theme.raised
    property string accessibleName
    readonly property bool pressed: hit.pressed
    signal clicked()
    radius: theme.radius
    color: hit.pressed ? pressedFill : fill
    scale: hit.pressed ? (width > 100 ? 0.978 : 0.94) : 1
    opacity: enabled ? 1 : 0.55
    Behavior on color { ColorAnimation { duration: 95 } }
    Behavior on scale { NumberAnimation { duration: theme.fast; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button
    Accessible.name: accessibleName
    Accessible.onPressAction: if (enabled) clicked()
    MouseArea { id: hit; anchors.fill: parent; onClicked: surface.clicked() }
}
