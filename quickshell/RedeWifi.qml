// Lista de redes Wi-Fi: toca para conectar; pede a senha so quando a rede e nova.
import QtQuick
import Quickshell.Io

Column {
    id: menu
    property string ctl
    property color cTexto
    property color cSub
    property color cDestaque
    property color cCartao
    property color cAtivo
    property color cMudo
    property string fonte

    function fundo(c) { return Qt.rgba(c.r, c.g, c.b, Visual.p_cartao_opac / 100) }
    property var redes: []
    property string escolhida: ""
    property string aviso: ""
    readonly property bool digitando: escolhida !== ""
    spacing: Visual.p_gap

    function atualizar() { if (!lista.running) lista.running = true }
    function conectar(nome, senha) {
        if (liga.running) return
        aviso = "conectando em " + nome + "..."
        escolhida = ""
        liga.command = [ctl, "conectar", nome, senha]
        liga.running = true
    }

    Process {
        id: lista
        command: [menu.ctl, "redes"]
        stdout: StdioCollector { onStreamFinished: { try { menu.redes = JSON.parse(text) } catch (e) { menu.redes = [] } } }
    }
    Process {
        id: liga
        stdout: StdioCollector { onStreamFinished: { menu.aviso = text.trim() === "ok" ? "" : text.trim(); menu.atualizar() } }
    }
    onVisibleChanged: if (!visible) escolhida = ""
    Timer { interval: 10000; repeat: true; triggeredOnStart: true; running: menu.visible && !menu.digitando; onTriggered: menu.atualizar() }

    Text { visible: menu.aviso !== ""; width: parent.width; wrapMode: Text.Wrap; color: menu.cDestaque; font.family: menu.fonte; font.pixelSize: Visual.fs(14); text: menu.aviso }

    Repeater {
        model: menu.redes
        delegate: Column {
            required property var modelData
            readonly property bool aberta: menu.escolhida === modelData.n
            width: menu.width
            spacing: 4
            Rectangle {
                width: parent.width; height: 62; radius: Visual.p_cartao_raio
                color: menu.fundo(modelData.ativa ? menu.cAtivo : menu.cCartao)
                border.width: Visual.p_cartao_borda; border.color: menu.cMudo
                opacity: toque.pressed ? 0.7 : 1
                Text {
                    id: glifo
                    anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                    font.family: menu.fonte; font.pixelSize: Visual.fs(22); text: "\uf1eb"
                    color: modelData.ativa ? Tema.base : menu.cDestaque
                    opacity: 0.4 + 0.6 * modelData.s / 100
                }
                Text {
                    anchors { left: glifo.right; leftMargin: 14; right: estado.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    elide: Text.ElideRight; textFormat: Text.PlainText; font.family: menu.fonte; font.pixelSize: Visual.fs(16)
                    color: modelData.ativa ? Tema.base : menu.cTexto; text: modelData.n
                }
                Text {
                    id: estado
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    font.family: menu.fonte; font.pixelSize: Visual.fs(12); color: modelData.ativa ? Tema.base : menu.cSub
                    text: (modelData.ativa ? "conectada  " : modelData.salva ? "salva  " : modelData.seg ? "\uf023  " : "") + modelData.s + "%"
                }
                MouseArea {
                    id: toque; anchors.fill: parent
                    onClicked: {
                        if (modelData.ativa) return
                        if (modelData.salva || !modelData.seg) menu.conectar(modelData.n, "")
                        else menu.escolhida = aberta ? "" : modelData.n
                    }
                }
            }
            Rectangle {
                visible: aberta; width: parent.width; height: visible ? 56 : 0; radius: Visual.p_cartao_raio
                color: menu.fundo(menu.cCartao); border.width: 2; border.color: menu.cDestaque
                TextInput {
                    id: senha
                    anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; font.family: menu.fonte; font.pixelSize: Visual.fs(16); color: menu.cTexto
                    echoMode: TextInput.Password; inputMethodHints: Qt.ImhSensitiveData
                    onVisibleChanged: if (visible) forceActiveFocus(); else text = ""
                    onAccepted: if (text.length >= 8) menu.conectar(modelData.n, text)
                }
                Text { anchors.centerIn: parent; visible: senha.text === ""; color: menu.cSub; font.family: menu.fonte; font.pixelSize: Visual.fs(12); text: "senha, depois Enter" }
            }
        }
    }
}
