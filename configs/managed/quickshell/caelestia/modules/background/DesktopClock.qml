pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Components
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

Item {
    id: root

    // Kept for compatibility with Background.qml loader
    required property Item wallpaper
    required property real absX
    required property real absY

    property real clockScale: Config.background.desktopClock.scale
    readonly property bool invertColors: Config.background.desktopClock.invertColors
    readonly property bool useLightSet: Colours.light ? !invertColors : invertColors
    readonly property color baseColor: "#ffffff"
    readonly property color accentColor: useLightSet ? Colours.palette.m3primary : "#ffffff"
    readonly property color dimColor: Qt.rgba(1, 1, 1, 0.86)

    readonly property int visualiserBarCount: Math.max(32, Math.min(48, GlobalConfig.services.visualiserBars || 45))
    readonly property var visualiserDisplayValues: {
        const src = Audio.cava.values || [];
        if (src.length > 0)
            return src;
        const vals = [];
        for (let i = 0; i < visualiserBarCount; i++)
            vals.push(0.045);
        return vals;
    }

    readonly property string weekdayName: {
        const d = new Date();
        const names = ["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"];
        return names[d.getDay()];
    }

    readonly property string dateLine: Qt.formatDateTime(new Date(), "d MMMM yyyy")
    readonly property string timeLine: Qt.formatDateTime(new Date(), "HH:mm")

    implicitWidth: layout.implicitWidth + (Tokens.padding.large * 2 * root.clockScale)
    implicitHeight: layout.implicitHeight + (Tokens.padding.large * 2 * root.clockScale)

    Item {
        id: clockContainer
        anchors.fill: parent

        layer.enabled: Config.background.desktopClock.shadow.enabled

        ColumnLayout {
            id: layout
            anchors.centerIn: parent
            spacing: Tokens.spacing.small * root.clockScale

            StyledText {
                id: dayText
                Layout.alignment: Qt.AlignHCenter
                text: root.weekdayName
                color: root.baseColor
                renderType: Text.NativeRendering
                font.family: "Anurati"
                font.pixelSize: Math.round(86 * root.clockScale)
                font.letterSpacing: Math.round(8 * root.clockScale)
                font.weight: Font.DemiBold
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.18)

                layer.enabled: Config.background.desktopClock.shadow.enabled
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: root.dateLine
                color: root.dimColor
                font: Tokens.font.body.builders.large.size(Math.round(28 * root.clockScale)).weight(Font.Medium).build()
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.14)
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: root.timeLine
                color: root.baseColor
                font: Tokens.font.clock.size(Math.round(44 * root.clockScale)).weight(Font.Bold).build()
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.16)
            }

            Item {
                id: visualiserContainer
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Math.round(Tokens.spacing.small * root.clockScale)
                Layout.preferredWidth: Math.round(400 * root.clockScale)
                Layout.preferredHeight: Math.round(48 * root.clockScale)
                implicitWidth: Math.round(400 * root.clockScale)
                implicitHeight: Math.round(48 * root.clockScale)
                opacity: 0.7
                visible: true
                clip: false

                Loader {
                    id: visualiserLoader
                    anchors.fill: parent
                    active: true
                    asynchronous: true

                    sourceComponent: Item {
                        anchors.fill: parent

                        ServiceRef {
                            service: Audio.cava
                        }

                        VisualiserBars {
                            id: bars
                            anchors.fill: parent
                            values: root.visualiserDisplayValues
                            primaryColor: "#ffffff"
                            secondaryColor: Qt.rgba(1, 1, 1, 0.55)
                            rounding: Math.max(2, Math.round(Tokens.rounding.small * root.clockScale))
                            spacing: Math.max(1, Math.round(2 * root.clockScale))
                            animationDuration: 120
                        }

                        FrameAnimation {
                            running: (Audio.cava.values || []).length > 0 && bars && !bars.settled
                            onTriggered: bars.advance(frameTime)
                        }
                    }
                }
            }
        }
    }

    Behavior on clockScale {
        Anim {}
    }

    Behavior on implicitWidth {
        Anim { type: Anim.StandardSmall }
    }

    Behavior on implicitHeight {
        Anim { type: Anim.StandardSmall }
    }
}
