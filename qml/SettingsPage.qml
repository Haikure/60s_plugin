import QtQuick 2.12
import "Catalog.js" as Catalog

PageSurface {
    id: settingsPage
    property bool manual: false
    property string locationMessage
    property bool locating: false

    function reset() {
        sourceField.value = app.prefs.source
        cityField.value = app.prefs.city
        provinceField.value = app.prefs.province
        manual = app.prefs.manual
        locating = false
        locationMessage = app.placeText(app.detected) || "使用哔哩哔哩 IP 属地"
        scroll.contentY = 0
    }
    function save() {
        var base = Catalog.sourceRoot(sourceField.value)
        if (!base) { app.notify("请输入有效的 HTTP(S) 实例根地址或 /v3 地址"); return }
        if (manual && !cityField.value.trim()) { app.notify("请填写城市名称"); return }
        app.savePreferences(base, manual, cityField.value.trim(), provinceField.value.trim())
    }
    function locate() {
        locating = true
        locationMessage = "正在获取属地…"
        app.locate(true, function(error, place) {
            locating = false
            locationMessage = error || app.placeText(place)
        })
    }
    Flickable {
        id: scroll
        objectName: "settingsScroll"
        anchors.fill: parent; anchors.leftMargin: theme.pad; anchors.rightMargin: theme.pad
        clip: true; boundsBehavior: Flickable.StopAtBounds
        contentWidth: width; contentHeight: grid.height + theme.pad
        Grid {
            id: grid
            width: parent.width; columns: theme.wide ? 2 : 1; spacing: theme.gap
            readonly property int cardWidth: Math.floor((width - (columns - 1) * spacing) / columns)
            Rectangle {
                width: grid.cardWidth; height: sourceBox.height + 2 * theme.pad
                color: theme.panel; radius: theme.radius
                Column {
                    id: sourceBox
                    x: theme.pad; y: theme.pad; width: parent.width - 2 * x; spacing: theme.gap
                    Label { text: "数据源"; font.pixelSize: theme.title; font.weight: Font.DemiBold }
                    Field { id: sourceField; width: parent.width; caption: "60s 公共实例"; hint: Catalog.defaultSource }
                    Action { kind: "refresh-cw"; label: "恢复默认来源"; onClicked: sourceField.value = Catalog.defaultSource }
                }
            }
            Rectangle {
                width: grid.cardWidth; height: placeBox.height + 2 * theme.pad
                color: theme.panel; radius: theme.radius
                Column {
                    id: placeBox
                    x: theme.pad; y: theme.pad; width: parent.width - 2 * x; spacing: theme.gap
                    Row {
                        height: theme.control; spacing: theme.gap
                        Label { height: parent.height; text: "位置"; font.pixelSize: theme.title; font.weight: Font.DemiBold }
                        Action { label: "自动"; objectName: "modeAuto"; selected: !settingsPage.manual; onClicked: settingsPage.manual = false }
                        Action { label: "手动"; objectName: "modeManual"; selected: settingsPage.manual
                            onClicked: { if (settingsPage.locating) { app.cancelRequest(); settingsPage.locating = false }
                                settingsPage.manual = true } }
                    }
                    Label { width: parent.width; visible: !settingsPage.manual; text: settingsPage.locationMessage
                        font.pixelSize: theme.small; color: theme.muted; wrapMode: Text.Wrap }
                    Action { visible: !settingsPage.manual; kind: "map-pin"; label: "获取当前位置"
                        enabled: !settingsPage.locating; onClicked: settingsPage.locate() }
                    Field { id: cityField; visible: settingsPage.manual; width: parent.width; caption: "城市"; hint: "例如 杭州" }
                    Field { id: provinceField; visible: settingsPage.manual; width: parent.width; caption: "省份 · 油价地区"; hint: "例如 浙江，留空按城市查询" }
                }
            }
        }
    }
    ScrollMark { view: scroll }
}
