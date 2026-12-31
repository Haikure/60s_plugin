import QtQuick 2.12

Item {
    id: network
    visible: false
    property var pending: null
    property string pendingUrl
    property var receiver: null
    property var cache: []
    readonly property bool busy: pending !== null

    function cancel() {
        timeout.stop()
        var old = pending
        pending = null
        receiver = null
        pendingUrl = ""
        if (old) old.abort()
    }
    function finish(xhr, error, data, ttl) {
        if (xhr !== pending) return
        var deliver = receiver
        var key = pendingUrl
        timeout.stop()
        pending = null
        pendingUrl = ""
        receiver = null
        if (!error && ttl > 0) {
            var now = Date.now()
            cache = cache.filter(function(e) { return e.until > now && e.url !== key }).slice(-11)
            cache.push({url:key, until:now + ttl, data:data})
        }
        if (deliver) deliver(error, data)
    }
    function get(url, ttl, fresh, callback) {
        if (pending && pendingUrl === url) {
            receiver = callback
            return
        }
        cancel()
        if (!fresh) {
            for (var i = 0; i < cache.length; ++i) {
                if (cache[i].url === url && cache[i].until > Date.now()) {
                    callback("", cache[i].data)
                    return
                }
            }
        }
        var xhr = new XMLHttpRequest()
        pending = xhr
        pendingUrl = url
        receiver = callback
        xhr.onreadystatechange = function() {
            if (xhr !== pending || xhr.readyState !== XMLHttpRequest.DONE) return
            var data = null
            try { data = JSON.parse(xhr.responseText) } catch (err) {}
            var error = ""
            if (xhr.status === 429) error = "实例请求过于频繁，请稍后重试或更换数据源"
            else if (!xhr.status) error = "连接失败，请检查网络或数据源"
            else if (xhr.status < 200 || xhr.status >= 300 || (data && data.error))
                error = (data && data.error && data.error.message) || ("服务返回 HTTP " + xhr.status)
            else if (!data || typeof data !== "object") error = "实例未返回 JSON，请检查数据源"
            finish(xhr, error, data, ttl)
        }
        try {
            xhr.open("GET", url)
            xhr.setRequestHeader("Accept", "application/json")
            timeout.restart()
            xhr.send()
        } catch (err) {
            finish(xhr, "请求地址无效", null, 0)
        }
    }

    Timer {
        id: timeout
        interval: 15000
        onTriggered: {
            var xhr = network.pending
            if (xhr) {
                network.finish(xhr, "请求超时，请检查网络后重试", null, 0)
                xhr.abort()
            }
        }
    }
    Component.onDestruction: cancel()
}
