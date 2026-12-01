import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

import "../config.js" as Config

Scope {
    id: root
    property string buffer: ""
    property bool failed: false

    // Bloquear: qs ipc call lock lock
    IpcHandler {
        target: "lock"
        function lock(): void { sessionLock.locked = true }
    }

	SystemClock {
        id: clock
        precision: SystemClock.Minutes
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

			Column {
				anchors.centerIn: parent
                spacing: 50

				// Reloj
				Item {
					anchors.horizontalCenter: parent.horizontalCenter
					width: clockText.width
				    height: clockText.height

				    // Sombra
				    Text {
				        x: 3
				        y: 3
				        text: clockText.text
				        color: "#99000000"
				        font: clockText.font
				    }

					Text {
						id: clockText
					    text: Qt.formatDateTime(clock.date, "hh:mm")
					    color: "white"

						font {
							pointSize: 85
							bold: true
							family: Config.global.fontFamily
						}
					}
				}

				Rectangle {
					width: 400
	                height: 180
		            color: Config.colors.background
				    radius: Config.global.borderRadius
		            border.width: Config.global.borderWidth
					border.color: Config.colors.border

					Column {
			            anchors.horizontalCenter: parent.horizontalCenter
						anchors.verticalCenter: parent.verticalCenter
						spacing: 35

						// Usuario
						Text {
				            anchors.horizontalCenter: parent.horizontalLeft
				            color: "white"

							text: {
								const u = Quickshell.env("USER")
						        return u.charAt(0).toUpperCase() + u.slice(1)
						    }

							font {
								pointSize: 18
								bold: true
								family: Config.global.fontFamily
							}
						}

						Rectangle {
							width: 320
			                height: 45
							color: Config.colors.border
						    radius: Config.global.borderRadius
							border.width: Config.global.borderWidth
					        border.color: root.failed ? "#f38ba8" : Config.colors.border

							// Caracteres escritos
							TextInput {
						        anchors.fill: parent
							    anchors.margins: 10
								verticalAlignment: TextInput.AlignVCenter
			                    horizontalAlignment: TextInput.AlignHLeft
					            echoMode: TextInput.Password
							    color: "white"
					            focus: true
							    enabled: !pam.active

								font {
									pointSize: 15
									family: Config.global.fontFamily
								}

							    text: root.buffer
								    onTextEdited: { root.buffer = text; root.failed = false }
								    onAccepted: if (root.buffer !== "" && !pam.active) pam.start()
							        Component.onCompleted: forceActiveFocus()
							}
						}
					}
				}
			}
        }
    }
}
