import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

// Disclaimer: Nerd fonts HEAVILY recommended.

PanelWindow {
    id: root
    WlrLayershell.namespace: "quickshell:bar"

    PwObjectTracker {
      objects: [ Pipewire.defaultAudioSink ]
    }

    // Colors - Catppuccin Palettes
    property color colCrust: "#181926"
    property color colMantle: "#292c3c"
    property color colBase: "#303446"
    property color colSurface0: "#414559"
    property color colSurface1: "#51576d"
    property color colSurface2: "#626880"
    property color colOverlay0: "#737994"
    property color colOverlay1: "#838ba7"
    property color colOverlay2: "#949cbb"
    property color colSubtext0: "#a5adce"
    property color colSubtext1: "#b5bfe2"
    property color colText: "#cad3f5"
    property color colLavender: "#babbf1"
    property color colBlue: "#8caaee"
    property color colSapphire: "#85c1dc"
    property color colSky: "#99d1db"
    property color colTeal: "#81c8be"
    property color colGreen: "#a6d189"
    property color colYellow: "#e5c890"
    property color colPeach: "#ef9f76"
    property color colMaroon: "#ea999c"
    property color colRed: "#e78284"
    property color colMauve: "#ca9ee6"
    property color colPink: "#f4b8e4"
    property color colFlamingo: "#eebebe"
    property color colRosewater: "#f2d5cf"

    property string fontFamily: "JetBrainsMono Nerd Font"
    property int fontSize: 13

    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: 30
    color: Qt.rgba(root.colCrust.r, root.colCrust.g, root.colCrust.b, 0.25)
 
    Process { id: bluetoothLaunchProc; command: ["fish", "-c", "bluetui"] }
    Process { id: audioLaunchProc; command: ["pwvucontrol"] }
    Process { id: pickerLaunchProc; command: ["bash", "-c", "hyprpicker -a"]}
    Process { id: powerLaunchProc; command: ["wlogout"] }

    Item {
        anchors.fill: parent
        anchors.margins: 8

        // --- Left section ---

        RowLayout {
        id: leftRow
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            id: overviewButton
            implicitWidth: overviewText.implicitWidth + 9
            implicitHeight: 24
            radius: 4
            color: overviewArea.containsMouse ? root.colLavender : "transparent"

            Text {
                id: overviewText
                anchors.centerIn: parent
                text: ""
                color: overviewArea.containsMouse ? root.colCrust : root.colText
                font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
            }

            MouseArea {
                id: overviewArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {} // wire up to your overview/expose plugin if you have one
            }
        }

        Text {
            id: stupidassSeperator
            text: "・"
            color: root.colText
            font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
        }

        Text {
            id: windowTitle
            text: Hyprland.activeToplevel?.title ?? ""
            color: root.colText
            elide: Text.ElideRight
            Layout.maximumWidth: 280
            font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
        }
        } // end leftRow



        // --- Middle (workspaces) - independently centered on the bar ---

        RowLayout {
        id: workspaceRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: Hyprland.workspaces.values

            Text {
                required property var modelData
                property bool isActive: Hyprland.focusedWorkspace?.id === modelData.id
                text: modelData.name
                color: isActive ? colLavender : colOverlay1
                font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = '" + modelData.id + "'})")
                }
            }
        }
        } // end workspaceRow

        // --- Right section ---

        RowLayout {
        id: rightRow
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        // --- Right section: launchers ---

        Rectangle {
            id: mprisWidget
            implicitWidth: row.implicitWidth + 16
            implicitHeight: 24
            color: "transparent"

            property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null

            RowLayout {
                id: row
                anchors.centerIn: parent
                spacing: 6

                Text {
                    visible: mprisWidget.player !== null
                    text: mprisWidget.player && mprisWidget.player.isPlaying ? "⏸" : "▶"
                    color: root.colText
                    font { family:root.fontFamily; pixelSize:root.fontSize; bold: true }
                }

                Text {
                    visible: mprisWidget.player !== null
                    text: mprisWidget.player
                          ? (mprisWidget.player.trackTitle + " - " + mprisWidget.player.trackArtist)
                          : "No player"
                    color: root.colText
                    elide: Text.ElideRight
                    Layout.maximumWidth: 300
                    font { family:root.fontFamily; pixelSize:root.fontSize; bold: true }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: if (mprisWidget.player) mprisWidget.player.togglePlaying()
            }
        }

        Rectangle {
            id: audioButton
            implicitWidth: audioRow.implicitWidth + 12
            implicitHeight: 24
            radius: 4
            color: audioArea.containsMouse ? root.colLavender : "transparent"

          RowLayout {
              id: audioRow
              anchors.centerIn: parent
              spacing: 4

              Text {
                text: Pipewire.defaultAudioSink?.audio?.muted ? "󰝟" : "󰕾"
                color: audioArea.containsMouse ? root.colCrust : root.colText
                font { family: root.fontFamily; pixelSize: 16; bold: true }
              }

              Text {
                text: Pipewire.defaultAudioSink?.audio
                  ? Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + "%"
                  : "--"
                color: audioArea.containsMouse ? root.colCrust : root.colText
                font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
              }

            }
            MouseArea {
                id: audioArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: audioLaunchProc.running = true
            }
        }

        Rectangle {
            id: picker
            implicitWidth: pickerText.implicitWidth + 12
            implicitHeight: 24
            radius: 4
            color: pickerArea.containsMouse ? root.colLavender : "transparent"

            Text {
                id: pickerText
                anchors.centerIn: parent
                text: ""
                color: pickerArea.containsMouse ? root.colCrust : root. colText
                font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
              }

            MouseArea {
              id: pickerArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: pickerLaunchProc.running = true
            }

        }

        Rectangle {
            id: clockButton
            implicitWidth: clockText.implicitWidth + 2
            implicitHeight: 24
            radius: 4
            color: Qt.rgba(root.colCrust.r, root.colCrust.g, root.colCrust.b, 0)
                Text {
                    id: clockText
                    color: root.colText
                    font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(new Date(), "HH:mm ・ dd/MM")
                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: clockText.text = Qt.formatDateTime(new Date(), "HH:mm ・ dd/MM")
                    }
                }
        }

        Rectangle {
            id: powerButton
            implicitWidth: powerText.implicitWidth + 12
            implicitHeight: 24
            radius: 4
            color: powerArea.containsMouse ? root.colRed : "transparent"

            Text {
                id: powerText
                anchors.centerIn: parent
                text: "󰐥"
                color: powerArea.containsMouse ? root.colCrust : root.colLavender
                font { family: root.fontFamily; pixelSize: root.fontSize; bold: true }
            }

            MouseArea {
                id: powerArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: powerLaunchProc.running = true
            }
        }
        } // end rightRow

    }
  }
