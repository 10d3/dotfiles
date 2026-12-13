import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import QtQuick
import "../theme"

// the lock screen surface, shared by lock-test.qml (as a window) and lock.qml
// (as the real session lock).
Item {
    id: root
    signal authenticated

    // image paths for the current background, written by lock-cutout.sh
    property var lockData: ({})

    NumberAnimation on opacity {
        from: 0
        to: 1
        duration: Theme.animLockFadeIn
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeOut
        target: root
        property: "opacity"
        to: 0
        duration: Theme.animLockFadeOut
        onFinished: root.authenticated()
    }

    FileView {
        id: lockState
        path: Quickshell.env("HOME") + "/.cache/lockscreen/current.json"
        watchChanges: true
        onFileChanged: stateReload.restart()
        onTextChanged: root._readLockState()
    }

    // lock-cutout.sh truncates then writes; wait for the write before parsing
    Timer {
        id: stateReload
        interval: 150
        onTriggered: lockState.reload()
    }

    function _readLockState() {
        try {
            root.lockData = JSON.parse(lockState.text());
        } catch (e) {
            console.warn("LockSurface: invalid lock state JSON:", e);
        }
    }

    property string time: Qt.formatTime(new Date(), "hh:mm")

    Timer {
        running: true
        repeat: true
        onTriggered: {
            root.time = Qt.formatTime(new Date(), "hh:mm");
            interval = 61000 - (Date.now() % 60000);   // wake just past the next minute
        }
        Component.onCompleted: interval = 61000 - (Date.now() % 60000)
    }

    Image {
        anchors.fill: parent
        source: root.lockData.wallpaper ? "file://" + root.lockData.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
    }

    Text {
        id: clockText
        text: root.time
        font.pixelSize: Theme.fontLockClock
        font.bold: true
        color: "white"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.lockClockTopMargin
    }

    // the same image with the background removed, drawn last so the subject
    // sits in front of the clock
    Image {
        anchors.fill: parent
        source: root.lockData.cutout ? "file://" + root.lockData.cutout : ""
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        id: playingCard
        width: Theme.lockInputWidth
        height: Theme.lockInputHeight
        radius: Math.min(height / 2, Theme.radiusPill)
        color: Theme.qmlBlur ? "#73000000" : Theme.background
        border.width: 1
        border.color: Theme.qmlBlur ? "#33ffffff" : Theme.border
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.lockInputBottomMargin

        // wrong password: wobble the field out and back
        SequentialAnimation {
            id: offsetAnim

            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: -12
                duration: Math.round(Theme.animFast / 2)
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: 12
                duration: Math.round(Theme.animFast / 2)
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: -12
                duration: Math.round(Theme.animFast / 2)
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: 0
                duration: Math.round(Theme.animFast / 2)
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: Theme.padLg
            anchors.verticalCenter: parent.verticalCenter
            text: "Password"
            color: "#80ffffff"
            font.pixelSize: Theme.fontSubtitle
            font.family: Theme.fontMono
            visible: pw.text.length === 0
        }

        TextInput {
            id: pw
            anchors.fill: parent
            anchors.leftMargin: Theme.padLg
            anchors.rightMargin: Theme.padLg
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            focus: true
            color: "white"
            font.pixelSize: Theme.fontSearch
            font.family: Theme.fontMono
            onAccepted: pam.start()
        }
    }

    PamContext {
        id: pam
        config: "login"

        // pamMessage carries no parameters, read the properties instead
        onPamMessage: {
            if (responseRequired)
                pam.respond(pw.text);
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                status.text = "Unlocking…";
                pw.text = "";
                fadeOut.start();
            } else {
                status.text = "Wrong password";
                pw.text = "";
                offsetAnim.start();
            }
        }

        onError: error => status.text = "Authentication error"
    }

    Text {
        id: status
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.padLg + Theme.pad + 2
        color: "white"
        font.pixelSize: Theme.fontTitle
    }

    NowPlaying {
        anchors.fill: parent
    }

    // Weather {
    //     anchors.horizontalCenter: parent.horizontalCenter
    //     anchors.top: clockText.bottom
    //     anchors.topMargin: 24
    // }
}
