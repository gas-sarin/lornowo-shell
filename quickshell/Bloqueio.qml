// Tela de bloqueio. Sem PIN: toca em "desbloquear". Com PIN: lornowoctl pin 1234
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: raiz
    property string pin: ""
    property string digitado: ""
    property bool errado: false
    property string fundo: ""
    FileView {
        id: arqFundo
        path: Quickshell.env("HOME") + "/.config/lornowo/wall-lock"
        printErrors: false
        onLoaded: raiz.fundo = text().trim()
    }
    // apaga a tela sozinho depois de um tempo parado no bloqueio
    Timer { id: apagar; interval: Math.max(1, Visual.lk_apaga) * 1000
            running: trava.locked && Visual.lk_apaga > 0
            onTriggered: Quickshell.execDetached(["lornowoctl", "apagar"]) }

    IpcHandler {
        target: "bloqueio"
        function trancar(): void { arqPin.reload(); arqFundo.reload(); apagar.restart(); raiz.digitado = ""; trava.locked = true }
    }
    FileView {
        id: arqPin
        path: Quickshell.env("HOME") + "/.config/lornowo/pin"
        printErrors: false
        onLoaded: raiz.pin = text().trim()
        onLoadFailed: raiz.pin = ""
    }
    function tecla(t) {
        errado = false
        apagar.restart()
        if (t === "<") { digitado = digitado.slice(0, -1); return }
        digitado += t
        if (digitado.length < pin.length) return
        if (digitado === pin) trava.locked = false
        else errado = true
        digitado = ""
    }

    WlSessionLock {
        id: trava
        WlSessionLockSurface {
            color: Tema.base
            Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                    source: raiz.fundo !== "" ? "file://" + raiz.fundo : "" }
            Rectangle { anchors.fill: parent; color: "#000000"; opacity: raiz.fundo !== "" ? 0.35 : 0 }
            Column {
                anchors.centerIn: parent
                spacing: 28
                Text {
                    id: hora
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.family: "JetBrainsMono Nerd Font"; font.pixelSize: Visual.lk_tam; color: "#e0def4"
                    Timer { interval: 1000; running: trava.locked; repeat: true; triggeredOnStart: true
                            onTriggered: hora.text = Qt.formatTime(new Date(), Visual.lk_formato === "12h" ? "h:mm AP" : "HH:mm") }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: Visual.lk_data === 1
                    font.pixelSize: 30; color: "#c4c0d8"
                    text: hora.text && new Date().toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM")
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: raiz.pin !== ""
                    font.pixelSize: 34; color: raiz.errado ? "#eb6f92" : "#908caa"
                    text: raiz.errado ? "PIN errado" : "\u25cf ".repeat(raiz.digitado.length) + "\u25cb ".repeat(Math.max(0, raiz.pin.length - raiz.digitado.length))
                }
                Grid {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: raiz.pin !== ""
                    columns: 3; spacing: 18
                    Repeater {
                        model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "<"]
                        delegate: Rectangle {
                            required property string modelData
                            width: 130; height: 130; radius: 65; opacity: modelData === "" ? 0 : 1
                            color: toque.pressed ? "#44415a" : "#26233a"
                            Text { anchors.centerIn: parent; text: parent.modelData === "<" ? "\u232b" : parent.modelData; color: "#e0def4"; font.pixelSize: 40 }
                            MouseArea { id: toque; anchors.fill: parent; enabled: parent.modelData !== ""; onClicked: raiz.tecla(parent.modelData) }
                        }
                    }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: raiz.pin === ""
                    width: 340; height: 96; radius: 48; color: "#26233a"
                    Text { anchors.centerIn: parent; text: "desbloquear"; color: "#e0def4"; font.pixelSize: 28 }
                    MouseArea { anchors.fill: parent; onClicked: trava.locked = false }
                }
            }
        }
    }
}
