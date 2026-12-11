import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import "../../config.js" as Config

Row {
	id: root
	spacing: 15

	Repeater {
		model: SystemTray.items

		delegate: Item {
			id: trayItem
			required property var modelData

			width: Config.bar.iconSize
			height: Config.bar.iconSize

			// Ocultar entradas sin icono o en estado Passive (udiskie en modo auto)
			visible: modelData.icon !== "" && modelData.status !== Status.Passive

			Image {
				anchors.fill: parent
				source: trayItem.modelData.icon
				sourceSize: Qt.size(trayItem.width * 2, trayItem.height * 2)
				smooth: true
				fillMode: Image.PreserveAspectFit
			}
		}
	}
}
