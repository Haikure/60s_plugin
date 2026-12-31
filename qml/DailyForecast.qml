import QtQuick 2.12
import "Forecast.js" as Forecast

Rectangle {
    id: chart
    property var days: []
    property string selectedDate
    readonly property string today: Qt.formatDate(app.today, "yyyy-MM-dd")
    readonly property int selectedIndex: Math.max(0, days.map(function(d) { return d.date }).indexOf(selectedDate))
    readonly property var selectedDay: days[selectedIndex] || null
    readonly property color highInk: "#ffc488"
    readonly property color lowInk: "#8cc5f3"
    readonly property int inset: theme.wide ? 11 : 5
    readonly property real step: Math.max(theme.wide ? 57 : 41, viewport.width / Math.max(1, days.length))
    readonly property var range: Forecast.bounds(days)
    radius: theme.radius
    color: theme.panel
    clip: true

    Item {
        id: cap
        x: chart.inset; y: theme.wide ? 6 : 3
        width: parent.width - 2 * x; height: theme.wide ? 22 : 15
        Label {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            text: chart.days.length + " 日预报"; font.pixelSize: theme.wide ? 15 : 11; font.weight: Font.DemiBold
        }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: theme.wide ? 9 : 4
            Repeater {
                model: 2
                Row {
                    spacing: 3
                    Rectangle { width: theme.wide ? 12 : 7; height: 2; radius: 1
                        color: index ? chart.lowInk : chart.highInk; anchors.verticalCenter: parent.verticalCenter }
                    Label { text: index ? "低温" : "高温"; color: theme.muted; font.pixelSize: theme.fine }
                }
            }
        }
    }
    Flickable {
        id: viewport
        objectName: "dailyScroll"
        anchors.left: cap.left; anchors.right: cap.right; anchors.top: cap.bottom; anchors.bottom: summary.top
        clip: true; pixelAligned: true; boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalFlick
        contentWidth: chart.step * chart.days.length; contentHeight: height
        Item {
            width: viewport.contentWidth; height: viewport.height
            Rectangle {
                x: chart.selectedIndex * chart.step + (theme.wide ? 4 : 1)
                width: chart.step - (theme.wide ? 8 : 2); height: parent.height
                visible: chart.days.length > 0
                color: theme.accentTint; radius: theme.radius - 3
                Behavior on x { NumberAnimation { duration: theme.motion; easing.type: Easing.OutCubic } }
            }
            Canvas {
                id: plot
                objectName: "temperaturePlot"
                y: theme.wide ? 41 : 29
                width: parent.width; height: Math.max(1, parent.height - y)
                readonly property int labelSpace: theme.wide ? 17 : 12
                readonly property var days: chart.days
                readonly property real step: chart.step
                readonly property var range: chart.range
                smooth: true; antialiasing: true
                function pointY(value) {
                    if (range.high === range.low) return height / 2
                    return labelSpace + (range.high - value) / (range.high - range.low) * Math.max(0, height - labelSpace * 2)
                }
                onDaysChanged: requestPaint()
                onStepChanged: requestPaint()
                onRangeChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onAvailableChanged: if (available) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (!days.length || width < 1 || height < 1) return
                    function series(key, ink) {
                        var last = null, points = []
                        ctx.beginPath()
                        for (var i = 0; i < days.length; ++i) {
                            var t = Forecast.number(days[i][key])
                            if (t === null) { last = null; continue }
                            var p = {x: (i + 0.5) * step, y: pointY(t)}
                            if (last) {
                                var middle = (last.x + p.x) / 2
                                ctx.bezierCurveTo(middle, last.y, middle, p.y, p.x, p.y)
                            } else ctx.moveTo(p.x, p.y)
                            points.push(p); last = p
                        }
                        ctx.strokeStyle = ink; ctx.lineWidth = theme.wide ? 2.1 : 1.6; ctx.stroke()
                        ctx.fillStyle = ink
                        points.forEach(function(p) {
                            ctx.beginPath(); ctx.arc(p.x, p.y, theme.wide ? 2.5 : 1.8, 0, Math.PI * 2, false); ctx.fill()
                        })
                    }
                    series("maxTemperature", chart.highInk)
                    series("minTemperature", chart.lowInk)
                }
            }
            Repeater {
                model: chart.days.length
                Item {
                    id: day
                    readonly property var reading: chart.days[index] || ({})
                    readonly property bool chosen: chart.selectedIndex === index
                    x: index * chart.step; width: chart.step; height: parent.height
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: name.implicitWidth + (theme.wide ? 14 : 8); height: theme.wide ? 19 : 14
                        color: day.chosen ? theme.accentTint : "transparent"; radius: height / 2
                        Label {
                            id: name; anchors.centerIn: parent; font.pixelSize: theme.small
                            text: Forecast.dateLabel(day.reading.date, chart.today); color: day.chosen ? theme.accent : theme.muted
                        }
                    }
                    Glyph {
                        y: theme.wide ? 21 : 15; anchors.horizontalCenter: parent.horizontalCenter
                        width: theme.wide ? 19 : 13; kind: Forecast.icon(day.reading.day)
                        ink: kind === "sun" || kind === "cloud-sun" ? chart.highInk : theme.accent
                    }
                    Repeater {
                        model: 2
                        Label {
                            readonly property bool low: index === 1
                            readonly property var temp: Forecast.number(day.reading[low ? "minTemperature" : "maxTemperature"])
                            visible: temp !== null
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: plot.y + plot.pointY(temp) + (low ? 1 : -height - 1)
                            font.pixelSize: theme.fine; font.weight: Font.Medium
                            text: temp !== null ? temp + "°" : ""; color: low ? chart.lowInk : chart.highInk
                        }
                    }
                    Accessible.role: Accessible.Button
                    Accessible.name: day.reading.date + " " + ((day.reading.day || {}).condition || "") + " 最高" +
                                     Forecast.unit(day.reading.maxTemperature, "°") + " 最低" + Forecast.unit(day.reading.minTemperature, "°")
                    Accessible.onPressAction: chart.selectedDate = day.reading.date
                    MouseArea { anchors.fill: parent; onClicked: chart.selectedDate = day.reading.date }
                }
            }
        }
    }
    Label {
        id: summary
        anchors.left: cap.left; anchors.right: cap.right; anchors.bottom: parent.bottom
        height: theme.wide ? 24 : 16
        color: theme.muted; font.pixelSize: theme.fine
        text: {
            var d = chart.selectedDay
            if (!d) return ""
            var day = d.day || {}, night = d.night || {}
            var parts = [String(d.date || "").slice(5).replace("-", "/"),
                         day.condition ? "白天 " + day.condition : "", night.condition ? "夜间 " + night.condition : ""]
            if (theme.wide) parts.push(Forecast.windText(day.wind))
            return parts.filter(Boolean).join("   ")
        }
    }
}
