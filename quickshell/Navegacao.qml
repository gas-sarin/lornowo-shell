// Barra de 3 botoes: apps, janelas abertas e fechar a janela. Liga em Configuracoes > Gestos.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    visible: Visual.nav === 1
    anchors { left: true; right: true; bottom: true }
    implicitHeight: 76
    exclusiveZone: 76
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "lornowo-nav"
    color: Tema.base
    Row {
        anchors.fill: parent
        Repeater {
            model: [{ g: "\uf00a", a: "apps" }, { g: "\uf2d2", a: "visao" }, { g: "\uf00d", a: "fechar" }]
            delegate: Rectangle {
                required property var modelData
                width: parent.width / 3; height: parent.height
                color: toque.pressed ? "#44415a" : "transparent"
                Text { anchors.centerIn: parent; text: parent.modelData.g; color: Tema.text
                       font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 30 }
                MouseArea { id: toque; anchors.fill: parent
                    onClicked: Quickshell.execDetached(["lornowoctl", "acao", parent.modelData.a]) }
            }
        }
    }
}
