import QtQuick 2.12
import "Results.js" as Results

Rectangle {
    id: reader
    property var record: null
    property string contextLabel
    readonly property bool hasPicture: !!record && !!record.photo
    readonly property bool sidePicture: hasPicture && theme.wide && width >= 390
    readonly property int inset: theme.wide ? 12 : 7
    readonly property string articleKey: Results.key(record)
    color: theme.panel; radius: theme.radius; clip: true
    onArticleKeyChanged: {
        scroll.contentY = 0
        if (record && visible && theme.wide) enterArticle.restart()
    }
    Flickable {
        id: scroll
        objectName: "readerScroll"
        anchors.fill: parent; anchors.margins: reader.inset
        clip: true; pixelAligned: true; boundsBehavior: Flickable.StopAtBounds
        transform: Translate { id: articleOffset }
        NumberAnimation {
            id: enterArticle; target: articleOffset; property: "y"
            from: 7; to: 0; duration: 200; easing.type: Easing.OutCubic
        }
        contentWidth: width; contentHeight: Math.max(copy.y + copy.height, picture.visible ? picture.height : 0)
        Rectangle {
            id: picture
            visible: reader.hasPicture
            width: reader.sidePicture ? Math.floor(scroll.width * 0.44) : scroll.width
            height: reader.sidePicture ? scroll.height : Math.min(scroll.height, width * 0.54)
            radius: theme.radius - 3; color: theme.bg
            Image {
                id: photo
                anchors.fill: parent
                source: reader.record ? reader.record.photo : ""
                sourceSize.width: Math.ceil(Math.min(800, Math.max(1, width * 1.5)))
                asynchronous: true; cache: false; smooth: true; mipmap: true
                fillMode: Image.PreserveAspectFit
            }
            Label {
                anchors.centerIn: parent; visible: photo.status === Image.Error || photo.status === Image.Loading
                text: photo.status === Image.Error ? "图片加载失败" : "正在载入图片…"
                color: theme.muted; font.pixelSize: theme.small
            }
        }
        Column {
            id: copy
            x: reader.sidePicture ? picture.width + reader.inset : 0
            y: reader.hasPicture && !reader.sidePicture ? picture.height + theme.gap : 0
            width: scroll.width - x; spacing: theme.wide ? 7 : 4
            Label {
                width: parent.width; text: reader.record ? (reader.record.tag || reader.contextLabel) : ""
                visible: !!text; color: theme.accent; font.pixelSize: theme.small; wrapMode: Text.Wrap
            }
            Label {
                width: parent.width; text: reader.record ? reader.record.title : ""
                font.pixelSize: theme.wide ? 20 : 15; font.weight: Font.DemiBold
                wrapMode: Text.Wrap; lineHeight: 1.12
            }
            Label {
                width: parent.width; text: reader.record ? reader.record.body : ""; visible: !!text
                color: "#d2dddc"; wrapMode: Text.Wrap; lineHeight: 1.18
            }
            Action {
                visible: !!reader.record && !!reader.record.url
                kind: "qr-code"; label: "原文二维码"
                onClicked: app.showLink(reader.record.url)
            }
        }
    }
    ScrollMark { view: scroll }
}
