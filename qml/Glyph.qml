import QtQuick 2.12
import "Glyphs.js" as Draw

Image {
    id: glyph
    property string kind: "newspaper"
    property color ink: theme.text
    readonly property bool spinning: kind === "loader-circle"
    width: theme.wide ? 21 : 17
    height: width
    source: spinning ? "" : kind === "dial"
            ? Draw.dial(theme.accentLine, theme.accentTint, theme.accent, theme.text) : Draw.uri(kind, ink.toString())
    sourceSize: Qt.size(Math.max(1, Math.ceil(width * 2)), Math.max(1, Math.ceil(height * 2)))
    fillMode: Image.PreserveAspectFit
    smooth: true
    mipmap: true
    antialiasing: true
    Loader {
        anchors.fill: parent
        active: glyph.spinning && glyph.visible
        sourceComponent: Component { LoadingArc { ink: glyph.ink } }
    }
}
