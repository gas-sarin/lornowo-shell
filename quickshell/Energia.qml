// Menu de energia (segurar power): voltar ao Android, reiniciar, desligar.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: raiz
    property bool aberto: false
    IpcHandler { target: "energia"; function abrir(): void { raiz.aberto = true } }

    PanelWindow {
        visible: raiz.aberto
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "lornowo-energia"
        color: "#cc000000"
        MouseArea { anchors.fill: parent; onClicked: raiz.aberto = false }
        Column {
            anchors.centerIn: parent
            spacing: 22
            Repeater {
                model: [{ g: "\uf17b", t: "Android", a: "sair" }, { g: "\uf021", t: "Reiniciar", a: "reiniciar" },
                        { g: "\uf011", t: "Desligar", a: "desligar" }]
                delegate: Rectangle {
                    required property var modelData
                    width: 380; height: 110; radius: Visual.p_cartao_raio; color: "#26233a"
                    scale: toque.pressed ? 0.95 : 1
                    Behavior on scale { NumberAnimation { duration: 90 } }
                    Text { anchors.centerIn: parent; color: "#e0def4"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 30
                           text: parent.modelData.g + "   " + parent.modelData.t }
                    MouseArea { id: toque; anchors.fill: parent
                        onClicked: { raiz.aberto = false; Quickshell.execDetached(["lornowoctl", parent.modelData.a]) } }
                }
            }
        }
    }
}
