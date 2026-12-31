.pragma library

function text(v) { return v === undefined || v === null ? "" : String(v) }
function join(parts, sep) {
    return parts.map(text).filter(function(v) { return v.trim().length > 0 }).join(sep || " · ")
}
function web(v) { return /^https?:\/\//i.test(text(v)) ? String(v) : "" }
function key(record) {
    if (!record) return ""
    return record.url ? "url:" + record.url : "title:" + record.title
}
function row(title, body, tag, photo, url) {
    return {title: text(title), body: text(body), tag: text(tag), photo: web(photo), url: web(url)}
}
function list(v) {
    if (!Array.isArray(v)) throw new Error("实例返回的数据格式与 60s v3 不符")
    return v
}
function report(view, data, stamp, headerStamp, hasContent) {
    return {rows: [], stamp: text(stamp),
            report: hasContent ? {view: view, data: data, headerStamp: text(headerStamp)} : null}
}
function updateTime(value) {
    return value ? text(value).replace("T", " ").slice(0, 16) + " 更新" : ""
}
function format(path, data, refreshedAt) {
    if (!data || typeof data !== "object" || (data.code !== undefined && data.data !== undefined))
        throw new Error("请使用支持 /v3 的 60s 实例")
    var rows = [], stamp = data.date || data.updated || ""
    function add(title, body, tag, photo, url) {
        if (title || body || photo) rows.push(row(title, body, tag, photo, url))
    }
    if (path === "60s" || path === "ai-news") {
        list(data.news).forEach(function(n) {
            if (typeof n === "string") add(n)
            else add(n.title, n.description, n.source, "", n.url)
        })
        if (data.tip) add("每日微语", data.tip, "微语")
        stamp = join([data.date, data.dayOfWeek])
    } else if (path === "history") {
        list(data.items).forEach(function(n) { add(n.title, n.description, n.year + " 年", "", n.url) })
    } else if (path === "weather") {
        if (!data.weather || !data.location) throw new Error("实例未返回天气实况")
        var forecast = report("WeatherPage.qml", data, join([data.location.name, data.weather.updated]),
                              updateTime(data.weather.updated), true)
        forecast.report.refreshedAt = refreshedAt
        return forecast
    } else if (path === "fuel-price") {
        return report("FuelPage.qml", data, join([data.region, data.updated]), updateTime(data.updated),
                      list(data.items).length > 0 || !!data.trend)
    } else if (path === "exchange-rate") {
        return report("ExchangePage.qml", data, join([data.base, data.updated]),
                      updateTime(data.updated), list(data.rates).length > 0)
    } else if (path === "gold-price") {
        var count = ["metals", "stores", "banks", "recycle"].reduce(function(sum, key) {
            return sum + list(data[key] || []).length
        }, 0)
        return report("GoldPage.qml", data, data.date, data.date, count > 0)
    } else if (path === "olympics") {
        return report("MedalPage.qml", data, join([data.event && data.event.name, data.updated]),
                      updateTime(data.updated), list(data.items).length > 0)
    } else if (path === "static/olympics-events") {
        list(data).forEach(function(n) { add(n.name, n.id, text(n.year)) })
    } else if (path === "static/fanyi-langs") {
        list(data).forEach(function(n) { add(n.label, n.code) })
    } else if (path === "bing" || path === "og" || path === "baike") {
        add(data.title || data.headline, join([data.description, data.content, data.mainText, data.copyright], "\n\n"),
            data.headline, data.cover, data.url)
    } else if (path === "fanyi") {
        if (!data.source || !data.target) throw new Error("实例未返回翻译结果")
        return report("TranslationPage.qml", data, "", "", !!(data.target.text || data.source.text))
    } else if (path === "ip") {
        add(data.ip, join([join([data.country, data.region, data.city]), data.isp, data.organization, data.timezone], "\n"), "归属地")
    } else if (path === "whois") {
        add(data.domain, join([data.registrar, (data.status || []).join(" · "), (data.nameservers || []).join("\n")], "\n"), "域名")
        add("注册日期", data.created)
        add("到期日期", data.expires)
    } else if (path === "answer") {
        add(data.answer, data.answerEn)
    } else if (path === "awesome-js") {
        add(data.question, join([data.code, list(data.options).join("\n")], "\n\n"), "题目")
        add("参考答案", join([data.answer, data.explanation], "\n\n"), "解析")
    } else if (["hitokoto","kfc","duanzi","fabing","luck"].indexOf(path) !== -1) {
        add(data.text)
    } else {
        list(data).forEach(function(n) {
            var tag = n.cardSubtitle || n.published || (n.hotValue ? "热度 " + n.hotValue : "")
            var info = n.description
            if (path === "epic") {
                tag = n.isFreeNow ? "正在限免" : n.freeStart
                info = join([n.description, join([n.freeStart, n.freeEnd], " 至 "), n.originalPriceText], "\n\n")
            } else if (n.rating) {
                tag = "豆瓣 " + n.rating
                info = join([n.cardSubtitle, n.description, (n.tags || []).join(" · ")], "\n\n")
            } else if (n.author) {
                tag = join([n.author, n.score + " 分"])
            }
            add(n.title, info, tag, n.cover, n.url)
        })
    }
    return {rows: rows, stamp: text(stamp)}
}
