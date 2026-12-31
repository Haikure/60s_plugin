import QtQuick 2.12

Item {
    id: page
    objectName: "translationPage"
    Flickable {
        id: scroll
        anchors.fill: parent; contentWidth: width; contentHeight: sheets.height + theme.gap
        boundsBehavior: Flickable.StopAtBounds; clip: true; pixelAligned: true
        Grid {
            id: sheets
            width: scroll.width; columns: theme.wide ? 2 : 1; spacing: theme.gap
            Repeater {
                model: 2
                Rectangle {
                    id: sheet
                    readonly property bool targetSide: theme.wide ? index === 1 : index === 0
                    readonly property var part: (targetSide ? payload.target : payload.source) || ({})
                    width: (sheets.width - (sheets.columns - 1) * sheets.spacing) / sheets.columns
                    height: Math.max(theme.wide ? 110 : 54, words.height + 2 * theme.pad)
                    radius: theme.radius; color: targetSide ? theme.accentTint : theme.panel
                    border.color: targetSide ? theme.accentLine : "transparent"
                    Column {
                        id: words; x: theme.pad; y: theme.pad; width: parent.width - 2 * x; spacing: theme.gap
                        SectionHeading { width: parent.width; title: sheet.targetSide ? "译文" : "原文"
                            icon: sheet.targetSide ? "languages" : "align-left"; note: sheet.part.typeText || sheet.part.type || "" }
                        Label { width: parent.width; text: sheet.part.text || "—"; wrapMode: Text.Wrap
                            font.pixelSize: sheet.targetSide ? theme.title : theme.body }
                        Label { visible: !!text; width: parent.width; text: sheet.part.pronounce || ""
                            color: theme.muted; font.pixelSize: theme.small; wrapMode: Text.Wrap }
                    }
                }
            }
        }
    }
    ScrollMark { view: scroll }
}
