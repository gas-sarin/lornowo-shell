// Barra de botoes (3 a 5), opcional. Tudo se ajusta em Configuracoes > Gestos.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: barra
    readonly property var glifos: ({ ws_ant: "\uf060", ws_prox: "\uf061", apps: "\uf00a", painel: "\uf1de", visao: "\uf2d2",
        notif: "\uf0f3", teclado: "\uf11c", terminal: "\uf120", fechar: "\uf00d", bloquear: "\uf023", energia: "\uf011",
        temporizador: "\uf017", sair: "\uf17b", nenhum: "" })
    visible: Visual.nav === 1
    anchors { left: true; right: true; bottom: true }
    margins { left: Visual.nav_margem; right: Visual.nav_margem; bottom: Visual.nav_margem }
    implicitHeight: Visual.nav_alt
    exclusiveZone: Visual.nav_alt
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "lornowo-nav"
    color: "transparent"
    Rectangle {
        anchors.fill: parent
        radius: Visual.nav_margem > 0 ? height / 2 : 0
        color: Qt.rgba(Tema.base.r, Tema.base.g, Tema.base.b, Visual.nav_opac / 100)
    }
    Row {
        anchors.fill: parent
        Repeater {
            model: [Visual.nav_1, Visual.nav_2, Visual.nav_3, Visual.nav_4, Visual.nav_5].slice(0, Visual.nav_qtd)
            delegate: Rectangle {
                required property string modelData
                width: parent.width / Visual.nav_qtd; height: parent.height; radius: height / 2
                color: toque.pressed ? "#8044415a" : "transparent"
                Text { anchors.centerIn: parent; text: barra.glifos[parent.modelData] || ""; color: Tema.text
                       font.family: "JetBrainsMono Nerd Font"; font.pixelSize: Visual.nav_ico }
                MouseArea { id: toque; anchors.fill: parent
                    onClicked: Quickshell.execDetached(["lornowoctl", "acao", parent.modelData]) }
            }
        }
    }
}
