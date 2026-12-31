import QtQuick 2.12

Item {
    id: page
    objectName: "goldPage"
    readonly property var groups: [
        {key:"metals", title:"贵金属", icon:"coins"}, {key:"stores", title:"金店", icon:"store"},
        {key:"banks", title:"银行", icon:"landmark"}, {key:"recycle", title:"回收", icon:"recycle"}
    ]
    property int section: 0
    readonly property var quotes: payload[groups[section].key] || []
    readonly property var columns: {
        var gold = "#edc489"
        if (section === 0) return [
            {key:"name", title:"品种", share:0.29},
            {key:"todayPrice", sub:"unit", title:"现价", share:0.23, right:true, strong:true, ink:gold},
            {key:"sellPrice", title:"卖价", share:0.16, right:true},
            {key:"highPrice", title:"最高", share:0.16, right:true},
            {key:"lowPrice", title:"最低", share:0.16, right:true}
        ]
        return [
            {key:["", "brand", "bank", "type"][section], title:groups[section].title, share:0.36},
            {key:section === 3 ? "purity" : "product", title:section === 3 ? "纯度" : "产品", share:0.33},
            {key:"priceText", title:"报价", share:0.31, right:true, strong:true, ink:gold}
        ]
    }
    CollapsibleTableBar {
        id: toolbar
        controlHeight: theme.control
        Row {
            id: tabs; spacing: theme.gap; height: parent.height; width: parent.width
            Repeater {
                model: page.groups.length
                Action {
                    objectName: "goldTab-" + index
                    width: Math.floor((tabs.width - 3 * tabs.spacing) / 4)
                    label: page.groups[index].title; kind: page.groups[index].icon
                    selected: page.section === index
                    onClicked: if (page.section !== index) { page.section = index; prices.toBeginning() }
                }
            }
        }
    }
    ReportTable {
        id: prices
        controlsBar: toolbar
        anchors.top: toolbar.bottom; anchors.bottom: parent.bottom; width: parent.width
        fields: page.columns; records: page.quotes; doubleLine: page.section === 0
        emptyText: "暂无" + page.groups[page.section].title + "报价"
    }
}
