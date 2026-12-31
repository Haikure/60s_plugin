import QtQuick 2.12
import "Catalog.js" as Catalog

PageSurface {
    id: page
    readonly property string imageUrl: active && app.linkText
        ? Catalog.urlFor(app.prefs.source, "qrcode", {text: app.linkText}) : ""
    property bool timedOut: false
    onImageUrlChanged: load()

    function load() {
        timedOut = false
        code.source = ""
        code.source = imageUrl
    }

    Timer {
        interval: 15000
        running: code.status === Image.Loading
        onTriggered: {
            page.timedOut = true
            code.source = ""
        }
    }
    Rectangle {
        id: card
        anchors.fill: parent
        anchors.leftMargin: theme.pad; anchors.rightMargin: theme.pad; anchors.bottomMargin: theme.gap
        radius: theme.radius; color: theme.panel
        visible: code.status === Image.Ready

        Rectangle {
            id: paper
            x: theme.gap; anchors.verticalCenter: parent.verticalCenter
            height: parent.height - 2 * theme.gap; width: height
            color: "white"
            Image {
                id: code
                objectName: "qrImage"
                anchors.fill: parent; anchors.margins: theme.gap
                asynchronous: true; cache: false; smooth: false
                fillMode: Image.PreserveAspectFit
            }
        }
        Column {
            anchors.left: paper.right; anchors.leftMargin: theme.pad
            anchors.right: parent.right; anchors.rightMargin: theme.pad
            anchors.verticalCenter: parent.verticalCenter
            spacing: theme.gap
            SectionHeading {
                width: parent.width; icon: "qr-code"
                title: app.linkReturn === "form" ? "扫码读取内容" : "扫码打开原文"
            }
            Label {
                width: parent.width; text: app.linkText; color: theme.muted
                wrapMode: Text.WrapAnywhere; maximumLineCount: theme.wide ? 5 : 3
            }
        }
    }
    StatusPane {
        objectName: "qrStatus"
        anchors.fill: parent
        visible: page.active && !card.visible
        loading: code.status === Image.Loading
        message: loading ? "正在生成二维码…" : page.timedOut ? "二维码请求超时" : "无法载入二维码，请检查网络或数据源"
        canRetry: !loading
        onRetry: page.load()
    }
}
