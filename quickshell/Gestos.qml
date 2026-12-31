// Gestos de um dedo a partir das bordas: faixas finas e invisiveis. Borda "nenhuma" = sem faixa.
import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    component Borda: PanelWindow {
        id: faixa
        property string acao: "nenhum"
        property int dx: 0            // direcao "para dentro" da tela
        property int dy: 0
        visible: acao !== "nenhum"
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "lornowo-gesto"
        MouseArea {
            anchors.fill: parent
            property real x0
            property real y0
            property bool feito: false
            onPressed: e => { x0 = e.x; y0 = e.y; feito = false }
            onPositionChanged: e => {
                if (!feito && (e.x - x0) * faixa.dx + (e.y - y0) * faixa.dy > Visual.ge_dist) {
                    feito = true
                    Quickshell.execDetached(["lornowoctl", "acao", faixa.acao])
                }
            }
        }
    }
    Borda { acao: Visual.ge_cima; dy: 1; anchors { left: true; right: true; top: true } implicitHeight: Visual.ge_larg }
    Borda { acao: Visual.ge_esq; dx: 1; anchors { left: true; top: true; bottom: true } implicitWidth: Visual.ge_larg }
    Borda { acao: Visual.ge_dir; dx: -1; anchors { right: true; top: true; bottom: true } implicitWidth: Visual.ge_larg }
    Borda { acao: Visual.nav === 1 ? "nenhum" : Visual.ge_baixo; dy: -1; anchors { left: true; right: true; bottom: true } implicitHeight: Visual.ge_larg }
}
