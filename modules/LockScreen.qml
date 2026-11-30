import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

Scope {
    id: root
    property string buffer: ""
    property bool failed: false

    // Bloquear: qs ipc call lock lock
    IpcHandler {
        target: "lock"
        function lock(): void { sessionLock.locked = true }
    }

    PamContext {
        id: pam
        config: "login"

        onResponseRequiredChanged: if (responseRequired) respond(root.buffer)

        onCompleted: result => {
            if (result === PamResult.Success) sessionLock.locked = false
            else root.failed = true
            root.buffer = ""
        }
    }

    WlSessionLock {
        id: sessionLock

        WlSessionLockSurface {
            color: "black"

            Image {
                anchors.fill: parent
                source: "file://" + Quickshell.env("HOME") + "/.local/share/backgrounds/bg"
                fillMode: Image.PreserveAspectCrop
            }

            Rectangle {
                anchors.centerIn: parent
                width: 320
                height: 52
                radius: 12
                color: "#99000000"
                border.width: 2
                border.color: root.failed ? "#f38ba8" : "#80ffffff"

                TextInput {
                    anchors.fill: parent
                    anchors.margins: 14
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    echoMode: TextInput.Password
                    color: "white"
                    font.pixelSize: 20
                    focus: true
                    enabled: !pam.active

                    text: root.buffer
                    onTextEdited: { root.buffer = text; root.failed = false }
                    onAccepted: if (root.buffer !== "" && !pam.active) pam.start()
                    Component.onCompleted: forceActiveFocus()
                }
            }
        }
    }
}
