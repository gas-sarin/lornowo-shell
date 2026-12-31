// Bateria: escolhe o modo de energia (manual ou automatico) e avisa quando esta acabando.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: raiz
    property int nivel: 100
    property bool carregando: false
    property string aplicado: ""
    property int avisado: 101          // ultimo patamar que ja mostrou o aviso
    property bool aviso: false
    readonly property string modo: {
        if (!carregando && nivel <= Visual.bat_auto_super) return "super"
        if (!carregando && nivel <= Visual.bat_auto_eco && Visual.bat_modo === "normal") return "economia"
        return Visual.bat_modo
    }
    onModoChanged: aplicar()
    function aplicar() {
        if (modo === aplicado) return
        aplicado = modo
        Quickshell.execDetached(["lornowoctl", "modo", modo])
    }
    function conferir() {
        if (carregando) { avisado = 101; aviso = false; return }
        const patamar = nivel <= 5 ? 5 : nivel <= Visual.bat_aviso ? Visual.bat_aviso : 101
        if (patamar < avisado) { avisado = patamar; aviso = true; Quickshell.execDetached(["lornowoctl", "acordar"]) }
    }
    Process {
        id: ler
        command: ["lornowoctl", "bat"]
        stdout: StdioCollector { onStreamFinished: {
            try { const b = JSON.parse(text); raiz.nivel = b.p; raiz.carregando = b.s === "CHARGING" || b.s === "FULL" } catch (e) { return }
            raiz.conferir(); raiz.aplicar()
        } }
    }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: ler.running = true }

    PanelWindow {
        visible: raiz.aviso
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "lornowo-bateria"
        color: "#99000000"
        Rectangle {
            anchors.centerIn: parent
            width: 560; height: corpo.height + 60; radius: Visual.p_cartao_raio; color: "#26233a"
            Column {
                id: corpo
                anchors.centerIn: parent; width: parent.width - 60; spacing: 22
                Text { anchors.horizontalCenter: parent.horizontalCenter; color: "#eb6f92"; font.family: "JetBrainsMono Nerd Font"
                       font.pixelSize: 34; text: "\uf243  Bateria em " + raiz.nivel + "%" }
                Repeater {
                    model: [{ t: "Ativar economia", m: "economia" }, { t: "Super economia", m: "super" }, { t: "Agora nao", m: "" }]
                    delegate: Rectangle {
                        required property var modelData
                        width: corpo.width; height: 78; radius: Visual.p_cartao_raio; color: toque.pressed ? "#56526e" : "#393552"
                        Text { anchors.centerIn: parent; text: parent.modelData.t; color: "#e0def4"; font.pixelSize: 26 }
                        MouseArea { id: toque; anchors.fill: parent
                            onClicked: { if (parent.modelData.m !== "") Quickshell.execDetached(["visual", "set", "bat_modo", parent.modelData.m]); raiz.aviso = false } }
                    }
                }
            }
        }
    }
}
