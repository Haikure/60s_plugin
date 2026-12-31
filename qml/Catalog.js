.pragma library

var defaultSource = "https://60s.viki.moe"
var zoneUrl = "https://api.bilibili.com/x/web-interface/zone"
var groups = ["推荐", "资讯", "热榜", "生活", "工具", "趣味"]
var accents = ["#8bb0d6", "#8bb0d6", "#ffb28b", "#9fc8f7", "#bcb3f4", "#ebbbdb"]
var fills = ["#25303c", "#25303c", "#362a26", "#202f40", "#2c293c", "#352935"]

function field(key, label, hint, required, initial) {
    return {key: key, label: label, hint: hint || "", required: !!required, initial: initial || ""}
}
var dateFields = [field("date", "简报日期", "YYYY-MM-DD，留空取最新")]
var textField = field("text", "文本", "输入内容", true)
var entries = []
function add(group, path, title, note, icon, fields, options) {
    entries.push({group: group, path: path, title: title, note: note, icon: icon,
                  fields: fields || [], local: options === "local", random: options === "random"})
}

add(1, "60s", "每日简报", "每天 60 秒读懂世界", "newspaper", dateFields)
add(1, "ai-news", "AI 快报", "人工智能动态", "brain-circuit", dateFields)
add(1, "it-news", "IT 资讯", "IT 之家最新报道", "monitor")
add(1, "history", "历史上的今天", "同日往事", "history", [field("date", "查询日期", "YYYY-MM-DD，留空取今天")])
add(1, "hacker-news/top", "Hacker News", "热门技术讨论", "flame")
add(1, "hacker-news/new", "HN 最新", "最新发布", "rss")
add(1, "hacker-news/best", "HN 精选", "高分讨论", "trophy")

add(2, "weibo", "微博热搜", "实时话题", "flame")
add(2, "zhihu", "知乎热榜", "热门问答", "badge-help")
add(2, "bili", "哔哩哔哩", "站内热搜", "tv")
add(2, "baidu/hot", "百度热搜", "实时搜索", "search")
add(2, "douyin", "抖音热榜", "热门事件", "music-2")
add(2, "toutiao", "今日头条", "焦点话题", "newspaper")
add(2, "tieba", "贴吧热议", "社区讨论", "messages-square")
add(2, "quark", "夸克热点", "即时热点", "compass")
add(2, "dongchedi", "懂车帝", "汽车热搜", "car-front")
add(2, "baidu/tv", "百度电视剧", "热门剧集", "tv-minimal-play")
add(2, "douban/movie", "豆瓣电影", "一周口碑榜", "clapperboard")
add(2, "douban/tv", "豆瓣国内剧", "一周口碑榜", "tv")
add(2, "douban/tv-global", "豆瓣全球剧", "一周口碑榜", "earth")
add(2, "douban/show", "豆瓣国内综艺", "一周口碑榜", "drama")
add(2, "douban/show-global", "豆瓣全球综艺", "一周口碑榜", "theater")
add(2, "it-rank/day", "IT 之家日榜", "今日阅读", "calendar-days")
add(2, "it-rank/week", "IT 之家周榜", "本周阅读", "calendar-range")
add(2, "it-rank/month", "IT 之家月榜", "本月阅读", "calendar-fold")

add(3, "weather", "当地天气", "实况与七日预报", "cloud-sun", [], "local")
add(3, "fuel-price", "今日油价", "地区报价与调价", "fuel", [], "local")
add(3, "exchange-rate", "汇率查询", "各币种兑换比率", "arrow-right-left", [field("base", "基准货币", "三位货币代码", true, "CNY")])
add(3, "gold-price", "今日金价", "贵金属与品牌报价", "coins")
add(3, "bing", "必应壁纸", "今日风景", "image")
add(3, "epic", "Epic 喜加一", "限时免费游戏", "gamepad-2")
add(3, "olympics", "奥运奖牌榜", "各代表团成绩", "medal", [field("event", "赛事 ID", "留空取最近一届")])
add(3, "static/olympics-events", "奥运赛事", "历届赛事与 ID", "flag")

add(4, "baike", "百科查询", "词条与释义", "book-open-text", [field("query", "词条", "输入词条名称", true)])
add(4, "fanyi", "文本翻译", "多语言互译", "languages", [textField, field("from", "源语言", "如 auto、zh、en", false, "auto"), field("to", "目标语言", "如 zh、en、jp", false, "auto")])
add(4, "static/fanyi-langs", "翻译语言", "支持的语言代码", "list")
add(4, "qrcode", "生成二维码", "文本或网址", "qr-code", [textField])
add(4, "ip", "IP 查询", "指定地址的归属地", "map-pinned", [field("ip", "IP 地址", "IPv4 或 IPv6", true)])
add(4, "whois", "域名信息", "注册与到期时间", "server", [field("domain", "域名", "例如 example.org", true)])
add(4, "og", "网页摘要", "标题与页面简介", "link-2", [field("url", "网页地址", "https://…", true)])

add(5, "hitokoto", "每日一言", "遇见一句话", "quote", [], "random")
add(5, "answer", "答案之书", "想好问题再翻开", "book-key", [], "random")
add(5, "duanzi", "随机段子", "换个好心情", "laugh", [], "random")
add(5, "luck", "今日运势", "抽一个签", "clover", [], "random")
add(5, "kfc", "疯狂星期四", "随机文案", "drumstick", [], "random")
add(5, "fabing", "发病文学", "自定义主角名字", "notebook-pen", [field("name", "名字", "留空使用默认名字")], "random")
add(5, "awesome-js", "JS 面试题", "题目与解析", "square-terminal", [], "random")

function byPath(path) {
    for (var i = 0; i < entries.length; ++i)
        if (entries[i].path === path) return entries[i]
    return null
}
function inGroup(group) {
    if (!group) return ["baike", "fanyi", "qrcode", "fuel-price", "ai-news", "bing"].map(byPath)
    return entries.filter(function(e) { return e.group === group })
}
function initialValues(entry) {
    var values = {}
    entry.fields.forEach(function(f) { values[f.key] = f.initial })
    return values
}
function check(entry, values) {
    for (var i = 0; i < entry.fields.length; ++i) {
        var f = entry.fields[i]
        var s = String(values[f.key] || "").trim()
        if (!s && f.required) return "请填写" + f.label
        if (!s) continue
        if (f.key === "date") {
            var d = new Date(s + "T00:00:00Z")
            if (!/^\d{4}-\d{2}-\d{2}$/.test(s) || isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== s)
                return "请输入有效日期，例如 2026-12-30"
        }
        if (f.key === "base" && !/^[a-z]{3}$/i.test(s)) return "请输入三位货币代码，例如 CNY"
        if (f.key === "url" && !/^https?:\/\/[^/\s]+/i.test(s)) return "网页地址需以 http:// 或 https:// 开头"
    }
    return ""
}
function sourceRoot(value) {
    var url = String(value).trim().replace(/\/+$/, "").replace(/\/v3$/i, "")
    if (!/^https?:\/\/(?:\[[a-f\d:]+\]|[a-z\d.-]+)(?::\d{1,5})?(?:\/[^\s?#\\]*)?$/i.test(url)
            || /\/v[0-9]+$/i.test(url)) return ""
    return url
}
function urlFor(base, path, values) {
    var parts = [path === "qrcode" ? "format=gif" : "format=json"]
    Object.keys(values || {}).sort().forEach(function(k) {
        var v = String(values[k]).trim()
        if (v) parts.push(encodeURIComponent(k) + "=" + encodeURIComponent(k === "base" ? v.toUpperCase() : v))
    })
    return base + "/v3/" + path + "?" + parts.join("&")
}
function provinceName(s) {
    return String(s || "").trim().replace(/(?:壮族自治区|回族自治区|维吾尔自治区|自治区|特别行政区|省|市)$/, "")
}
function biliPlace(json) {
    var d = json && json.code === 0 ? json.data : null
    if (!d) return null
    var province = provinceName(d.province)
    var city = String(d.city || "").trim().replace(/市$/, "")
    var special = provinceName(d.country)
    if (!province && /^(香港|澳门|台湾)$/.test(special)) province = special
    if (!province && /^(北京|天津|上海|重庆|香港|澳门)$/.test(city)) province = city
    if (!city && /^(北京|天津|上海|重庆|香港|澳门)$/.test(province)) city = province
    return (city || province) ? {city:city, province:province} : null
}
function localQuery(path, place) {
    if (!place) return null
    if (path === "fuel-price") {
        var region = provinceName(place.province || place.city)
        return region ? {location:region} : null
    }
    return place.city ? {location:place.city, province:provinceName(place.province)} : null
}
