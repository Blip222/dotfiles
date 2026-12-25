import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Grid.Widgets

PanelWindow {
    id: gridWindow

    WlrLayershell.layer: WlrLayer.Overlay
    // Follows whichever widget currently holds focus
    WlrLayershell.keyboardFocus: inputWidget.hasFocus ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Widget {
        id: inputWidget

        rectangleWidth: 200
        rectangleHeight: 140
        startingX: 300
        startingY: 100
        hasFocus: true

        Rectangle {
            id: container

            property string bashVar: ""

            anchors.fill: parent
            color: "transparent"

            Text {
                height: 60
                text: container.bashVar
                color: "#cdd6f4"

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
            }

            TextInput {
                id: textInput

                height: 70
                color: "transparent"
                font.pixelSize: 14
                focus: inputWidget.hasFocus
                onAccepted: {
                    container.bashVar = textInput.text;
                    textInput.focus = false;
                    inputWidget.hasFocus = false; // Releases Exclusive focus on gridWindow
                }

                anchors {
                    right: parent.right
                    left: parent.left
                    bottom: parent.bottom
                    margins: 10
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    onClicked: {
                        root.hasFocus = true;
                        textInput.forceActiveFocus();
                    }
                }
            }
        }
    }
}
