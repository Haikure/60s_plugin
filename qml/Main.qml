import QtQuick 2.12
import Qt.labs.settings 1.0
import "Catalog.js" as Catalog
import "Results.js" as Results

Rectangle {
    id: app
    objectName: "sixty"
    width: parent && parent.width > 0 ? parent.width : 320
    height: parent && parent.height > 0 ? parent.height : 170
    color: theme.bg; clip: true; focus: true
    property string pluginName: "60s"
    signal backButtonClicked()

    property string page: "home"
    property int group: 0
    property var entry: Catalog.byPath("60s")
    property var params: ({})
    property var articleState: ({items: [], index: 0, stamp: ""})
    readonly property var rows: articleState.items
    readonly property var report: articleState.report || null
    readonly property bool hasContent: !!report || rows.length > 0
    readonly property int selected: articleState.index
    readonly property string stamp: articleState.stamp
    readonly property var selectedRecord: articleState.items[articleState.index] || null
    property string resultUrl
    property string phase
    property string error
    property string notice
    property string previewDate
    property string previewTitle
    property string settingsReturn: "home"
    property string formReturn: "home"
    property string linkReturn: "feed"
    property string linkText
    property var detected: null
    property double locatedAt: 0
    property bool resumeRequest: false
    property string settingsFile: decodeURIComponent(Qt.resolvedUrl("../60s.ini").toString().replace(/^file:\/\//, ""))
    property var prefs: ({})
    property date today: new Date()
    readonly property string todayLabel: Qt.formatDate(today, "MM.dd") + "  周" + "日一二三四五六"[today.getDay()]
    readonly property color accent: Catalog.accents[entry.group]
    readonly property color tint: Catalog.fills[entry.group]
    readonly property bool hasHostKeyboard: editor.supported
    function editField(field) { editor.open(field) }

    Theme { id: theme; wide: app.width >= 600 }
    Settings {
        id: settingsStore
        fileName: app.settingsFile
        category: "client"
    }
    Settings {
        id: weatherStore
        fileName: app.settingsFile
        category: "weather"
    }
    Component {
        id: legacySettings
        Settings { fileName: "/userdata/PenMods/60s.ini"; category: "client" }
    }
    Api { id: api }
    HostEditor { id: editor; anchors.fill: parent; z: 10 }
    Timer { interval: 60000; repeat: true; running: app.visible; onTriggered: app.today = new Date() }
    Timer { id: noticeTimer; interval: 3500; onTriggered: app.notice = "" }
    function notify(message) { notice = message; noticeTimer.restart() }
    function chooseGroup(n) {
        if (group === n) return
        group = n
        homeScreen.changeGroup()
    }
    function navigate(next, backwards) {
        if (page === next) return
        page = next
        slidePage.stop()
        pageOffset.x = (backwards ? -1 : 1) * theme.pageShift
        slidePage.start()
    }
    function cancelRequest() { api.cancel(); phase = "" }
    function preview(data) {
        if (!data || !Array.isArray(data.news) || !data.news.length) return
        previewDate = data.date || ""
        previewTitle = typeof data.news[0] === "string" ? data.news[0] : (data.news[0].title || "")
    }
    function loadPreview() {
        api.get(Catalog.urlFor(prefs.source, "60s", {}), 300000, false, function(problem, data) {
            if (!problem) preview(data)
        })
    }
    function openEntry(next) {
        if (entry.path !== next.path) discardResults()
        entry = next
        params = Catalog.initialValues(next)
        error = ""; phase = ""; notice = ""
        if (Catalog.check(next, params)) openForm("home")
        else { navigate("feed"); reload(false) }
    }
    function placeText(place) {
        if (!place) return ""
        return place.province && place.city && place.province !== place.city
               ? place.province + " · " + place.city : (place.city || place.province)
    }
    function locate(fresh, callback) {
        if (!fresh && detected && Date.now() - locatedAt < 3600000) {
            callback("", detected)
            return
        }
        api.get(Catalog.zoneUrl, 0, fresh, function(problem, data) {
            var place = !problem && Catalog.biliPlace(data)
            if (!place) {
                callback("哔哩哔哩定位失败，" + (problem || "未取得省市，可在设置中手动填写"), null)
                return
            }
            detected = place
            locatedAt = Date.now()
            callback("", place)
        })
    }
    function failure(message) {
        phase = ""
        error = message
        if (hasContent) notify(message)
    }
    function discardResults() {
        resultUrl = ""
        if (!hasContent && !stamp) return
        feedScreen.updateHeadlines([], false)
        articleState = {items: [], index: 0, stamp: ""}
    }
    function displayResult(result, url) {
        var keep = url === resultUrl
        var index = 0
        if (keep && selectedRecord && result.rows.length) {
            var wanted = Results.key(selectedRecord)
            index = Math.min(selected, result.rows.length - 1)
            if (Results.key(result.rows[index]) !== wanted) {
                for (var i = 0; i < result.rows.length; ++i) {
                    if (Results.key(result.rows[i]) === wanted) { index = i; break }
                }
            }
        }
        if (!result.report) feedScreen.updateHeadlines(result.rows, keep)
        articleState = {items: result.rows, index: index, stamp: result.stamp, report: result.report || null}
        resultUrl = url
    }
    function requestRows(query, fresh) {
        var url = Catalog.urlFor(prefs.source, entry.path, query)
        if (resultUrl && resultUrl !== url) discardResults()
        phase = "正在获取" + entry.title + "…"
        var weather = entry.path === "weather"
        api.get(url, weather || entry.random ? 0 : 300000, fresh, function(problem, data) {
            if (problem) { failure(problem); return }
            try {
                var refreshedAt = weather ? Date.now() : 0
                displayResult(Results.format(entry.path, data, refreshedAt), url)
                if (weather) {
                    weatherStore.setValue("latest", JSON.stringify({source: prefs.source, manual: prefs.manual,
                        url: url, refreshedAt: refreshedAt, data: data}))
                    weatherStore.sync()
                }
                if (entry.path === "60s" && !params.date) preview(data)
            } catch (e) {
                failure(e.message || "无法读取栏目数据")
                return
            }
            phase = ""
        })
    }
    function restoreWeather(manualPlace) {
        try {
            var saved = JSON.parse(weatherStore.value("latest", "null"))
            if (!saved || saved.source !== prefs.source || saved.manual !== prefs.manual
                    || !saved.url || typeof saved.refreshedAt !== "number" || !(saved.refreshedAt > 0))
                return null
            if (manualPlace) {
                var query = Catalog.localQuery("weather", manualPlace)
                if (!query || saved.url !== Catalog.urlFor(prefs.source, "weather", query)) return null
            }
            displayResult(Results.format("weather", saved.data, saved.refreshedAt), saved.url)
            return saved
        } catch (e) {
            return null
        }
    }
    function reload(fresh) {
        error = ""; notice = ""
        if (!entry.local) { requestRows(params, fresh); return }
        var manualPlace = prefs.manual ? {city:prefs.city, province:prefs.province} : null
        var saved = entry.path === "weather" ? restoreWeather(manualPlace) : null
        if (entry.path === "weather" && !saved) discardResults()
        function usePlace(problem, place) {
            if (problem) { failure(problem); return }
            var query = Catalog.localQuery(entry.path, place)
            if (!query) { failure("未取得所需地区，请在设置中填写省市"); return }
            if (saved && !fresh && saved.url === Catalog.urlFor(prefs.source, "weather", query)) {
                var age = Date.now() - saved.refreshedAt
                if (age >= 0 && age < 300000) { cancelRequest(); return }
            }
            requestRows(query, fresh)
        }
        if (manualPlace) usePlace("", manualPlace)
        else {
            phase = "正在通过哔哩哔哩获取属地…"
            locate(false, usePlace)
        }
    }
    function selectRow(index) {
        if (index < 0 || index >= rows.length) return
        if (index !== selected) articleState = {items: rows, index: index, stamp: stamp}
        if (!theme.wide) navigate("reader")
    }
    function openForm(origin) {
        cancelRequest()
        formReturn = origin
        formScreen.reset()
        navigate("form")
    }
    function submitForm() {
        var values = formScreen.parameters()
        var problem = Catalog.check(entry, values)
        if (problem) { notify(problem); return }
        params = values
        forceActiveFocus()
        if (entry.path === "qrcode") { showLink(values.text); return }
        navigate("feed", formReturn === "feed")
        reload(false)
    }
    function openSettings() {
        settingsReturn = page
        resumeRequest = !!phase
        cancelRequest()
        settingsScreen.reset()
        navigate("settings")
    }
    function loadPreferences() {
        var values = {source: Catalog.defaultSource, manual: false, province: "", city: ""}
        var legacy = null
        Object.keys(values).forEach(function(key) {
            var value = settingsStore.value(key)
            if (value == null) {
                if (!legacy) legacy = legacySettings.createObject(app)
                value = legacy.value(key, values[key])
                settingsStore.setValue(key, value)
            }
            values[key] = value
        })
        if (legacy) {
            settingsStore.sync()
            legacy.destroy()
        }
        // Qt 5 can return a boolean read from an INI as a string.
        values.manual = /^(true|1)$/i.test(String(values.manual))
        prefs = values
    }
    function savePreferences(base, manual, city, province) {
        var newSource = base !== prefs.source
        var newPlace = manual !== prefs.manual || city !== prefs.city || province !== prefs.province
        var values = {source: base, manual: manual, city: city, province: province}
        Object.keys(values).forEach(function(key) { settingsStore.setValue(key, values[key]) })
        settingsStore.sync()
        prefs = values
        if (newSource) { api.cache = []; previewTitle = ""; previewDate = "" }
        closeSettings(newSource || (entry.local && newPlace))
    }
    function closeSettings(changed) {
        cancelRequest()
        if (changed) discardResults()
        navigate(settingsReturn, true)
        if (page === "home") loadPreview()
        else if (changed || resumeRequest) reload(false)
        forceActiveFocus()
    }
    function showLink(text) {
        cancelRequest()
        linkReturn = page
        linkText = text
        navigate("link")
    }
    function back() {
        if (editor.close()) return
        notice = ""
        if (page === "settings") { closeSettings(false); return }
        if (page === "link") { navigate(linkReturn, true); linkText = ""; return }
        if (page === "reader") { navigate("feed", true); return }
        if (page === "form") {
            forceActiveFocus()
            navigate(formReturn, true)
            if (page === "feed" && !hasContent && !error) reload(false)
            return
        }
        cancelRequest()
        if (page === "home") backButtonClicked()
        else { navigate("home", true); if (!previewTitle) loadPreview() }
    }
    Keys.onBackPressed: back()
    Keys.onEscapePressed: back()
    onPageChanged: notice = ""
    Component.onCompleted: {
        loadPreferences()
        loadPreview()
    }

    Header { id: header }
    Item {
        anchors.top: header.bottom; anchors.topMargin: theme.wide ? 4 : 2
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        clip: true
        Item {
            anchors.fill: parent
            transform: Translate { id: pageOffset }
            HomePage { id: homeScreen; active: app.page === "home" }
            FeedPage { id: feedScreen; active: app.page === "feed" || app.page === "reader" }
            FormPage { id: formScreen; active: app.page === "form" }
            SettingsPage { id: settingsScreen; active: app.page === "settings" }
            LinkPage { active: app.page === "link" }
        }
        NumberAnimation {
            id: slidePage; target: pageOffset; property: "x"
            to: 0; duration: theme.motion; easing.type: Easing.OutCubic
        }
    }
    Rectangle {
        visible: !!app.notice; z: 5
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: theme.gap
        width: Math.min(parent.width - theme.pad * 2, noticeLabel.implicitWidth + 24)
        height: noticeLabel.height + 10; radius: theme.radius
        color: theme.raised; border.color: theme.danger
        Label { id: noticeLabel; anchors.centerIn: parent; width: parent.width - 16; font.pixelSize: theme.small
            color: theme.text; wrapMode: Text.Wrap; text: app.notice }
        MouseArea { anchors.fill: parent; onClicked: app.notice = "" }
    }
}
