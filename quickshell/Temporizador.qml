// Temporizador: conta mesmo com a tela apagada; no fim acende, vibra e avisa.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: raiz
    property bool aberto: false
    property bool tocando: false
    property double fim: 0
    property int resta: 0
    function texto(s) { return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2) }
    function comecar(min) { fim = Date.now() + min * 60000; resta = min * 60; aberto = false }
    function parar() { fim = 0; resta = 0; tocando = false; aberto = false }
    IpcHandler { target: "timer"; function abrir(): void { raiz.aberto = true } }
    Timer { interval: 500; repeat: true; running: raiz.fim > 0
        onTriggered: {
            raiz.resta = Math.max(0, Math.ceil((raiz.fim - Date.now()) / 1000))
            if (raiz.resta === 0) { raiz.fim = 0; raiz.tocando = true; raiz.aberto = true
                Quickshell.execDetached(["lornowoctl", "acordar"]) }
        } }
    Timer { interval: 1200; repeat: true; triggeredOnStart: true; running: raiz.tocando
        onTriggered: Quickshell.execDetached(["lornowoctl", "vibrar", "600"]) }

    PanelWindow {
        visible: raiz.aberto
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "lornowo-timer"
        color: "#cc000000"
        MouseArea { anchors.fill: parent; onClicked: if (!raiz.tocando) raiz.aberto = false }
        Column {
            anchors.centerIn: parent
            spacing: 18
            Text { anchors.horizontalCenter: parent.horizontalCenter; color: "#e0def4"; font.pixelSize: 56
                   text: raiz.tocando ? "Tempo esgotado" : raiz.fim > 0 ? raiz.texto(raiz.resta) : "Temporizador" }
            Repeater {
                model: raiz.tocando || raiz.fim > 0 ? [0] : [1, 3, 5, 10, 15, 30, 60]
                delegate: Rectangle {
                    required property int modelData
                    width: 380; height: 84; radius: Visual.p_cartao_raio; color: toque.pressed ? "#56526e" : "#26233a"
                    Text { anchors.centerIn: parent; color: "#e0def4"; font.pixelSize: 28
                           text: parent.modelData === 0 ? "parar" : parent.modelData + " min" }
                    MouseArea { id: toque; anchors.fill: parent
                        onClicked: parent.modelData === 0 ? raiz.parar() : raiz.comecar(parent.modelData) }
                }
            }
        }
    }
}
