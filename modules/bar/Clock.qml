import Quickshell
import QtQuick

import "../../config.js" as Config

Text {
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}

	color: Config.colors.text

	font {
		pointSize: Config.bar.fontSize
		bold: true
		family: Config.global.fontFamily
	}

	text: clock.date.toLocaleString(Qt.locale(), "d MMM HH:mm")
}
