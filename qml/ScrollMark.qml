import QtQuick 2.12

Rectangle {
    property Flickable view
    anchors.right: parent.right
    width: theme.wide ? 3 : 2
    radius: width / 2
    height: view ? Math.max(10, view.height * view.visibleArea.heightRatio) : 0
    y: view ? view.y + Math.max(0, Math.min(view.height - height, view.visibleArea.yPosition * view.height)) : 0
    color: theme.faint
    opacity: view && view.contentHeight > view.height && view.moving ? 0.8 : 0
    Behavior on opacity { NumberAnimation { duration: 170 } }
}
