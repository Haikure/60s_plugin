import QtQuick 2.12

QtObject {
    property bool wide: false
    readonly property int pad: wide ? 14 : 7
    readonly property int gap: wide ? 9 : 5
    readonly property int radius: wide ? 13 : 9
    readonly property int header: wide ? 47 : 33
    readonly property int control: wide ? 35 : 27
    readonly property int title: wide ? 19 : 14
    readonly property int body: wide ? 16 : 13
    readonly property int small: wide ? 13 : 10
    readonly property int fine: wide ? 12 : 10
    readonly property int fast: 130
    readonly property int motion: 220
    readonly property int pageShift: wide ? 18 : 12
    readonly property color bg: "#111619"
    readonly property color panel: "#1d2528"
    readonly property color raised: "#293337"
    readonly property color line: "#354145"
    readonly property color text: "#eef4f2"
    readonly property color muted: "#acb9ba"
    readonly property color faint: "#899b9e"
    readonly property color primary: "#3676B3"
    readonly property color primaryPressed: "#2B5E91"
    readonly property color accent: "#8BB0D6"
    readonly property color accentTint: "#25303C"
    readonly property color accentLine: "#335C84"
    readonly property color danger: "#ffb49d"
    readonly property Loader customFont: Loader { source: "PluginFont.qml" }
    readonly property string family: customFont.item && customFont.item.family ? customFont.item.family : "Microsoft YaHei"
}
