import QtQuick 2.12

Item {
    id: header
    readonly property bool home: app.page === "home"
    readonly property bool feed: app.page === "feed"
    width: parent.width
    height: theme.header
    Item {
        id: bar
        width: parent.width; height: theme.header
        Action { id: goBack; x: theme.pad; anchors.verticalCenter: parent.verticalCenter
            objectName: "back"; kind: "chevron-left"; accessibleName: "返回"; onClicked: app.back() }
        Row {
            id: brand
            visible: header.home; spacing: theme.wide ? 6 : 4
            x: goBack.x + goBack.width + theme.gap
            anchors.verticalCenter: parent.verticalCenter
            Glyph { kind: "alarm-clock"; ink: theme.accent; width: theme.wide ? 25 : 18; anchors.verticalCenter: parent.verticalCenter }
            Label { text: "60s"; font.pixelSize: theme.wide ? 25 : 19; font.weight: Font.Bold; font.letterSpacing: -0.8 }
        }
        Label {
            id: pageTitle
            visible: !header.home
            x: goBack.x + goBack.width + theme.gap
            width: Math.max(0, Math.min(implicitWidth, actions.x - x - theme.gap))
            anchors.verticalCenter: parent.verticalCenter
            text: app.page === "settings" ? "设置" : app.page === "link" && app.linkReturn !== "form" ? "原文二维码" : app.entry.title
            font.pixelSize: theme.title; font.weight: Font.DemiBold
        }
        Label {
            visible: (header.feed || app.page === "reader") && !!text
            x: pageTitle.x + pageTitle.width + theme.gap
            width: Math.max(0, actions.x - x - theme.gap)
            anchors.verticalCenter: parent.verticalCenter
            text: app.report ? app.report.headerStamp : app.stamp; font.pixelSize: theme.small; color: theme.muted
        }
        Row {
            id: actions
            anchors.right: parent.right; anchors.rightMargin: theme.pad; anchors.verticalCenter: parent.verticalCenter
            spacing: theme.gap
            Glyph { visible: header.home && theme.wide; kind: "calendar-days"; width: 15; ink: theme.muted; anchors.verticalCenter: parent.verticalCenter }
            Label { visible: header.home; height: theme.control; text: app.todayLabel; color: theme.muted; font.pixelSize: theme.small }
            Action { visible: header.home; kind: "settings"; accessibleName: "设置"; objectName: "settingsButton"; onClicked: app.openSettings() }
            Action { visible: header.feed && !!app.entry.fields.length; kind: "pencil-line"
                label: app.entry.fields.length && app.entry.fields[0].key === "date" ? "日期" : "参数"
                objectName: "editQuery"; onClicked: app.openForm("feed") }
            Action { visible: header.feed; busy: !!app.phase; enabled: !busy; kind: "refresh-cw"
                label: app.entry.random ? "换一条" : ""; accessibleName: label || "刷新"
                objectName: "refresh"; onClicked: app.reload(true) }
            Action { visible: app.page === "settings"; primary: true; label: "保存"; kind: "check"; objectName: "save"; onClicked: settingsScreen.save() }
            Action { visible: app.page === "form"; primary: true; label: app.entry.path === "qrcode" ? "生成" : "查询"
                kind: app.entry.path === "qrcode" ? "qr-code" : "search"; objectName: "submit"; onClicked: app.submitForm() }
        }
    }
    Rectangle {
        visible: theme.wide; anchors.bottom: parent.bottom
        x: theme.pad; width: parent.width - 2 * x; height: 1; color: theme.line; opacity: 0.5
    }
}
