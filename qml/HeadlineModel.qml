import QtQuick 2.12
import "Results.js" as Results

ListModel {
    function indexOfKey(key, start) {
        for (var i = start; i < count; ++i)
            if (get(i).articleKey === key) return i
        return -1
    }

    function update(records) {
        var existing = Object.create(null)
        var changed = false
        for (var i = 0; i < count; ++i) existing[get(i).articleKey] = true
        for (var j = 0; j < records.length; ++j) {
            var record = records[j]
            var key = Results.key(record)
            if (j >= count || get(j).articleKey !== key) {
                var from = existing[key] ? indexOfKey(key, j + 1) : -1
                changed = true
                if (from < 0) {
                    insert(j, {articleKey: key, headline: record.title})
                    continue
                }
                move(from, j, 1)
            }
            if (get(j).headline !== record.title) {
                setProperty(j, "headline", record.title)
                changed = true
            }
        }
        if (count > records.length) {
            remove(records.length, count - records.length)
            changed = true
        }
        return changed
    }
}
