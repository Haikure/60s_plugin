import QtQuick 2.12

Item {
    property bool active: false
    anchors.fill: parent
    enabled: active
    visible: active
}
