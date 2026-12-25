import QtQuick
import Quickshell
import Quickshell.Wayland
import "Widgets/BashVar"
import "Widgets/Sound"

ShellRoot {
    Variants {
        model: Quickshell.screens

        // qmllint disable uncreatable-type
        PanelWindow {
            required property var modelData

            screen: modelData
            // Set window flags to behave like a background layer
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            // Canvas container allowing free dragging movement across the screen
            Item {
                anchors.fill: parent
                opacity: 0.9

                //SoundWidget{}
                ValueWidget {
                }

            }

        }

    }

}
