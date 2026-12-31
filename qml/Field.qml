import QtQuick 2.12

Column {
    id: field
    property string caption
    property string hint
    property alias value: input.text
    signal edited(string value)
    spacing: theme.wide ? 5 : 2
    Label { width: parent.width; text: field.caption; color: theme.muted; font.pixelSize: theme.small }
    Rectangle {
        width: parent.width; height: theme.control
        radius: theme.radius - 2; color: theme.bg
        border.color: input.activeFocus ? theme.accent : theme.line
        Label {
            anchors.fill: input; text: field.hint; color: theme.faint
            visible: !input.text && !input.preeditText; font.pixelSize: input.font.pixelSize
        }
        TextInput {
            id: input
            objectName: "input-" + field.caption
            anchors.fill: parent; anchors.margins: 2; anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            clip: true; selectByMouse: true
            color: theme.text; selectionColor: theme.accentLine; font.family: theme.family
            font.pixelSize: theme.wide ? 15 : 12
            maximumLength: 4096
            onTextEdited: field.edited(text)
            onAccepted: app.forceActiveFocus()
        }
        MouseArea {
            anchors.fill: parent
            enabled: app.hasHostKeyboard
            onClicked: app.editField(field)
        }
    }
    function acceptText(s) {
        input.text = s
        edited(s)
    }
    function focusInput() {
        input.forceActiveFocus()
        Qt.inputMethod.show()
    }
}
