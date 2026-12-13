import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import QtQuick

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
        duration: 650
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeOut
        target: root
        property: "opacity"
        to: 0
        duration: 550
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
        font.pixelSize: 440
        font.bold: true
        color: "white"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 180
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
        width: 260
        height: 48
        radius: 24
        color: "#73000000"
        border.width: 1
        border.color: "#33ffffff"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 80

        // wrong password: wobble the field out and back
        SequentialAnimation {
            id: offsetAnim

            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: -12
                duration: 60
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: 12
                duration: 60
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: -12
                duration: 60
            }
            NumberAnimation {
                target: playingCard
                property: "anchors.horizontalCenterOffset"
                to: 0
                duration: 60
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: "Password"
            color: "#80ffffff"
            font.pixelSize: 16
            font.family: "JetBrainsMono Nerd Font"
            visible: pw.text.length === 0
        }

        TextInput {
            id: pw
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            focus: true
            color: "white"
            font.pixelSize: 18
            font.family: "JetBrainsMono Nerd Font"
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
        anchors.bottomMargin: 30
        color: "white"
        font.pixelSize: 14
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
