import Quickshell
import Quickshell.Io
import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick.Controls
import "../config.js" as Config

PanelWindow {
    id: launcher
    visible: false
    implicitWidth: 500
    implicitHeight: 420
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    property var apps: DesktopEntries.applications.values
        .filter(app => app.name.toLowerCase().includes(search.text.toLowerCase()))
        .sort((a, b) => a.name.localeCompare(b.name))

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function launch(app) {
        if (app.runInTerminal) {
            Quickshell.execDetached({
                command: ["kitty", "-e", ...app.command],
                workingDirectory: app.workingDirectory
            })
        } 
        else {
            app.execute()
        }
        launcher.visible = false
    }

    onVisibleChanged: {
        if (visible) {
            search.text = ""
            list.currentIndex = 0
            search.forceActiveFocus()
        }
    }

    IpcHandler {
        target: "apps"
        function toggle(): void {
            launcher.visible = !launcher.visible
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: "#15161e"
        border.color: "#2a2b36"

        TextField {
            id: search
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            placeholderText: "Search apps..."
            color: "#e8e8ee"
            font.pixelSize: 16
            background: Rectangle {
                radius: 10
                color: "#1f2029"
            }

            onTextChanged: list.currentIndex = 0
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onEscapePressed: launcher.visible = false
            onAccepted: {
                if (launcher.apps.length > 0 && list.currentIndex >= 0) {
                    launcher.launch(launcher.apps[list.currentIndex])
                }
            }
        }

        ListView {
            id: list
            anchors {
                top: search.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 12
            }
            clip: true
            model: launcher.apps

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: list.width
                height: 44
                radius: 10
                color: ListView.isCurrentItem ? "#2a2b36" : "transparent"

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    IconImage {
                        implicitSize: 28
                        source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name
                        color: "#e8e8ee"
                        font.pixelSize: 15
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: list.currentIndex = index
                    onClicked: launcher.launch(modelData)
                }
            }
        }
    }
}

