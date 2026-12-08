pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Wallpaper & style")

    readonly property bool hasPreview: WallfliperBridge.currentPreviewPath !== ""
    readonly property bool previewIsError: !WallfliperBridge.wallpaperAvailable && WallfliperBridge.statusMessage !== ""

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        StyledClippingRect {
            id: wallWrapper

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: {
                const screen = root.nState.screen;
                return implicitHeight / screen.height * screen.width;
            }
            implicitHeight: {
                const screen = root.nState.screen;
                const cWidth = root.cappedWidth;
                return Math.min(Math.round(cWidth * 0.4), cWidth / screen.width * screen.height);
            }

            color: Colours.tPalette.m3surfaceContainer
            radius: Tokens.rounding.large

            Loader {
                anchors.centerIn: parent
                z: 2
                opacity: root.hasPreview ? 0 : 1
                active: opacity > 0

                sourceComponent: ColumnLayout {
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.previewIsError ? "broken_image" : "image"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.previewIsError ? Tr.tr(WallfliperBridge.statusMessage)
                             : !WallfliperBridge.wallpaperAvailable ? Tr.tr("No wallpaper selected")
                             : Tr.tr("No preview available")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.large
                    }
                }

                Behavior on opacity {
                    Anim { type: Anim.SlowEffects }
                }
            }

            Item {
                anchors.fill: parent
                opacity: root.hasPreview ? 1 : 0

                Behavior on opacity {
                    Anim { type: Anim.SlowEffects }
                }

                Loader {
                    id: wallIndicatorLoader

                    anchors.centerIn: parent
                    z: 2
                    opacity: 0
                    active: opacity > 0

                    sourceComponent: StyledRect {
                        implicitWidth: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2
                        implicitHeight: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2

                        color: Colours.palette.m3primaryContainer
                        radius: Tokens.rounding.full

                        LoadingIndicator {
                            id: wallLoadingIndicator

                            anchors.centerIn: parent
                            containsIcon: true
                            implicitSize: Math.min(wallWrapper.implicitWidth, wallWrapper.implicitHeight) * 0.4
                        }
                    }

                    Behavior on opacity {
                        Anim { type: Anim.DefaultEffects }
                    }
                }

                Timer {
                    id: wallLoadDebounceTimer

                    interval: 100
                    onTriggered: {
                        if (wallImg.status !== Image.Ready)
                            wallIndicatorLoader.opacity = 1;
                    }
                }

                FadeImage {
                    id: wallImg

                    anchors.fill: parent
                    source: WallfliperBridge.fileUrl(WallfliperBridge.currentPreviewPath)
                    preventInit: wallIndicatorLoader.opacity > 0
                    fadeOutAnim: Anim.DefaultEffects
                    fadeInAnim: Anim.SlowEffects

                    onSourceChanged: {
                        wallIndicatorLoader.opacity = 0;
                        if (source)
                            wallLoadDebounceTimer.restart();
                    }

                    onStatusChanged: {
                        if (status === Image.Ready) {
                            wallLoadDebounceTimer.stop();
                            wallIndicatorLoader.opacity = 0;
                        } else if (status === Image.Error) {
                            wallLoadDebounceTimer.stop();
                            wallIndicatorLoader.opacity = 0;
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    visible: wallImg.status === Image.Ready
                    gradient: Gradient {
                        GradientStop { position: 0.55; color: "transparent" }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.45) }
                    }
                }

                RowLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: Tokens.padding.medium
                    spacing: Tokens.spacing.small
                    visible: WallfliperBridge.wallpaperAvailable

                    StyledRect {
                        visible: WallfliperBridge.isVideoWallpaper
                        implicitWidth: videoRow.implicitWidth + Tokens.padding.medium * 2
                        implicitHeight: videoRow.implicitHeight + Tokens.padding.small * 2
                        color: Qt.rgba(0, 0, 0, 0.35)
                        radius: Tokens.rounding.full

                        RowLayout {
                            id: videoRow
                            anchors.centerIn: parent
                            spacing: Tokens.spacing.extraSmall

                            MaterialIcon {
                                text: "movie"
                                color: "#ffffff"
                                fontStyle: Tokens.font.icon.small
                            }

                            StyledText {
                                text: Tr.tr("Video")
                                color: "#ffffff"
                                font: Tokens.font.label.medium
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    StyledText {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        text: WallfliperBridge.basename(WallfliperBridge.currentWallpaperPath)
                        color: "#ffffff"
                        font: Tokens.font.body.small
                        elide: Text.ElideMiddle
                        style: Text.Outline
                        styleColor: Qt.rgba(0, 0, 0, 0.35)
                    }
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "wallpaper"
                text: Tr.tr("Wallpapers")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: WallfliperBridge.openWallfliper()
            }

            IconTextButton {
                icon: "sync"
                text: Tr.tr("Resync")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: WallfliperBridge.restoreWallfliper()
            }

            IconTextButton {
                icon: "palette"
                text: Tr.tr("Colours")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: root.nState.openSubPage(3) // Colours page
            }
        }

        ConnectedRect {
            Layout.fillWidth: true
            first: true
            implicitHeight: infoColumn.implicitHeight + Tokens.padding.medium * 2

            Column {
                id: infoColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.largeIncreased
                spacing: 2

                StyledText {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    text: Tr.tr("Wallpaper manager")
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }

                StyledText {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    text: WallfliperBridge.wallpaperAvailable
                        ? Tr.tr("Managed externally by Wallfliper (%1)").arg(WallfliperBridge.isVideoWallpaper ? "video" : "image")
                        : Tr.tr("Managed externally by Wallfliper (no current wallpaper)")
                    color: Colours.palette.m3outline
                    font: Tokens.font.label.small
                    elide: Text.ElideRight
                    wrapMode: Text.WordWrap
                }
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            text: Tr.tr("Transparency")
            // TRANSLATORS: %1/%2 = opacity values from 0 to 1 for the base surface and layered surfaces
            subtext: Tr.tr("Base %1, layers %2").arg(Colours.transparency.base).arg(Colours.transparency.layers)
            checked: Colours.transparency.enabled
            onToggled: GlobalConfig.appearance.transparency.enabled = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            last: true
            text: Tr.tr("Dark theme")
            checked: !Colours.light
            onToggled: Colours.setMode(checked ? "dark" : "light")
        }
    }
}
