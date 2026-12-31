import QtQuick 2.12

PageSurface {
    id: form
    function reset() {
        for (var i = 0; i < inputs.count; ++i) {
            var field = inputs.itemAt(i)
            if (field) field.value = String(app.params[field.key] || "")
        }
        scroll.contentY = 0
    }
    function parameters() {
        var values = {}
        for (var i = 0; i < inputs.count; ++i) {
            var field = inputs.itemAt(i)
            values[field.key] = field.value.trim()
        }
        return values
    }
    Flickable {
        id: scroll
        anchors.fill: parent; anchors.leftMargin: theme.pad; anchors.rightMargin: theme.pad
        clip: true; boundsBehavior: Flickable.StopAtBounds
        contentWidth: width; contentHeight: box.height + theme.pad
        Rectangle {
            id: box
            width: scroll.width; height: fields.height + theme.pad * 2
            radius: theme.radius; color: theme.panel
            Grid {
                id: fields
                x: theme.pad; y: theme.pad; width: parent.width - 2 * x
                columns: theme.wide && app.entry.fields.length > 1 ? 2 : 1
                spacing: theme.gap
                Repeater {
                    id: inputs
                    model: app.entry.fields
                    Field {
                        readonly property string key: modelData.key
                        width: (fields.width - (fields.columns - 1) * fields.spacing) / fields.columns
                        caption: modelData.label; hint: modelData.hint
                        onEdited: app.notice = ""
                    }
                }
            }
        }
    }
    ScrollMark { view: scroll }
}
