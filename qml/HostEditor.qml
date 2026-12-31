import QtQuick 2.12

Item {
    id: hostEditor
    readonly property bool shared: typeof inputPage !== "undefined" && typeof inputPage.open === "function"
    readonly property bool supported: shared || typeof qmlGlobal !== "undefined" || typeof keyBoard !== "undefined"
    property bool ownsShared: false
    property var keyboard: null
    property var flags: null
    property bool oldShowing: false

    function open(field) {
        if (shared) {
            inputPage.open({text:field.value, placeholder:field.hint || field.caption, allowEmpty:true,
                               onAccepted:function(s) { ownsShared = false; field.acceptText(s) },
                               onDismissed:function() { ownsShared = false }})
            ownsShared = true
            return
        }
        var c = Qt.createComponent("qrc:/qml/YInputPage.qml")
        if (c.status !== Component.Ready) c = Qt.createComponent("qrc:/qml/input/YInputPage.qml")
        var kb = c.status === Component.Ready ? c.createObject(hostEditor) : null
        if (!kb) { field.focusInput(); return }
        keyboard = kb
        flags = typeof keyBoard !== "undefined" && "inputPageShowing" in keyBoard ? keyBoard :
                (typeof qmlGlobal !== "undefined" && "inputPageShowing" in qmlGlobal ? qmlGlobal : null)
        if (flags) { oldShowing = flags.inputPageShowing; flags.inputPageShowing = true }
        if ("allowEmpty" in kb) kb.allowEmpty = true
        if ("placeHolderText" in kb) kb.placeHolderText = field.hint || field.caption
        kb.inputFinished.connect(function(value) { field.acceptText(value); close() })
        kb.backButtonClicked.connect(close)
        kb.enterText(field.value)
        kb.show()
    }
    function close() {
        if (ownsShared) {
            ownsShared = false
            inputPage.close()
            return true
        }
        if (!keyboard) return false
        var kb = keyboard
        keyboard = null
        if (flags) flags.inputPageShowing = oldShowing
        flags = null
        if (typeof kb.todoDestroy === "function") kb.todoDestroy()
        else kb.destroy()
        return true
    }
    Component.onDestruction: close()
}
