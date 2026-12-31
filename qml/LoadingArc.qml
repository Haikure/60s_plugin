import QtQuick 2.12

Canvas {
    id: arc
    objectName: "loadingArc"
    property color ink
    property real head: 0
    property real tail: 0
    property real turn: 0
    property int cycle: 0
    readonly property real sweep: Math.max(10, head - tail)
    rotation: (cycle * 216 + turn + tail) % 360
    smooth: true
    antialiasing: true
    layer.enabled: true
    layer.smooth: true
    layer.mipmap: true
    onSweepChanged: requestPaint()
    onInkChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onAvailableChanged: if (available) requestPaint()
    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        if (!width || !height) return
        var size = Math.min(width, height)
        ctx.lineWidth = size / 12
        ctx.lineCap = "round"
        ctx.strokeStyle = ink
        ctx.beginPath()
        ctx.arc(width / 2, height / 2, size * 3 / 8, -Math.PI / 2, (sweep - 90) * Math.PI / 180, false)
        ctx.stroke()
    }
    // The same growing and catching arc as BiliPocket, video_plugin and market_plugin.
    SequentialAnimation {
        running: arc.visible
        loops: Animation.Infinite
        PropertyAction { target: arc; property: "head"; value: 0 }
        PropertyAction { target: arc; property: "tail"; value: 0 }
        ParallelAnimation {
            NumberAnimation { target: arc; property: "turn"; from: 0; to: 286; duration: 1332 }
            SequentialAnimation {
                NumberAnimation {
                    target: arc; property: "head"; from: 0; to: 290; duration: 666
                    easing.type: Easing.Bezier; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1]
                }
                NumberAnimation {
                    target: arc; property: "tail"; from: 0; to: 290; duration: 666
                    easing.type: Easing.Bezier; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1]
                }
            }
        }
        ScriptAction { script: arc.cycle = (arc.cycle + 1) % 5 }
    }
}
