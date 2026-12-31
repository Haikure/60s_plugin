import QtQuick 2.12

Item {
    id: page
    objectName: "medalPage"
    readonly property var standings: {
        var teams = payload.items || [], previous = null, place = 0
        return teams.map(function(team, i) {
            if (!previous || team.gold !== previous.gold || team.silver !== previous.silver || team.bronze !== previous.bronze)
                place = i + 1
            previous = team
            return {rank:place, name:team.name, code:team.code, gold:team.gold, silver:team.silver,
                    bronze:team.bronze, total:team.total}
        })
    }
    CollapsibleTableBar {
        id: toolbar
        controlHeight: title.implicitHeight
        SectionHeading {
            id: title; width: parent.width; icon: "medal"; ink: "#edc489"
            title: (payload.event || {}).name || "奖牌榜"; note: page.standings.length + " 支代表团"
        }
    }
    ReportTable {
        controlsBar: toolbar
        anchors.top: toolbar.bottom; anchors.bottom: parent.bottom; width: parent.width
        records: page.standings; doubleLine: theme.wide
        fields: [
            {key:"rank", title:"排名", share:0.12},
            {key:"name", sub:theme.wide ? "code" : "", title:"代表团", share:0.36, strong:true},
            {key:"gold", title:"金", share:0.12, right:true, ink:"#edc489"},
            {key:"silver", title:"银", share:0.12, right:true, ink:"#c2d1dd"},
            {key:"bronze", title:"铜", share:0.12, right:true, ink:"#e1a785"},
            {key:"total", title:"总数", share:0.16, right:true, strong:true}
        ]
    }
}
