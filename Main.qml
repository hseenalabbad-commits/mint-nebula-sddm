import QtQuick 2.11
import QtQuick.Layouts 1.11
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.0
import "Components"

Pane {
    id: root

    height: config.ScreenHeight || Screen.height
    width: config.ScreenWidth || Screen.width

    LayoutMirroring.enabled: config.ForceRightToLeft == "true" ? true : Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    padding: config.ScreenPadding
    palette.button: "transparent"
    palette.highlight: config.AccentColor
    palette.text: config.MainColor
    palette.buttonText: config.MainColor
    palette.window: config.BackgroundColor

    font.family: config.Font
    font.pointSize: config.FontSize !== "" ? config.FontSize : parseInt(height / 80)
    focus: true

    property real rawTargetX: 0
    property real rawTargetY: 0
    property real midOffsetX: 0
    property real midOffsetY: 0
    property real smoothOffsetX: 0
    property real smoothOffsetY: 0

    property real ambientBreath: 1.0
    SequentialAnimation on ambientBreath {
        loops: Animation.Infinite
        running: true
        NumberAnimation { to: 1.005; duration: 6000; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1.000; duration: 6000; easing.type: Easing.InOutSine }
    }

    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            var stage1 = 0.08
            var stage2 = 0.045
            root.midOffsetX += (root.rawTargetX - root.midOffsetX) * stage1
            root.midOffsetY += (root.rawTargetY - root.midOffsetY) * stage1

            root.smoothOffsetX += (root.midOffsetX - root.smoothOffsetX) * stage2
            root.smoothOffsetY += (root.midOffsetY - root.smoothOffsetY) * stage2
        }
    }

    Item {
        id: sizeHelper
        anchors.fill: parent
        clip: true

        Item {
            id: parallaxContainer
            width: parent.width * 1.05
            height: parent.height * 1.05
            x: (parent.width - width) / 2 + root.smoothOffsetX
            y: (parent.height - height) / 2 + root.smoothOffsetY
            scale: root.ambientBreath

            Image {
                id: backgroundImage
                anchors.fill: parent
                source: config.background || config.Background
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                mipmap: true
            }

            ShaderEffectSource {
                id: blurSource
                sourceItem: backgroundImage
                anchors.fill: parent
                hideSource: false
            }

            FastBlur {
                id: fullSoftBlur
                anchors.fill: parent
                source: blurSource
                radius: 36
            }

            Item {
                id: combinedFeatherMask
                anchors.fill: parent
                visible: false

                LinearGradient {
                    id: horizontalGrad
                    anchors.fill: parent
                    start: Qt.point(0, 0)
                    end: Qt.point(width, 0)
                    gradient: Gradient {
                        GradientStop { position: 0.00; color: Qt.rgba(1, 1, 1, 0.28) }
                        GradientStop { position: 0.12; color: Qt.rgba(1, 1, 1, 0.58) }
                        GradientStop { position: 0.25; color: Qt.rgba(1, 1, 1, 0.88) }
                        GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 1.0) }
                        GradientStop { position: 0.65; color: Qt.rgba(1, 1, 1, 1.0) }
                        GradientStop { position: 0.75; color: Qt.rgba(1, 1, 1, 0.88) }
                        GradientStop { position: 0.88; color: Qt.rgba(1, 1, 1, 0.58) }
                        GradientStop { position: 1.00; color: Qt.rgba(1, 1, 1, 0.28) }
                    }
                }

                LinearGradient {
                    id: verticalGrad
                    anchors.fill: parent
                    start: Qt.point(0, 0)
                    end: Qt.point(0, height)
                    visible: false
                    gradient: Gradient {
                        GradientStop { position: 0.00; color: Qt.rgba(1, 1, 1, 0.0) }
                        GradientStop { position: 0.27; color: Qt.rgba(1, 1, 1, 0.0) }
                        GradientStop { position: 0.36; color: Qt.rgba(1, 1, 1, 1.0) }
                        GradientStop { position: 1.00; color: Qt.rgba(1, 1, 1, 1.0) }
                    }
                }

                OpacityMask {
                    anchors.fill: parent
                    source: horizontalGrad
                    maskSource: verticalGrad
                }
            }

            OpacityMask {
                id: featheredBlurLayer
                anchors.fill: parent
                source: fullSoftBlur
                maskSource: combinedFeatherMask
            }
        }

        LoginForm {
            id: form
            height: virtualKeyboard.state == "visible" ? parent.height - virtualKeyboard.implicitHeight : parent.height
            width: parent.width / 2.5
            x: (parent.width - width) / 2 - (root.smoothOffsetX * 0.22)
            y: parent.height * 0.22 - (root.smoothOffsetY * 0.22)
            virtualKeyboardActive: virtualKeyboard.state == "visible" ? true : false
            z: 3
        }

        Rectangle {
            id: tintLayer
            anchors.fill: parent
            color: "black"
            opacity: config.DimBackgroundImage
            z: 1
        }

        MouseArea {
            id: bgMouseTracker
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            propagateComposedEvents: true
            cursorShape: Qt.BlankCursor
            z: 0

            onEntered: customCursor.visible = true
            onPositionChanged: {
                root.updateCursorAndParallax(mouse.x, mouse.y)
                mouse.accepted = false
            }
            onPressed: {
                root.triggerCursorPress(mouse.x, mouse.y)
                mouse.accepted = false
            }
            onReleased: {
                root.triggerCursorRelease()
                mouse.accepted = false
            }
            onExited: {
                if (!pressed) {
                    customCursor.visible = false
                    root.rawTargetX = 0
                    root.rawTargetY = 0
                }
            }
        }

        CustomCursor {
            id: customCursor
            z: 99999
        }

        Rectangle {
            id: startupBlackout
            anchors.fill: parent
            color: "black"
            opacity: 1.0
            z: 10
            SequentialAnimation {
                running: true
                PauseAnimation { duration: 200 }
                NumberAnimation {
                    target: startupBlackout
                    property: "opacity"
                    to: 0.0
                    duration: 2000
                    easing.type: Easing.OutQuad
                }
                PropertyAction { target: startupBlackout; property: "visible"; value: false }
            }
        }

        Button {
            id: vkb
            onClicked: virtualKeyboard.switchState()
            visible: virtualKeyboard.status == Loader.Ready && config.ForceHideVirtualKeyboardButton == "false"
            anchors.bottom: parent.bottom
            anchors.bottomMargin: implicitHeight
            anchors.horizontalCenter: parent.horizontalCenter
            z: 4
            contentItem: Text {
                text: config.TranslateVirtualKeyboardButton || "Virtual Keyboard"
                color: parent.visualFocus ? palette.highlight : palette.text
                font.pointSize: root.font.pointSize * 0.8
            }
            background: Rectangle {
                id: vkbbg
                color: "transparent"
            }
        }

        Loader {
            id: virtualKeyboard
            source: "Components/VirtualKeyboard.qml"
            state: "hidden"
            property bool keyboardActive: item ? item.active : false
            onKeyboardActiveChanged: keyboardActive ? state = "visible" : state = "hidden"
            width: parent.width
            z: 6
            function switchState() { state = state == "hidden" ? "visible" : "hidden" }
            states: [
                State {
                    name: "visible"
                    PropertyChanges { target: form; systemButtonVisibility: false; clockVisibility: false }
                    PropertyChanges { target: virtualKeyboard; y: root.height - virtualKeyboard.height; opacity: 1 }
                },
                State {
                    name: "hidden"
                    PropertyChanges { target: virtualKeyboard; y: root.height - root.height/4; opacity: 0 }
                }
            ]
        }
    }

    function updateCursorAndParallax(mx, my) {
        customCursor.visible = true
        customCursor.targetX = mx
        customCursor.targetY = my

        var normX = (mx - width / 2) / (width / 2)
        var normY = (my - height / 2) / (height / 2)

        var clampedX = Math.max(-1, Math.min(1, normX))
        var clampedY = Math.max(-1, Math.min(1, normY))
        var easedX = Math.sin(clampedX * Math.PI / 2)
        var easedY = Math.sin(clampedY * Math.PI / 2)

        var maxShiftX = (parallaxContainer.width - width) * 0.42
        var maxShiftY = (parallaxContainer.height - height) * 0.42

        root.rawTargetX = -easedX * maxShiftX
        root.rawTargetY = -easedY * maxShiftY
    }

    function triggerCursorPress(mx, my) {
        customCursor.isPressed = true
        customCursor.spawnRipple(mx, my)
    }

    function triggerCursorRelease() {
        customCursor.isPressed = false
    }
}
