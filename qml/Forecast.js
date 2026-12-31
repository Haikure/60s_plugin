.pragma library

function number(value) {
    if (value === null || value === undefined || String(value).trim() === "") return null
    var n = Number(value)
    return isFinite(n) ? n : null
}
function unit(value, suffix) {
    var n = number(value)
    return n === null ? "—" : n + suffix
}
function windText(wind) {
    if (!wind) return ""
    var power = String(wind.power || "")
    if (/^\d+(?:[-~至]\d+)?$/.test(power)) power += "级"
    return [wind.direction, power].filter(Boolean).join(" ")
}
function icon(sky) {
    if (!sky) return "circle-help"
    var s = sky.condition || ""
    var night = /heiye|night/i.test(sky.icon || "")
    if (/雷/.test(s)) return "cloud-lightning"
    if (/冰雹|冰粒|雨夹雪|冻雨/.test(s)) return "cloud-hail"
    if (/暴雪|大雪|中雪|小雪|阵雪|雪/.test(s)) return "cloud-snow"
    if (/暴雨|大雨/.test(s)) return "cloud-rain-wind"
    if (/毛毛雨|小雨/.test(s)) return "cloud-drizzle"
    if (/雨/.test(s)) return "cloud-rain"
    if (/雾|霾|尘|沙/.test(s)) return "cloud-fog"
    if (/龙卷|台风/.test(s)) return "tornado"
    if (/风/.test(s)) return "wind"
    if (/阴/.test(s)) return "cloud"
    if (/多云|少云/.test(s)) return night ? "cloud-moon" : "cloud-sun"
    if (/晴/.test(s)) return night ? "moon" : "sun"
    var code = number(sky.conditionCode)
    if (code === null) return "circle-help"
    if (code === 0) return night ? "moon" : "sun"
    if (code === 1) return night ? "cloud-moon" : "cloud-sun"
    if (code === 2) return "cloud"
    if (code === 4) return "cloud-lightning"
    if (code === 5 || code === 6 || code === 19) return "cloud-hail"
    if (code === 7) return "cloud-drizzle"
    if (code === 3 || (code >= 8 && code <= 12) || (code >= 21 && code <= 25)) return "cloud-rain"
    if ((code >= 13 && code <= 17) || (code >= 26 && code <= 28)) return "cloud-snow"
    if ([18,20,29,30,31,53].indexOf(code) >= 0) return "cloud-fog"
    return "circle-help"
}
function dateLabel(date, today) {
    if (date === today) return "今天"
    var t = Date.parse(date + "T00:00:00Z")
    if (!isFinite(t)) return date || "—"
    if (t - Date.parse(today + "T00:00:00Z") === 86400000) return "明天"
    return "周" + "日一二三四五六"[new Date(t).getUTCDay()]
}
function bounds(days) {
    var values = []
    days.forEach(function(d) {
        var hi = number(d.maxTemperature), lo = number(d.minTemperature)
        if (hi !== null) values.push(hi)
        if (lo !== null) values.push(lo)
    })
    return values.length ? {low:Math.min.apply(null, values), high:Math.max.apply(null, values)} : {low:0, high:0}
}
function metrics(weather, air) {
    var items = []
    function add(icon, title, value) {
        if (value && value !== "—") items.push({icon:icon, title:title, value:value})
    }
    add("droplets", "湿度", unit(weather.humidity, "%"))
    add("wind", "风向风力", windText(weather.wind))
    add("gauge", "气压", unit(weather.pressure, " hPa"))
    add("umbrella", "降水量", unit(weather.precipitation, " mm"))
    if (air) {
        add("leaf", "空气质量", [air.quality, number(air.aqi) !== null ? "AQI " + air.aqi : ""].filter(Boolean).join(" · "))
        add("activity", "PM2.5", unit(air.pm25, " μg/m³"))
    }
    return items
}
