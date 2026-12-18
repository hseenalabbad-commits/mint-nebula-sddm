import QtQuick 2.11
import QtQuick.Layouts 1.11
import QtQuick.Controls 2.4
import QtGraphicalEffects 1.0

Column {
    id: inputContainer
    Layout.fillWidth: true

    property Control exposeSession: sessionSelect.exposeSession
    property bool failed

    Item {
        id: usernameField
        height: root.font.pointSize * 4.5
        width: parent.width / 2
        anchors.horizontalCenter: parent.horizontalCenter

        property bool fieldHovered: userHover.containsMouse

        opacity: 0
        scale: 0.88
        transform: Translate {
            id: userSlide
            y: 45
            Behavior on y { SpringAnimation { spring: 2.2; damping: 0.24; epsilon: 0.005 } }
        }
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        Behavior on scale { SpringAnimation { spring: 2.2; damping: 0.24; epsilon: 0.005 } }

        Timer {
            interval: 450; running: true; repeat: false
            onTriggered: {
                usernameField.opacity = 1
                usernameField.scale = 1.0
                userSlide.y = 0
            }
        }

        MouseArea {
            id: userHover
            anchors.fill: username
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.BlankCursor
            z: 5
            onPositionChanged: {
                var pt = mapToItem(root, mouse.x, mouse.y)
                root.updateCursorAndParallax(pt.x, pt.y)
            }
        }

        ComboBox {
            id: selectUser
            width: parent.height
            height: parent.height
            anchors.left: parent.left

            property var popkey: config.ForceRightToLeft == "true" ? Qt.Key_Right : Qt.Key_Left
            Keys.onPressed: {
                if (event.key == Qt.Key_Down && !popup.opened)
                    username.forceActiveFocus();
                if ((event.key == Qt.Key_Up || event.key == popkey) && !popup.opened)
                    popup.open();
            }
            KeyNavigation.down: username
            KeyNavigation.right: username
            z: 2

            model: userModel
            currentIndex: model.lastIndex
            textRole: "name"
            hoverEnabled: true
            onActivated: {
                username.text = currentText
            }

            delegate: ItemDelegate {
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                    cursorShape: Qt.BlankCursor
                    z: 10
                    onPositionChanged: {
                        var pt = mapToItem(root, mouse.x, mouse.y)
                        root.updateCursorAndParallax(pt.x, pt.y)
                    }
                }
                width: parent.width
                anchors.horizontalCenter: parent.horizontalCenter
                contentItem: Text {
                    text: model.name
                    font.pointSize: root.font.pointSize * 0.8
                    font.capitalization: Font.Capitalize
                    color: selectUser.highlightedIndex === index ? root.palette.highlight.hslLightness >= 0.7 ? "#444" : "white" : root.palette.window.hslLightness >= 0.8 ? root.palette.highlight.hslLightness >= 0.8 ? "#444" : root.palette.highlight : "white"
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }
                highlighted: parent.highlightedIndex === index
                background: Rectangle {
                    radius: config.RoundCorners / 2
                    color: selectUser.highlightedIndex === index ? root.palette.highlight : "transparent"
                }
            }

            indicator: Button {
                id: usernameIcon
                width: selectUser.height * 0.8
                height: parent.height
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: selectUser.height * 0.125
                icon.height: parent.height * 0.25
                icon.width: parent.height * 0.25
                enabled: false
                icon.color: root.palette.text
                icon.source: Qt.resolvedUrl("../Assets/User.svgz")
            }

            background: Rectangle {
                color: "transparent"
                border.color: "transparent"
            }

            popup: Popup {
                y: parent.height - username.height / 3
                x: config.ForceRightToLeft == "true" ? -loginButton.width + selectUser.width : 0
                rightMargin: config.ForceRightToLeft == "true" ? root.padding + usernameField.width / 2 : undefined
                width: usernameField.width
                implicitHeight: contentItem.implicitHeight
                padding: 10

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight + 20
                    model: selectUser.popup.visible ? selectUser.delegateModel : null
                    currentIndex: selectUser.highlightedIndex
                    ScrollIndicator.vertical: ScrollIndicator { }
                }

                background: Rectangle {
                    radius: config.RoundCorners / 2
                    color: root.palette.window
                    layer.enabled: true
                    layer.effect: DropShadow {
                        transparentBorder: true
                        horizontalOffset: 0
                        verticalOffset: 10 * config.InterfaceShadowSize
                        radius: 20 * config.InterfaceShadowSize
                        samples: 41 * config.InterfaceShadowSize
                        cached: true
                        color: Qt.hsla(0,0,0,config.InterfaceShadowOpacity)
                    }
                }

                enter: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 250; easing.type: Easing.OutCubic }
                }
            }

            states: [
                State {
                    name: "pressed"
                    when: selectUser.down
                    PropertyChanges { target: usernameIcon; icon.color: Qt.lighter(root.palette.highlight, 1.1) }
                },
                State {
                    name: "hovered"
                    when: selectUser.hovered || usernameField.fieldHovered
                    PropertyChanges { target: usernameIcon; icon.color: Qt.lighter(root.palette.highlight, 1.2) }
                },
                State {
                    name: "focused"
                    when: selectUser.activeFocus
                    PropertyChanges { target: usernameIcon; icon.color: root.palette.highlight }
                }
            ]

            transitions: [
                Transition {
                    PropertyAnimation { properties: "color, border.color, icon.color"; duration: 200; easing.type: Easing.InOutQuad }
                }
            ]
        }

        TextField {
            id: username
            text: config.ForceLastUser == "true" ? selectUser.currentText : null
            font.capitalization: config.AllowBadUsernames == "false" ? Font.Capitalize : Font.MixedCase
            anchors.centerIn: parent
            height: root.font.pointSize * 3.1
            width: parent.width
            placeholderText: config.TranslatePlaceholderUsername || textConstants.userName
            selectByMouse: true
            horizontalAlignment: TextInput.AlignHCenter
            renderType: Text.QtRendering

            scale: (usernameField.fieldHovered && activeFocus) ? 1.04 : ((usernameField.fieldHovered || activeFocus) ? 1.028 : 1.0)
            Behavior on scale { SpringAnimation { spring: 3.0; damping: 0.25 } }

            onFocusChanged: {
                if (focus)
                    selectAll()
            }
            background: Rectangle {
                color: (usernameField.fieldHovered || parent.activeFocus) ? Qt.rgba(0.24, 0.71, 0.54, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                border.color: parent.activeFocus ? "#6be8be" : (usernameField.fieldHovered ? "#6be8be" : Qt.rgba(1, 1, 1, 0.35))
                border.width: (parent.activeFocus || usernameField.fieldHovered) ? 2 : 1
                radius: config.RoundCorners || 25
                Behavior on color { ColorAnimation { duration: 250 } }
                Behavior on border.color { ColorAnimation { duration: 250 } }
            }
            onAccepted: loginButton.clicked()
            KeyNavigation.down: password
            z: 1

            states: [
                State {
                    name: "focused"
                    when: username.activeFocus
                    PropertyChanges { target: username; color: root.palette.highlight }
                }
            ]
        }
    }

    Item {
        id: passwordField
        height: root.font.pointSize * 4.5
        width: parent.width / 2
        anchors.horizontalCenter: parent.horizontalCenter

        property bool fieldHovered: passHover.containsMouse

        opacity: 0
        scale: 0.88
        transform: Translate {
            id: passSlide
            y: 55
            Behavior on y { SpringAnimation { spring: 2.1; damping: 0.23; epsilon: 0.005 } }
        }
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        Behavior on scale { SpringAnimation { spring: 2.1; damping: 0.23; epsilon: 0.005 } }

        Timer {
            interval: 610; running: true; repeat: false
            onTriggered: {
                passwordField.opacity = 1
                passwordField.scale = 1.0
                passSlide.y = 0
            }
        }

        MouseArea {
            id: passHover
            anchors.fill: password
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.BlankCursor
            z: 5
            onPositionChanged: {
                var pt = mapToItem(root, mouse.x, mouse.y)
                root.updateCursorAndParallax(pt.x, pt.y)
            }
        }

        TextField {
            id: password
            anchors.centerIn: parent
            height: root.font.pointSize * 3.1
            width: parent.width
            focus: config.ForcePasswordFocus == "true" ? true : false
            selectByMouse: true
            echoMode: revealSecret.checked ? TextInput.Normal : TextInput.Password
            placeholderText: config.TranslatePlaceholderPassword || textConstants.password
            horizontalAlignment: TextInput.AlignHCenter
            passwordCharacter: "•"
            passwordMaskDelay: config.ForceHideCompletePassword == "true" ? undefined : 1000
            renderType: Text.QtRendering

            scale: (passwordField.fieldHovered && activeFocus) ? 1.04 : ((passwordField.fieldHovered || activeFocus) ? 1.028 : 1.0)
            Behavior on scale { SpringAnimation { spring: 3.0; damping: 0.25 } }

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: password; property: "anchors.horizontalCenterOffset"; to: -10; duration: 60 }
                NumberAnimation { target: password; property: "anchors.horizontalCenterOffset"; to: 10; duration: 60 }
                NumberAnimation { target: password; property: "anchors.horizontalCenterOffset"; to: -7; duration: 60 }
                NumberAnimation { target: password; property: "anchors.horizontalCenterOffset"; to: 7; duration: 60 }
                NumberAnimation { target: password; property: "anchors.horizontalCenterOffset"; to: 0; duration: 60 }
            }

            background: Rectangle {
                color: (passwordField.fieldHovered || parent.activeFocus) ? Qt.rgba(0.24, 0.71, 0.54, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                border.color: parent.activeFocus ? "#6be8be" : (passwordField.fieldHovered ? "#6be8be" : Qt.rgba(1, 1, 1, 0.35))
                border.width: (parent.activeFocus || passwordField.fieldHovered) ? 2 : 1
                radius: config.RoundCorners || 25
                Behavior on color { ColorAnimation { duration: 250 } }
                Behavior on border.color { ColorAnimation { duration: 250 } }
            }
            onAccepted: loginButton.clicked()
            KeyNavigation.down: revealSecret
        }

        states: [
            State {
                name: "focused"
                when: password.activeFocus
                PropertyChanges { target: password; color: root.palette.highlight }
            }
        ]

        transitions: [
            Transition {
                PropertyAnimation { properties: "color, border.color"; duration: 250; easing.type: Easing.InOutQuad }
            }
        ]
    }

    Item {
        id: secretCheckBox
        height: root.font.pointSize * 7
        width: parent.width / 2
        anchors.horizontalCenter: parent.horizontalCenter

        opacity: 0
        Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        Timer {
            interval: 720; running: true; repeat: false
            onTriggered: secretCheckBox.opacity = 1
        }

        MouseArea {
            anchors.fill: revealSecret
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.BlankCursor
            z: 5
            onPositionChanged: {
                var pt = mapToItem(root, mouse.x, mouse.y)
                root.updateCursorAndParallax(pt.x, pt.y)
            }
        }
        CheckBox {
            id: revealSecret
            width: parent.width
            hoverEnabled: true

            indicator: Rectangle {
                id: indicator
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.topMargin: 3
                anchors.leftMargin: 4
                implicitHeight: root.font.pointSize
                implicitWidth: root.font.pointSize
                radius: 4
                color: "transparent"
                border.color: root.palette.text
                border.width: parent.activeFocus ? 2 : 1
                Rectangle {
                    id: dot
                    anchors.centerIn: parent
                    implicitHeight: parent.width - 6
                    implicitWidth: parent.width - 6
                    radius: 2
                    color: root.palette.text
                    opacity: revealSecret.checked ? 1 : 0
                }
            }

            contentItem: Text {
                id: indicatorLabel
                text: config.TranslateShowPassword || "Show Password"
                anchors.verticalCenter: indicator.verticalCenter
                horizontalAlignment: Text.AlignLeft
                anchors.left: indicator.right
                anchors.leftMargin: indicator.width / 2
                font.pointSize: root.font.pointSize * 0.8
                color: root.palette.text
            }

            Keys.onReturnPressed: toggle()
            Keys.onEnterPressed: toggle()
            KeyNavigation.down: loginButton

            background: Rectangle {
                color: "transparent"
                border.width: parent.activeFocus ? 1 : 0
                border.color: parent.activeFocus ? root.palette.text : "transparent"
                height: parent.activeFocus ? 2 : 0
                width: (indicator.width + indicatorLabel.contentWidth + indicatorLabel.anchors.leftMargin + 2)
                anchors.top: indicatorLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.topMargin: 8
            }
        }

        states: [
            State {
                name: "pressed"
                when: revealSecret.down
                PropertyChanges { target: revealSecret.contentItem; color: Qt.darker(root.palette.highlight, 1.1) }
                PropertyChanges { target: dot; color: Qt.darker(root.palette.highlight, 1.1) }
                PropertyChanges { target: indicator; border.color: Qt.darker(root.palette.highlight, 1.1) }
                PropertyChanges { target: revealSecret.background; border.color: Qt.darker(root.palette.highlight, 1.1) }
            },
            State {
                name: "hovered"
                when: revealSecret.hovered
                PropertyChanges { target: indicatorLabel; color: Qt.lighter(root.palette.highlight, 1.1) }
                PropertyChanges { target: indicator; border.color: Qt.lighter(root.palette.highlight, 1.1) }
                PropertyChanges { target: dot; color: Qt.lighter(root.palette.highlight, 1.1) }
                PropertyChanges { target: revealSecret.background; border.color: Qt.lighter(root.palette.highlight, 1.1) }
            },
            State {
                name: "focused"
                when: revealSecret.activeFocus
                PropertyChanges { target: indicatorLabel; color: root.palette.highlight }
                PropertyChanges { target: indicator; border.color: root.palette.highlight }
                PropertyChanges { target: dot; color: root.palette.highlight }
                PropertyChanges { target: revealSecret.background; border.color: root.palette.highlight }
            }
        ]

        transitions: [
            Transition {
                PropertyAnimation { properties: "color, border.color, opacity"; duration: 200; easing.type: Easing.InOutQuad }
            }
        ]
    }

    Item {
        height: root.font.pointSize * 2.3
        width: parent.width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        Label {
            id: errorMessage
            width: parent.width
            text: failed ? config.TranslateLoginFailedWarning || textConstants.loginFailed + "!" : keyboard.capsLock ? config.TranslateCapslockWarning || textConstants.capslockWarning : null
            horizontalAlignment: Text.AlignHCenter
            font.pointSize: root.font.pointSize * 0.8
            font.italic: true
            color: root.palette.text
            opacity: 0
            states: [
                State {
                    name: "fail"
                    when: failed
                    PropertyChanges { target: errorMessage; opacity: 1 }
                },
                State {
                    name: "capslock"
                    when: keyboard.capsLock
                    PropertyChanges { target: errorMessage; opacity: 1 }
                }
            ]
            transitions: [
                Transition {
                    PropertyAnimation { properties: "opacity"; duration: 200; easing.type: Easing.InOutQuad }
                }
            ]
        }
    }

    Item {
        id: login
        height: root.font.pointSize * 3.2
        width: parent.width / 2
        anchors.horizontalCenter: parent.horizontalCenter

        property bool btnHovered: btnHoverTracker.containsMouse
        property bool btnPressed: btnHoverTracker.pressed

        opacity: 0
        scale: 0.78
        transform: Translate {
            id: btnSlide
            y: 65
            Behavior on y { SpringAnimation { spring: 2.0; damping: 0.21; epsilon: 0.005 } }
        }
        Behavior on opacity { NumberAnimation { duration: 750; easing.type: Easing.InOutCubic } }
        Behavior on scale { SpringAnimation { spring: 2.0; damping: 0.21; epsilon: 0.005 } }

        Timer {
            interval: 780; running: true; repeat: false
            onTriggered: {
                login.opacity = 1
                login.scale = 1.0
                btnSlide.y = 0
            }
        }

        MouseArea {
            id: btnHoverTracker
            anchors.fill: loginButton
            hoverEnabled: true
            cursorShape: Qt.BlankCursor
            z: 5
            onPositionChanged: {
                var pt = mapToItem(root, mouse.x, mouse.y)
                root.updateCursorAndParallax(pt.x, pt.y)
            }
            onPressed: {
                var pt = mapToItem(root, mouse.x, mouse.y)
                root.triggerCursorPress(pt.x, pt.y)
            }
            onReleased: {
                root.triggerCursorRelease()
            }
            onClicked: {
                if (loginButton.enabled) {
                    loginButton.clicked()
                } else {
                    shakeAnim.start()
                }
            }
        }

        Button {
            id: loginButton
            anchors.horizontalCenter: parent.horizontalCenter
            text: config.TranslateLogin || textConstants.login
            height: root.font.pointSize * 3.1
            implicitWidth: parent.width
            enabled: config.AllowEmptyPassword == "true" || username.text != "" && password.text != "" ? true : false

            scale: login.btnPressed ? 0.92 : (login.btnHovered ? 1.038 : 1.0)
            Behavior on scale { SpringAnimation { spring: 3.4; damping: 0.24 } }

            contentItem: Text {
                text: parent.text
                color: config.OverrideLoginButtonTextColor != "" ? config.OverrideLoginButtonTextColor : "white"
                font.pointSize: root.font.pointSize
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                opacity: login.btnPressed ? 0.85 : ((loginButton.enabled || login.btnHovered) ? 1.0 : 0.78)
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            background: Rectangle {
                id: buttonBackground
                radius: config.RoundCorners || 25
                clip: true
                opacity: login.btnPressed ? 0.82 : (login.btnHovered ? 1.0 : (loginButton.enabled ? 0.92 : 0.68))
                border.width: 1
                border.color: login.btnHovered ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(1, 1, 1, 0.15)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: login.btnHovered ? "#35d49f" : "#2eb88a" }
                    GradientStop { position: 0.5; color: login.btnHovered ? "#2da4bf" : "#268ea6" }
                    GradientStop { position: 1.0; color: login.btnHovered ? "#4485d4" : "#3b74b8" }
                }
                Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
                Behavior on border.color { ColorAnimation { duration: 220 } }

                Rectangle {
                    id: shimmerStreak
                    width: parent.width * 0.45
                    height: parent.height * 2.2
                    y: -parent.height * 0.6
                    x: login.btnHovered ? parent.width * 1.15 : -parent.width * 0.65
                    rotation: 22
                    opacity: login.btnHovered ? 0.28 : 0.0
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: "white" }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                    Behavior on x { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }
            }

            onClicked: config.AllowBadUsernames == "false" ? sddm.login(username.text.toLowerCase(), password.text, sessionSelect.selectedSession) : sddm.login(username.text, password.text, sessionSelect.selectedSession)
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
            KeyNavigation.down: sessionSelect.exposeSession
        }
    }

    SessionButton {
        id: sessionSelect
        textConstantSession: textConstants.session
        loginButtonWidth: loginButton.width
    }

    Connections {
        target: sddm
        onLoginSucceeded: {}
        onLoginFailed: {
            failed = true
            shakeAnim.start()
            resetError.running ? resetError.stop() && resetError.start() : resetError.start()
        }
    }

    Timer {
        id: resetError
        interval: 2000
        onTriggered: failed = false
        running: false
    }
}
