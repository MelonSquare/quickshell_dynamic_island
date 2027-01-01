import Quickshell
import QtQuick
import QtQuick.Controls
import qs.common
import qs.island

Board {
    id: page
    topPadding: 10          // same as ControlCenterPage
    implicitWidth: 360      // same as ControlCenterPage, so the pill keeps its width

    // Months away from the current one: -1 = previous, +1 = next
    property int monthOffset: 0

    readonly property date today: clock.date
    readonly property date shown: new Date(today.getFullYear(),
                                           today.getMonth() + monthOffset, 1)
    // Both ends of the header are this wide, and the outer day columns sit under them
    readonly property int edgeSlot: 30

    // Fixed locale: English names, week starting on Sunday
    readonly property var calendarLocale: Qt.locale("en_US")

    // The parent is BoardPager's Loader, which is the PathView delegate
    readonly property bool current: parent ? parent.PathView.isCurrentItem : true

    // Come back to this month after leaving the page or closing the board
    onCurrentChanged: monthOffset = 0
    onVisibleChanged: monthOffset = 0

    // Only the date matters, so waking up once an hour is enough
    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    // Board measures its first child only, so everything lives in this Column
    Column {
        width: page.implicitWidth
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        // Header
        Item {
            width: parent.width
            implicitHeight: 30

            Row {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                spacing: 6

                // Same width as the > button, so both ends mirror each other
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: page.edgeSlot
                    horizontalAlignment: Text.AlignHCenter
                    text: "\udb80\udced"   // nf-md-calendar
                    color: Theme.accent
                    font.family: "Symbols Nerd Font"
                    font.pixelSize: 22
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: grid.title       // e.g. "December 2026"
                    color: Theme.textBright
                    font.pixelSize: 19
                }
            }

            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6

                Rectangle {
                    width: 64
                    height: 30
                    radius: 8
                    color: todayArea.containsMouse ? Theme.overlay : Theme.surface
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text {
                        anchors.centerIn: parent
                        text: "Today"
                        color: Theme.text
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: todayArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.monthOffset = 0
                    }
                }
                IconButton {
                    radius: width / 2
                    icon: "\uf104"   // nf-fa-angle_left
                    onClicked: page.monthOffset--
                }
                IconButton {
                    radius: width / 2
                    icon: "\uf105"   // nf-fa-angle_right
                    onClicked: page.monthOffset++
                }
            }
        }

        // Weekday names and dates
        // Wider than the header: day text is centred in its cell, so the outer
        // cells must overhang for their centres to reach the header's ends
        Column {
            id: days

            // Solves: cell / 2 - overhang = edgeSlot / 2, cell = (width + 2 * overhang) / 7
            readonly property real overhang: (parent.width - 7 * page.edgeSlot) / 12

            x: -Math.ceil(overhang)   // whole pixels keep text sharp
            width: parent.width + 2 * overhang
            spacing: 4

            DayOfWeekRow {
                width: parent.width
                locale: page.calendarLocale
                padding: 0
                spacing: 0

                delegate: Text {
                    required property string shortName

                    text: shortName.slice(0, 2)   // "Sun" -> "Su"
                    color: Theme.subtext
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Always 6 weeks, so the board's height never jumps between months
            MonthGrid {
                id: grid
                width: parent.width
                height: 6 * 32
                month: page.shown.getMonth()      // 0-based
                year: page.shown.getFullYear()
                locale: page.calendarLocale
                padding: 0
                spacing: 0

                delegate: Item {
                    id: cell

                    required property var model
                    readonly property bool inMonth: model.month === grid.month
                    // Compared with our clock, so it moves on at midnight
                    readonly property bool isToday: inMonth
                        && model.day === page.today.getDate()
                        && model.month === page.today.getMonth()
                        && model.year === page.today.getFullYear()

                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        radius: width / 2
                        color: Theme.textBright
                        visible: cell.isToday
                    }
                    Text {
                        anchors.centerIn: parent
                        text: cell.model.day
                        color: cell.isToday ? Theme.brightText
                             : cell.inMonth ? Theme.text : Theme.faint
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
