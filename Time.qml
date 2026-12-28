pragma Singleton

import Quickshell // for PanelWindow
import QtQuick // for Text

Singleton {
    id: root;
    readonly property string time: {
        Qt.formatDateTime(clock.date, "hh : mm")
        // 기본 형식에서는 hh:mm 을 쓰고,
        // 확장된 형식에서는 ddd MMM d hh:mm:ss 가 맞을 듯.
    }
    readonly property string dateTime: {
        Qt.formatDateTime(clock.date, "ddd MMM d   hh : mm : ss")
    }

    SystemClock {
        id: clock;
        precision: SystemClock.Seconds;
    }
}
