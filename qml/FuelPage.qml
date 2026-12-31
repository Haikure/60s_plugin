import QtQuick 2.12

Item {
    id: page
    objectName: "fuelPage"
    readonly property var prices: payload.items || []
    readonly property var trend: payload.trend || null
    readonly property string direction: trend ? trend.direction || "" : ""
    readonly property color trendInk: direction === "上调" ? "#ffc488" : theme.accent
    function priceText(item) {
        if (item.price !== undefined && item.price !== null && item.price !== "" && isFinite(Number(item.price)))
            return Number(item.price).toFixed(2)
        return String(item.priceText || "—").replace(/\s*元\s*\/\s*升\s*$/, "")
    }

    Flickable {
        id: scroll
        objectName: "fuelScroll"
        anchors.fill: parent; clip: true; pixelAligned: true; boundsBehavior: Flickable.StopAtBounds
        contentWidth: width; contentHeight: content.height + theme.gap
        Column {
            id: content
            width: scroll.width; spacing: theme.gap
            SectionHeading {
                width: parent.width; title: (payload.region || "") + "成品油零售价"
                icon: "map-pin"; note: "元 / 升"
            }
            Grid {
                id: quotes
                width: parent.width; visible: page.prices.length > 0
                columns: Math.max(1, Math.min(page.prices.length, theme.wide ? 4 : 2)); spacing: theme.gap
                Repeater {
                    model: page.prices.length
                    Rectangle {
                        id: card
                        readonly property var quote: page.prices[index] || ({})
                        readonly property bool regular: /92/.test(quote.name || "")
                        readonly property bool diesel: /柴/.test(quote.name || "")
                        width: Math.floor((quotes.width - (quotes.columns - 1) * quotes.spacing) / quotes.columns)
                        height: theme.wide ? 73 : 40; radius: theme.radius
                        color: regular ? theme.accentTint : theme.panel
                        border.color: regular ? theme.accentLine : "transparent"
                        Glyph {
                            id: pump; x: theme.wide ? 11 : 6; y: theme.wide ? 10 : 6
                            kind: card.diesel ? "droplet" : "fuel"; ink: card.diesel ? "#ffc488" : theme.accent
                            width: theme.wide ? 18 : 13
                        }
                        Label {
                            anchors.left: pump.right; anchors.leftMargin: theme.gap; anchors.right: parent.right
                            anchors.rightMargin: theme.gap; anchors.verticalCenter: pump.verticalCenter
                            text: card.quote.name || "—"; font.pixelSize: theme.wide ? 15 : 12; color: theme.muted
                        }
                        Label {
                            anchors.right: parent.right; anchors.rightMargin: theme.wide ? 12 : 7
                            anchors.bottom: parent.bottom; anchors.bottomMargin: theme.wide ? 4 : 0
                            text: page.priceText(card.quote); font.pixelSize: theme.wide ? 30 : 20; font.weight: Font.DemiBold
                        }
                    }
                }
            }
            Rectangle {
                id: outlook
                visible: !!page.trend
                width: parent.width; height: outlookBody.height + 2 * theme.pad
                radius: theme.radius; color: theme.panel
                Column {
                    id: outlookBody
                    x: theme.pad; y: theme.pad; width: parent.width - 2 * x; spacing: theme.wide ? 5 : 3
                    SectionHeading {
                        width: parent.width; icon: "calendar-clock"; title: "下次调价预测"
                        note: page.trend ? (page.trend.nextAdjustmentText || page.trend.nextAdjustment || "") : ""
                    }
                    Rectangle { width: parent.width; height: 1; color: theme.line }
                    Row {
                        width: parent.width; spacing: theme.gap
                        Glyph {
                            anchors.verticalCenter: parent.verticalCenter; ink: page.trendInk
                            kind: page.direction === "上调" ? "trending-up" : page.direction === "下调" ? "trending-down" : "minus"
                        }
                        Label {
                            text: page.direction ? "预计" + page.direction : "调价预告"
                            font.pixelSize: theme.wide ? 20 : 14; font.weight: Font.DemiBold; color: page.trendInk
                        }
                    }
                    Label {
                        width: parent.width
                        text: page.trend ? [page.trend.changeTonText, page.trend.changeLiterText].filter(Boolean).join("   ·   ") : ""
                        visible: !!text; font.pixelSize: theme.body; wrapMode: Text.Wrap
                    }
                    Label {
                        width: parent.width
                        text: page.trend && !page.trend.changeTonText && !page.trend.changeLiterText ? (page.trend.description || "") : ""
                        visible: !!text; color: theme.muted; wrapMode: Text.Wrap; font.pixelSize: theme.small
                    }
                }
            }
            Action {
                visible: /^https?:\/\//i.test(payload.url || "")
                kind: "qr-code"; label: "报价来源"; onClicked: app.showLink(payload.url)
            }
        }
    }
    ScrollMark { view: scroll }
}
