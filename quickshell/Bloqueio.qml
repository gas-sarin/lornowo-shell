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
    property int erros: 0
    property int espera: 0             // segundos restantes depois de errar demais
    property bool escuro: false        // tela apagada: ignora toques
    property bool saindo: false
    signal tremer()
    Timer { interval: 1000; repeat: true; running: raiz.espera > 0; onTriggered: raiz.espera-- }
    Timer { id: abrir; interval: 220; onTriggered: trava.locked = false }
    function destravar() { apagar.stop(); erros = 0; saindo = true; abrir.restart() }
    property string fundo: ""
    FileView {
        id: arqFundo
        path: Quickshell.env("HOME") + "/.config/lornowo/wall-lock"
        printErrors: false
        onLoaded: raiz.fundo = text().trim()
    }
    // apaga a tela sozinho depois de um tempo parado no bloqueio
    Timer { id: apagar; interval: Math.max(1, Visual.lk_apaga) * 1000
            onTriggered: if (trava.locked && !raiz.saindo) Quickshell.execDetached(["lornowoctl", "apagar"]) }
    function armar() { if (Visual.lk_apaga > 0 && !saindo) apagar.restart(); else apagar.stop() }
    function vibrar(ms) { if (Visual.vibra === 1) Quickshell.execDetached(["lornowoctl", "vibrar", String(ms)]) }

    IpcHandler {
        target: "bloqueio"
        function trancado(): bool { return trava.locked }
        function escurecer(v: int): void { raiz.escuro = v === 1; if (raiz.escuro) apagar.stop(); else if (trava.locked) raiz.armar() }
        function trancar(): void { raiz.saindo = false; arqPin.reload(); arqFundo.reload(); raiz.digitado = ""; trava.locked = true; raiz.armar() }
    }
    FileView {
        id: arqPin
        path: Quickshell.env("HOME") + "/.config/lornowo/pin"
        printErrors: false
        onLoaded: raiz.pin = text().trim()
        onLoadFailed: raiz.pin = ""
    }
    function tecla(t) {
        if (espera > 0) return
        errado = false
        armar()
        vibrar(Visual.vibra_ms)
        if (t === "<") { digitado = digitado.slice(0, -1); return }
        digitado += t
        if (digitado.length < pin.length) return
        if (digitado === pin) destravar()
        else {
            errado = true; tremer(); vibrar(200); erros++
            if (Visual.lk_tentativas > 0 && erros >= Visual.lk_tentativas) { espera = Visual.lk_espera; erros = 0 }
        }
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
                id: corpo
                property bool pronto: false
                Component.onCompleted: pronto = true
                anchors.centerIn: parent
                anchors.verticalCenterOffset: raiz.saindo ? -120 : pronto ? 0 : 90
                opacity: pronto && !raiz.saindo ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 220 } }
                Behavior on anchors.verticalCenterOffset { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                SequentialAnimation {
                    id: balanco
                    NumberAnimation { target: corpo; property: "anchors.horizontalCenterOffset"; to: -28; duration: 50 }
                    NumberAnimation { target: corpo; property: "anchors.horizontalCenterOffset"; to: 28; duration: 80 }
                    NumberAnimation { target: corpo; property: "anchors.horizontalCenterOffset"; to: -14; duration: 60 }
                    NumberAnimation { target: corpo; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
                }
                Connections { target: raiz; function onTremer() { balanco.restart() } }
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
                    text: raiz.espera > 0 ? "espere " + raiz.espera + " s" : raiz.errado ? "PIN errado" : "\u25cf ".repeat(raiz.digitado.length) + "\u25cb ".repeat(Math.max(0, raiz.pin.length - raiz.digitado.length))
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
                            scale: toque.pressed ? 0.9 : 1
                            Behavior on scale { NumberAnimation { duration: 90 } }
                            Behavior on color { ColorAnimation { duration: 120 } }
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
                    MouseArea { anchors.fill: parent; onClicked: raiz.destravar() }
                }
            }
            MouseArea { anchors.fill: parent; enabled: raiz.escuro; visible: enabled }
        }
    }
}
