import QtQuick 2.12

Item {
    id: line
    property var fields: []
    property var record: ({})
    property bool heading: false
    property int rowIndex: -1
    readonly property real usable: Math.max(0, width - 2 * theme.pad)
    Rectangle {
        anchors.fill: parent
        color: line.heading ? theme.raised : line.rowIndex % 2 ? Qt.lighter(theme.panel, 1.08) : theme.panel
    }
    Row {
        x: theme.pad; height: parent.height
        Repeater {
            model: line.fields.length
            Item {
                id: cell
                readonly property var field: line.fields[index] || ({})
                readonly property string value: {
                    if (line.heading) return field.title || ""
                    var v = line.record[field.key]
                    return v === undefined || v === null || v === "" ? "—" : String(v)
                }
                readonly property string sub: !line.heading && field.sub ? String(line.record[field.sub] || "") : ""
                width: line.usable * (field.share || 0); height: line.height
                Column {
                    x: cell.field.right ? 3 : 0
                    width: Math.max(0, parent.width - 3); anchors.verticalCenter: parent.verticalCenter
                    Label {
                        width: parent.width; text: cell.value
                        horizontalAlignment: cell.field.right ? Text.AlignRight : Text.AlignLeft
                        font.pixelSize: line.heading ? theme.small : theme.body
                        minimumPixelSize: theme.small; fontSizeMode: Text.HorizontalFit
                        font.weight: cell.field.strong && !line.heading ? Font.DemiBold : Font.Normal
                        color: cell.field.ink || (line.heading ? theme.muted : theme.text)
                    }
                    Label {
                        visible: !!cell.sub; width: parent.width; text: cell.sub; color: theme.muted; font.pixelSize: theme.fine
                        horizontalAlignment: cell.field.right ? Text.AlignRight : Text.AlignLeft
                    }
                }
            }
        }
    }
}
