import QtQuick

// Slide Puzzle for reMarkable (AppLoad frontend-only app).
// Fetches a random public photo (Lorem Picsum) and cuts it into a sliding puzzle.
Item {
    id: root

    // Required by AppLoad
    signal close
    function unloading() {}

    // ---- game state ----
    property int gridN: 4
    property string photoUrl: ""
    property int moves: 0
    property bool solved: false
    property bool showNumbers: false
    property bool peeking: false
    property var tileCell: []          // tileCell[tileId] = cell index where that tile currently sits
    property int emptyCell: 15

    // ---- layout helpers ----
    readonly property real unit: Math.min(width, height * 0.56)
    readonly property int margin: Math.round(unit * 0.04)
    readonly property int headerH: Math.round(unit * 0.13)
    readonly property int btnH: Math.round(unit * 0.12)
    readonly property int controlsH: btnH * 2 + margin * 3
    readonly property int availH: height - headerH - controlsH - infoH - margin
    readonly property int infoH: Math.round(unit * 0.08)
    readonly property int tileW: Math.max(40, Math.floor(Math.min(width - margin * 2, availH) / gridN))
    readonly property int side: tileW * gridN

    function newPhoto() {
        photoUrl = "https://picsum.photos/seed/" + Math.floor(Math.random() * 1000000) + "/1000/1000"
        shuffle()
    }

    function cellToTile(tc) {
        var g = []
        for (var i = 0; i < gridN * gridN; i++) g.push(-1)
        for (var t = 0; t < tc.length; t++) g[tc[t]] = t
        return g
    }

    function isSolved(tc) {
        for (var t = 0; t < tc.length; t++) if (tc[t] !== t) return false
        return true
    }

    function shuffle() {
        var N = gridN
        var total = N * N
        var tc
        do {
            // start from the solved state and make random legal moves,
            // so every shuffle is guaranteed solvable
            var grid = []
            for (var i = 0; i < total; i++) grid.push(i < total - 1 ? i : -1)
            var e = total - 1
            var last = -1
            for (var k = 0; k < total * 40; k++) {
                var r = Math.floor(e / N), c = e % N
                var nb = []
                if (r > 0) nb.push(e - N)
                if (r < N - 1) nb.push(e + N)
                if (c > 0) nb.push(e - 1)
                if (c < N - 1) nb.push(e + 1)
                nb = nb.filter(function (x) { return x !== last })
                var pick = nb[Math.floor(Math.random() * nb.length)]
                grid[e] = grid[pick]
                grid[pick] = -1
                last = e
                e = pick
            }
            tc = []
            for (var t = 0; t < total - 1; t++) tc.push(0)
            for (var cell = 0; cell < total; cell++) if (grid[cell] >= 0) tc[grid[cell]] = cell
            emptyCell = e
        } while (isSolved(tc))
        tileCell = tc
        moves = 0
        solved = false
        peeking = false
    }

    // Tap a tile: if it shares a row/column with the gap, slide the whole line toward the gap.
    function tapCell(c) {
        if (solved || c === emptyCell) return
        var N = gridN
        var er = Math.floor(emptyCell / N), ec = emptyCell % N
        var r = Math.floor(c / N), cc = c % N
        if (r !== er && cc !== ec) return
        var step = (r === er) ? (cc > ec ? 1 : -1) : (r > er ? N : -N)
        var tc = tileCell.slice()
        var grid = cellToTile(tc)
        var cur = emptyCell
        while (cur !== c) {
            var nxt = cur + step
            grid[cur] = grid[nxt]
            tc[grid[cur]] = cur
            cur = nxt
        }
        emptyCell = c
        tileCell = tc
        moves++
        if (isSolved(tc)) solved = true
    }

    function setSize(n) {
        gridN = n
        shuffle()
    }

    Component.onCompleted: newPhoto()

    // ---- reusable button ----
    component Btn: Rectangle {
        property alias label: lbl.text
        property bool active: false
        signal tapped
        radius: 14
        color: active ? "black" : "white"
        border.color: "black"
        border.width: 3
        Text {
            id: lbl
            anchors.fill: parent
            anchors.margins: 10
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: parent.active ? "white" : "black"
            font.pixelSize: Math.round(parent.height * 0.38)
            fontSizeMode: Text.Fit
            minimumPixelSize: 10
            wrapMode: Text.NoWrap
            elide: Text.ElideNone
            font.bold: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.tapped()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "white"
    }

    // ---- header ----
    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.headerH

        Text {
            anchors.left: parent.left
            anchors.leftMargin: root.margin
            anchors.verticalCenter: parent.verticalCenter
            text: "Slide Puzzle"
            font.pixelSize: Math.round(root.headerH * 0.55)
            font.bold: true
            color: "black"
        }
        Btn {
            anchors.right: parent.right
            anchors.rightMargin: root.margin
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(root.unit * 0.26)
            height: Math.round(root.headerH * 0.8)
            label: "Close"
            onTapped: root.close()
        }
    }

    // ---- info line ----
    Text {
        id: info
        anchors.top: header.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        height: root.infoH
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: Math.round(root.infoH * 0.6)
        color: "black"
        text: root.solved ? ("Solved in " + root.moves + " moves!")
                          : ("Moves: " + root.moves)
    }

    // ---- board ----
    Item {
        id: board
        width: root.side
        height: root.side
        anchors.horizontalCenter: parent.horizontalCenter
        y: header.height + root.infoH + Math.max(0, (root.availH - root.side) / 2)

        Rectangle {
            anchors.fill: parent
            color: "#e4e4e4"
            border.color: "black"
            border.width: 4
        }

        // invisible probe: drives the loading / error status
        Image {
            id: probe
            visible: false
            source: root.photoUrl
            sourceSize: Qt.size(root.side, root.side)
            asynchronous: true
            cache: true
        }

        Repeater {
            model: probe.status === Image.Ready ? root.gridN * root.gridN - 1 : 0
            delegate: Item {
                id: tile
                property int cell: root.tileCell.length > index ? root.tileCell[index] : index
                property int homeCol: index % root.gridN
                property int homeRow: Math.floor(index / root.gridN)
                x: (cell % root.gridN) * root.tileW
                y: Math.floor(cell / root.gridN) * root.tileW
                width: root.tileW
                height: root.tileW
                clip: true

                Image {
                    x: -tile.homeCol * root.tileW
                    y: -tile.homeRow * root.tileW
                    width: root.side
                    height: root.side
                    source: root.photoUrl
                    sourceSize: Qt.size(root.side, root.side)
                    fillMode: Image.Stretch
                    cache: true
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: "black"
                    border.width: 3
                }
                Rectangle {
                    visible: root.showNumbers
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.margins: 8
                    width: numText.width + 20
                    height: numText.height + 6
                    radius: 8
                    color: "white"
                    border.color: "black"
                    border.width: 2
                    Text {
                        id: numText
                        anchors.centerIn: parent
                        text: index + 1
                        font.pixelSize: Math.round(root.tileW * 0.18)
                        font.bold: true
                        color: "black"
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.tapCell(tile.cell)
                }
            }
        }

        // full photo: shown while peeking and once solved
        Image {
            anchors.fill: parent
            anchors.margins: 4
            visible: probe.status === Image.Ready && (root.peeking || root.solved)
            source: root.photoUrl
            sourceSize: Qt.size(root.side, root.side)
            fillMode: Image.Stretch
            cache: true
            MouseArea {
                anchors.fill: parent
                onClicked: root.peeking = false
            }
        }

        // loading / error overlay
        Rectangle {
            anchors.fill: parent
            visible: probe.status !== Image.Ready
            color: "white"
            border.color: "black"
            border.width: 4
            Column {
                anchors.centerIn: parent
                spacing: root.margin
                width: parent.width * 0.8
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    font.pixelSize: Math.round(root.unit * 0.05)
                    font.bold: true
                    color: "black"
                    text: probe.status === Image.Error ? "Couldn't fetch a photo.\nIs Wi-Fi on?"
                                                         : "Fetching a random photo..."
                }
                Btn {
                    visible: probe.status === Image.Error
                    height: root.btnH
                    width: parent.width * 0.6
                    anchors.horizontalCenter: parent.horizontalCenter
                    label: "Try again"
                    onTapped: root.newPhoto()
                }
            }
        }
    }

    // ---- controls ----
    Column {
        id: controls
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.margin
        spacing: root.margin

        Row {
            width: parent.width
            spacing: root.margin
            readonly property real bw: (width - spacing * 3) / 4
            Btn { height: root.btnH; width: parent.bw; label: "Photo"; onTapped: root.newPhoto() }
            Btn { height: root.btnH; width: parent.bw; label: "Shuffle"; onTapped: root.shuffle() }
            Btn { height: root.btnH; width: parent.bw; label: "Peek"; active: root.peeking; onTapped: root.peeking = !root.peeking }
            Btn { height: root.btnH; width: parent.bw; label: "123"; active: root.showNumbers; onTapped: root.showNumbers = !root.showNumbers }
        }
        Row {
            width: parent.width
            spacing: root.margin
            readonly property real bw: (width - spacing * 2) / 3
            Btn { height: root.btnH; width: parent.bw; label: "3 x 3"; active: root.gridN === 3; onTapped: root.setSize(3) }
            Btn { height: root.btnH; width: parent.bw; label: "4 x 4"; active: root.gridN === 4; onTapped: root.setSize(4) }
            Btn { height: root.btnH; width: parent.bw; label: "5 x 5"; active: root.gridN === 5; onTapped: root.setSize(5) }
        }
    }
}
