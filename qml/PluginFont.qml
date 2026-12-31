import QtQuick 2.12
import Qt.labs.folderlistmodel 2.12

Item {
    id: fonts
    visible: false
    readonly property string family: face.status === FontLoader.Ready ? face.name : ""
    readonly property var filters: ["*.ttf", "*.otf", "*.ttc"]
    property var rootFiles: []
    property string fontDirectory
    property var candidates: []
    property int candidate: 0

    // Qt 5 FolderListModel parses the decoded local path as a URL a second time.
    function scanUrl(directory) { return directory.toString().replace(/%/g, "%25") }

    function scan(listing, atRoot) {
        if (listing.status !== FolderListModel.Ready) return
        var files = []
        var subdirectory = ""
        for (var i = 0; i < listing.count; ++i) {
            var url = listing.get(i, "fileUrl").toString()
            if (listing.isFolder(i)) {
                if (listing.get(i, "fileName") === "fonts") subdirectory = url
            } else if (/\.(ttf|ttc|otf)$/i.test(listing.get(i, "fileName"))) {
                files.push(url)
            }
        }
        if (atRoot) {
            rootFiles = files
            fontDirectory = subdirectory
            if (fontDirectory) {
                if (nested.item) scan(nested.item, false)
                return
            }
        }
        var ordered = atRoot ? files : files.concat(rootFiles)
        if (ordered.length === candidates.length && ordered.every(function(url, i) { return url === candidates[i] })) return
        candidates = ordered
        candidate = 0
    }

    FolderListModel {
        id: rootDirectory
        folder: Qt.resolvedUrl("../")
        Component.onCompleted: folder = fonts.scanUrl(Qt.resolvedUrl("../"))
        nameFilters: fonts.filters.concat(["fonts"])
        caseSensitive: false
        sortField: FolderListModel.Name
        showOnlyReadable: true
        onStatusChanged: if (status === FolderListModel.Ready) fonts.scan(rootDirectory, true)
    }
    Loader {
        id: nested
        active: !!fonts.fontDirectory
        sourceComponent: FolderListModel {
            id: listing
            folder: fonts.fontDirectory
            Component.onCompleted: folder = fonts.scanUrl(fonts.fontDirectory)
            showDirs: false
            nameFilters: fonts.filters
            caseSensitive: false
            sortField: FolderListModel.Name
            showOnlyReadable: true
            onStatusChanged: if (status === FolderListModel.Ready) fonts.scan(listing, false)
        }
    }
    FontLoader {
        id: face
        source: fonts.candidates[fonts.candidate] || ""
        onStatusChanged: if (status === FontLoader.Error) Qt.callLater(function() {
            if (face.status === FontLoader.Error) ++fonts.candidate
        })
    }
}
