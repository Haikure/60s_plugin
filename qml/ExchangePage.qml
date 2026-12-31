import QtQuick 2.12

Item {
    id: page
    objectName: "exchangePage"
    readonly property string base: payload.base || ""
    property string filterText: ""
    readonly property var records: {
        var rates = payload.rates || []
        var term = filterText.trim().toUpperCase()
        return term ? rates.filter(function(r) { return String(r.currency).indexOf(term) >= 0 }) : rates
    }
    CollapsibleTableBar {
        id: toolbar
        controlHeight: theme.wide ? 57 : 45
        Rectangle {
            width: parent.width; height: parent.height
            radius: theme.radius; color: theme.accentTint; border.color: theme.accentLine
            Glyph { id: exchangeIcon; x: theme.pad; anchors.verticalCenter: parent.verticalCenter
                kind: "arrow-right-left"; width: theme.wide ? 26 : 19; ink: theme.accent }
            Column {
                anchors.left: exchangeIcon.right; anchors.leftMargin: theme.gap; anchors.verticalCenter: parent.verticalCenter
                Label { text: "基准金额"; font.pixelSize: theme.small; color: theme.accent }
                Label { text: "1 " + page.base; font.pixelSize: theme.wide ? 22 : 16; font.weight: Font.DemiBold }
            }
            Field {
                id: filter
                width: Math.round(parent.width * (theme.wide ? 0.38 : 0.46))
                anchors.right: parent.right; anchors.rightMargin: theme.pad; anchors.verticalCenter: parent.verticalCenter
                caption: "查找币种"; hint: "输入代码，如 USD"
                onValueChanged: { page.filterText = value; if (table) table.toBeginning() }
            }
        }
    }
    ReportTable {
        id: table
        controlsBar: toolbar
        anchors.top: toolbar.bottom; anchors.bottom: parent.bottom; width: parent.width
        fields: [{key:"currency", title:"目标币种", share:0.43, strong:true},
                 {key:"rate", title:"1 " + page.base + " 可兑换", share:0.57, right:true, ink:theme.accent}]
        records: page.records; emptyText: "没有匹配的币种"
    }
}
