import QtQuick 2.15
import "Forecast.js" as Forecast

Item {
    id: page
    objectName: "weatherPage"
    readonly property var weather: payload.weather || ({})
    readonly property var place: payload.location || ({})
    readonly property var air: payload.airQuality || null
    readonly property var days: payload.dailyForecast || []
    readonly property var hours: payload.hourlyForecast || []
    readonly property var alerts: payload.alerts || []
    readonly property var indices: payload.lifeIndices || []
    readonly property var metrics: Forecast.metrics(weather, air)
    property bool indicesOpen: false

    Flickable {
        id: scroll
        objectName: "weatherScroll"
        anchors.fill: parent; clip: true; pixelAligned: true
        flickableDirection: Flickable.VerticalFlick; boundsBehavior: Flickable.StopAtBounds
        contentWidth: width; contentHeight: sections.height + theme.gap
        Column {
            id: sections
            width: scroll.width; spacing: theme.gap
            Label {
                objectName: "refreshTimeLabel"
                width: parent.width
                visible: !!(app.report && app.report.refreshedAt)
                text: visible ? "上次刷新 " + Qt.formatDateTime(new Date(app.report.refreshedAt), "yyyy-MM-dd HH:mm:ss") : ""
                font.pixelSize: theme.small; color: theme.muted
            }
            Item {
                width: parent.width; height: theme.wide ? 156 : 110
                Rectangle {
                    id: nowCard
                    objectName: "weatherCurrent"
                    width: page.days.length ? Math.round(parent.width * (theme.wide ? 0.235 : 0.29)) : parent.width
                    height: parent.height; radius: theme.radius
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#2d4660" }
                        GradientStop { position: 1; color: "#1d2d3d" }
                    }
                    border.color: theme.accentLine
                    readonly property int inset: theme.wide ? 13 : 7
                    Glyph {
                        id: pin
                        x: nowCard.inset; y: nowCard.inset; kind: "map-pin"; ink: theme.accent; width: theme.wide ? 16 : 11
                    }
                    Label {
                        anchors.left: pin.right; anchors.leftMargin: 3; anchors.right: parent.right; anchors.rightMargin: nowCard.inset
                        anchors.verticalCenter: pin.verticalCenter
                        text: page.place.county || page.place.city || page.place.name || ""
                        font.weight: Font.DemiBold; font.pixelSize: theme.wide ? 17 : 12
                    }
                    Item {
                        id: liveTemp
                        x: nowCard.inset; y: theme.wide ? 37 : 24
                        width: parent.width - 2 * x; height: theme.wide ? 52 : 32
                        Glyph {
                            id: currentIcon; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            width: theme.wide ? 38 : 21
                            kind: Forecast.icon(page.weather)
                            ink: kind === "sun" || kind === "cloud-sun" ? "#ffc488" : "#b9dafa"
                        }
                        Label {
                            anchors.left: parent.left; anchors.right: currentIcon.left; anchors.verticalCenter: parent.verticalCenter
                            text: Forecast.unit(page.weather.temperature, "°")
                            font.pixelSize: theme.wide ? 48 : 30; minimumPixelSize: theme.wide ? 28 : 19
                            fontSizeMode: Text.Fit; font.weight: Font.DemiBold
                        }
                    }
                    Label {
                        x: nowCard.inset; width: parent.width - 2 * x; anchors.top: liveTemp.bottom
                        text: page.weather.condition || "—"; font.pixelSize: theme.wide ? 20 : 14
                    }
                    Label {
                        x: nowCard.inset; width: parent.width - 2 * x
                        anchors.bottom: parent.bottom; anchors.bottomMargin: nowCard.inset
                        text: page.air && page.air.quality ? "空气 · " + page.air.quality : Forecast.windText(page.weather.wind)
                        font.pixelSize: theme.small; color: "#c8dbeb"; wrapMode: Text.Wrap; maximumLineCount: 2
                    }
                }
                DailyForecast {
                    visible: page.days.length > 0
                    anchors.left: nowCard.right; anchors.leftMargin: theme.gap; anchors.right: parent.right
                    height: parent.height; days: page.days
                }
            }
            Repeater {
                model: page.alerts.length
                Rectangle {
                    readonly property var alert: page.alerts[index] || ({})
                    width: sections.width; height: alertText.height + 2 * theme.gap
                    color: "#352b28"; radius: theme.radius
                    Column {
                        id: alertText
                        x: theme.pad; y: theme.gap; width: parent.width - 2 * x; spacing: 2
                        SectionHeading { width: parent.width; icon: "triangle-alert"; ink: theme.danger
                            title: (alert.type || "") + (alert.level || "") + "预警"; note: String(alert.updated || "").slice(5, 16) }
                        Label { width: parent.width; text: alert.description || ""; wrapMode: Text.Wrap; font.pixelSize: theme.small }
                    }
                }
            }
            SectionHeading { width: parent.width; visible: page.metrics.length > 0; title: "今日详情"; icon: "activity" }
            Grid {
                id: metricsGrid
                width: parent.width; visible: page.metrics.length > 0
                columns: theme.wide ? 6 : 3; spacing: theme.gap
                Repeater {
                    model: page.metrics.length
                    Rectangle {
                        readonly property var metric: page.metrics[index] || ({})
                        width: Math.floor((metricsGrid.width - (metricsGrid.columns - 1) * metricsGrid.spacing) / metricsGrid.columns)
                        height: theme.wide ? 55 : 44; color: theme.panel; radius: theme.radius - 2
                        Glyph {
                            id: metricIcon; x: theme.gap; y: theme.gap
                            width: theme.wide ? 14 : 11; kind: metric.icon || ""; ink: theme.accent
                        }
                        Label {
                            anchors.left: metricIcon.right; anchors.leftMargin: 3; anchors.verticalCenter: metricIcon.verticalCenter
                            text: metric.title || ""; font.pixelSize: theme.small; color: theme.muted
                        }
                        Label {
                            x: theme.gap; width: parent.width - 2 * x
                            anchors.bottom: parent.bottom; anchors.bottomMargin: theme.gap
                            text: metric.value || ""; font.pixelSize: theme.wide ? 15 : 12
                            minimumPixelSize: theme.fine; fontSizeMode: Text.Fit; font.weight: Font.DemiBold
                        }
                    }
                }
            }
            SectionHeading { width: parent.width; visible: page.hours.length > 0; title: "逐时预报"; icon: "clock"; note: page.hours.length + " 小时" }
            Rectangle {
                visible: page.hours.length > 0; width: parent.width; height: theme.wide ? 88 : 69
                radius: theme.radius; color: theme.panel
                ListView {
                    id: hourly
                    objectName: "hourlyScroll"
                    anchors.fill: parent; anchors.margins: 3; clip: true
                    orientation: ListView.Horizontal; boundsBehavior: Flickable.StopAtBounds
                    pixelAligned: true; reuseItems: true; model: page.hours.length
                    delegate: Item {
                        id: hourCell
                        readonly property var hour: page.hours[index] || ({})
                        width: theme.wide ? 84 : 58; height: hourly.height
                        Column {
                            anchors.centerIn: parent; width: parent.width - 3; spacing: theme.wide ? 2 : 0
                            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: hourCell.hour.time || ""
                                font.pixelSize: theme.small; color: theme.muted }
                            Glyph { anchors.horizontalCenter: parent.horizontalCenter; width: theme.wide ? 20 : 16
                                kind: Forecast.icon(hourCell.hour); ink: theme.accent }
                            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter
                                text: Forecast.unit(hourCell.hour.temperature, "°") + " " + (hourCell.hour.condition || "")
                                font.pixelSize: theme.small }
                            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter
                                text: Forecast.windText(hourCell.hour.wind); color: theme.faint; font.pixelSize: theme.fine }
                        }
                    }
                }
            }
            Pressable {
                objectName: "lifeToggle"
                visible: page.indices.length > 0; width: parent.width; height: theme.control
                accessibleName: "生活指数"; onClicked: page.indicesOpen = !page.indicesOpen
                SectionHeading {
                    anchors.left: parent.left; anchors.leftMargin: theme.pad; anchors.right: toggle.left; anchors.rightMargin: theme.gap
                    anchors.verticalCenter: parent.verticalCenter; icon: "leaf"; title: "生活指数"; note: page.indices.length + " 项"
                }
                Glyph { id: toggle; anchors.right: parent.right; anchors.rightMargin: theme.pad; anchors.verticalCenter: parent.verticalCenter
                    kind: page.indicesOpen ? "chevron-up" : "chevron-down"; ink: theme.muted }
            }
            Repeater {
                model: page.indicesOpen ? page.indices.length : 0
                Rectangle {
                    readonly property var entry: page.indices[index] || ({})
                    width: sections.width; height: Math.max(indexTitle.height, desc.height) + 2 * theme.gap
                    radius: theme.radius - 2; color: theme.panel
                    Column {
                        id: indexTitle
                        x: theme.pad; y: theme.gap; width: theme.wide ? 130 : 73
                        Label { width: parent.width; text: entry.name || ""; font.pixelSize: theme.small; color: theme.muted; wrapMode: Text.Wrap }
                        Label { width: parent.width; text: entry.level || ""; font.pixelSize: theme.body; wrapMode: Text.Wrap }
                    }
                    Label {
                        id: desc
                        anchors.left: indexTitle.right; anchors.leftMargin: theme.gap
                        anchors.right: parent.right; anchors.rightMargin: theme.pad; anchors.verticalCenter: parent.verticalCenter
                        text: entry.description || ""; color: theme.muted; font.pixelSize: theme.small; wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
    ScrollMark { view: scroll }
}
