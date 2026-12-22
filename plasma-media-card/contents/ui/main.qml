import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root
    Mpris.Mpris2Model { id: players }
    readonly property var player: players.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property color accent: "#c4a7e7"
    readonly property color surface: "#26233a"
    Plasmoid.icon: "media-playback-start"
    Plasmoid.status: player ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    toolTipMainText: player?.track || i18n("Media Card")
    toolTipSubText: player?.artist || player?.identity || i18n("No media playing")
    compactRepresentation: MouseArea {
        implicitWidth: Kirigami.Units.iconSizes.medium
        implicitHeight: implicitWidth
        onClicked: root.expanded = !root.expanded
        Kirigami.Icon {
            anchors.fill: parent
            source: root.playing ? "media-playback-playing" : "media-playback-start"
        }
    }
    onExpandedChanged: if (expanded) player?.updatePosition()

    fullRepresentation: Item {
        id: card
        implicitWidth: Kirigami.Units.gridUnit * 23
        implicitHeight: Kirigami.Units.gridUnit * 19
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.minimumHeight: Kirigami.Units.gridUnit * 16

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 20
                antialiasing: true
                color: root.surface
                gradient: Gradient {
                    GradientStop { position: 0; color: "#40334f" }
                    GradientStop { position: 1; color: "#211e30" }
                }
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    RowLayout {
                        Layout.fillWidth: true
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            color: root.playing ? "#a3be8c" : root.accent
                        }
                        PC.Label {
                            Layout.fillWidth: true
                            text: root.player?.identity || i18n("Media Player")
                            color: root.accent
                            font.bold: true
                            elide: Text.ElideRight
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14
                        Rectangle {
                            id: artwork
                            Layout.preferredWidth: Math.min(100, card.width * 0.28)
                            Layout.preferredHeight: width
                            radius: 14
                            antialiasing: true
                            color: "#51425f"
                            layer.enabled: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle {
                                    width: artwork.width
                                    height: artwork.height
                                    radius: 14
                                }
                            }
                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: parent.width * 0.48
                                height: width
                                source: "media-optical"
                                visible: art.status !== Image.Ready
                            }
                            Image {
                                id: art
                                anchors.fill: parent
                                source: root.player?.artUrl || ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: status === Image.Ready
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            PC.Label {
                                Layout.fillWidth: true
                                text: root.player?.track || i18n("Nothing playing")
                                font.bold: true
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.25
                                color: "#f1e9fa"
                                elide: Text.ElideRight
                            }
                            PC.Label {
                                Layout.fillWidth: true
                                text: root.player?.artist || root.player?.album || ""
                                color: "#c4b5cf"
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
            PC.Slider {
                id: seek
                Layout.fillWidth: true
                visible: (root.player?.length ?? 0) > 0
                from: 0
                to: Math.max(1, root.player?.length ?? 1)
                value: root.player?.position ?? 0
                enabled: root.player?.canSeek ?? false
                onMoved: if (root.player) root.player.position = value
            }
            RowLayout {
                Layout.fillWidth: true
                visible: seek.visible
                function timeText(us) {
                    const s = Math.max(0, Math.floor(us / 1000000))
                    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
                }
                PC.Label { text: parent.timeText(seek.value); opacity: 0.75 }
                Item { Layout.fillWidth: true }
                PC.Label { text: parent.timeText(seek.to); opacity: 0.75 }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12
                PC.ToolButton {
                    icon.name: "media-skip-backward"
                    text: i18n("Previous")
                    display: PC.AbstractButton.IconOnly
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player?.Previous()
                }
                Rectangle {
                    width: 48; height: 48; radius: 24
                    antialiasing: true
                    color: root.accent
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 24; height: 24
                        source: root.playing ? "media-playback-pause" : "media-playback-start"
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.player?.canControl ?? false
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.player?.PlayPause()
                    }
                }
                PC.ToolButton {
                    icon.name: "media-skip-forward"
                    text: i18n("Next")
                    display: PC.AbstractButton.IconOnly
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player?.Next()
                }
            }
            Timer {
                interval: 1000
                repeat: true
                running: root.expanded && root.playing
                onTriggered: root.player?.updatePosition()
            }
        }
    }
}
