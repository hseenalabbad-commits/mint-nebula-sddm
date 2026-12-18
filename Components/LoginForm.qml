import QtQuick 2.11
import QtQuick.Layouts 1.11
import SddmComponents 2.0 as SDDM

Item {
    id: formContainer
    SDDM.TextConstants { id: textConstants }

    property int p: config.ScreenPadding
    property string a: config.FormPosition
    property alias systemButtonVisibility: systemButtons.visible
    property alias clockVisibility: clock.visible
    property bool virtualKeyboardActive

    Clock {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.14
        opacity: 0
        scale: 0.90
        transform: Translate { id: clockSlide; y: -25 }

        SequentialAnimation {
            running: true
            PauseAnimation { duration: 450 }
            ParallelAnimation {
                NumberAnimation { target: clock; property: "opacity"; to: 1; duration: 850; easing.type: Easing.OutExpo }
                NumberAnimation { target: clock; property: "scale"; to: 1.0; duration: 900; easing.type: Easing.OutExpo }
                NumberAnimation { target: clockSlide; property: "y"; to: 0; duration: 900; easing.type: Easing.OutExpo }
            }
        }
    }

    Input {
        id: input
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        y: root.height * 0.28
    }

    SystemButtons {
        id: systemButtons
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.62
        opacity: 0
        transform: Translate { id: sysSlide; y: 18 }
        exposedSession: input.exposeSession

        SequentialAnimation {
            running: true
            PauseAnimation { duration: 950 }
            ParallelAnimation {
                NumberAnimation { target: systemButtons; property: "opacity"; to: 1; duration: 800; easing.type: Easing.OutExpo }
                NumberAnimation { target: sysSlide; property: "y"; to: 0; duration: 800; easing.type: Easing.OutExpo }
            }
        }
    }
}
