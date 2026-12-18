import QtQuick 2.11

Item {
    id: cursorWrapper
    width: 64
    height: 64
    z: 99999
    visible: false

    property real targetX: 0
    property real targetY: 0
    property real currentX: 0
    property real currentY: 0
    property real velX: 0
    property real velY: 0
    property real speed: 0
    property real dynamicAngle: 0
    property bool isPressed: false
    property int rippleIndex: 0

    // دالة إطلاق موجة نقر مستقلة في مكان الضغطة الثابت (لا تلحق المؤشر وتعمل في كل ضغطة)
    function spawnRipple(rx, ry) {
        var r = rippleRepeater.itemAt(rippleIndex)
        if (r) {
            r.triggerAt(rx, ry)
        }
        rippleIndex = (rippleIndex + 1) % rippleRepeater.count
    }

    Timer {
        interval: 8
        running: cursorWrapper.visible
        repeat: true
        onTriggered: {
            var nextX = cursorWrapper.currentX + (cursorWrapper.targetX - cursorWrapper.currentX) * 0.85
            var nextY = cursorWrapper.currentY + (cursorWrapper.targetY - cursorWrapper.currentY) * 0.85
            cursorWrapper.velX = nextX - cursorWrapper.currentX
            cursorWrapper.velY = nextY - cursorWrapper.currentY
            cursorWrapper.currentX = nextX
            cursorWrapper.currentY = nextY
            cursorWrapper.x = cursorWrapper.currentX
            cursorWrapper.y = cursorWrapper.currentY

            cursorWrapper.speed = Math.sqrt(cursorWrapper.velX * cursorWrapper.velX + cursorWrapper.velY * cursorWrapper.velY)

            var targetAngle = Math.max(-14, Math.min(14, cursorWrapper.velX * 0.65))
            cursorWrapper.dynamicAngle += (targetAngle - cursorWrapper.dynamicAngle) * 0.35

            trailRepeater.pushPoint(cursorWrapper.currentX, cursorWrapper.currentY)
        }
    }

    // حاوية حلقات النقر المستقلة (6 حلقات متتالية تعمل عند كل ضغطة وتبقى ثابتة في مكان النقر)
    Item {
        id: ripplesLayer
        parent: cursorWrapper.parent
        anchors.fill: parent
        z: 99997

        Repeater {
            id: rippleRepeater
            model: 6

            Rectangle {
                id: rippleCircle
                width: 44
                height: 44
                radius: 22
                color: "transparent"
                border.width: 2.2
                border.color: "#88ffdb"
                opacity: 0
                scale: 0.2
                visible: opacity > 0

                function triggerAt(px, py) {
                    x = px - width / 2
                    y = py - height / 2
                    singleRippleAnim.restart()
                }

                ParallelAnimation {
                    id: singleRippleAnim
                    NumberAnimation { target: rippleCircle; property: "scale"; from: 0.2; to: 1.45; duration: 420; easing.type: Easing.OutExpo }
                    SequentialAnimation {
                        NumberAnimation { target: rippleCircle; property: "opacity"; from: 0.9; to: 0.9; duration: 60 }
                        NumberAnimation { target: rippleCircle; property: "opacity"; from: 0.9; to: 0.0; duration: 360; easing.type: Easing.OutQuad }
                    }
                }
            }
        }
    }

    // ذيل ضوئي ناعم خلف المؤشر
    Item {
        id: trailContainer
        parent: cursorWrapper.parent
        z: 99998

        Repeater {
            id: trailRepeater
            model: 7

            property var points: [
                {x: 0, y: 0}, {x: 0, y: 0}, {x: 0, y: 0}, {x: 0, y: 0},
                {x: 0, y: 0}, {x: 0, y: 0}, {x: 0, y: 0}
            ]

            function pushPoint(px, py) {
                var arr = points.slice()
                arr.pop()
                arr.unshift({x: px, y: py})
                points = arr
                for (var i = 0; i < count; i++) {
                    var item = itemAt(i)
                    if (item) {
                        item.x = points[i].x - item.width / 2 + 3
                        item.y = points[i].y - item.height / 2 + 3
                    }
                }
            }

            Rectangle {
                width: Math.max(2, (7 - index) * 1.1)
                height: width
                radius: width / 2
                color: "#6be8be"
                opacity: cursorWrapper.visible && cursorWrapper.speed > 1.5 ? ((7 - index) / 7) * Math.min(0.4, cursorWrapper.speed * 0.025) : 0
                Behavior on opacity { NumberAnimation { duration: 100 } }
            }
        }
    }

    Item {
        id: pointerVisual
        x: 0
        y: 0
        width: 56
        height: 56
        transformOrigin: Item.TopLeft

        scale: cursorWrapper.isPressed ? 0.85 : (1.0 + Math.min(0.10, cursorWrapper.speed * 0.004))
        rotation: cursorWrapper.dynamicAngle

        Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.3 } }

        // 1. مؤشر السهم العصري الرشيق المائل لليسار بدون زوايا حادة
        Canvas {
            id: cursorBody
            anchors.fill: parent
            antialiasing: true
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();

                ctx.save();
                ctx.shadowColor = "rgba(0, 0, 0, 0.45)";
                ctx.shadowBlur = 5;
                ctx.shadowOffsetX = 1.5;
                ctx.shadowOffsetY = 3;

                ctx.beginPath();
                ctx.moveTo(3, 2);
                ctx.quadraticCurveTo(2, 2, 3, 4);
                ctx.lineTo(10, 23);
                ctx.quadraticCurveTo(11.5, 26, 14, 24);
                ctx.lineTo(18, 18);
                ctx.lineTo(26, 16);
                ctx.quadraticCurveTo(29, 14.5, 27, 12);
                ctx.lineTo(5, 2.5);
                ctx.closePath();

                var grad = ctx.createLinearGradient(2, 2, 27, 23);
                grad.addColorStop(0.0, "#ffffff");
                grad.addColorStop(0.6, "#e6fff7");
                grad.addColorStop(1.0, "#8ef0cf");
                ctx.fillStyle = grad;
                ctx.fill();

                ctx.lineWidth = 1.8;
                ctx.lineJoin = "round";
                ctx.strokeStyle = "#2eb88a";
                ctx.stroke();
                ctx.restore();
            }
        }

        // 2. القطة النائمة الأكبر حجماً فوق ظهر المؤشر المائل
        Item {
            id: sleepingCat
            x: 8
            y: -1
            width: 34
            height: 24
            rotation: 23

            property real breathScale: 1.0
            SequentialAnimation on breathScale {
                loops: Animation.Infinite
                running: true
                NumberAnimation { to: 1.06; duration: 1600; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.00; duration: 1600; easing.type: Easing.InOutSine }
            }

            Canvas {
                id: catTail
                x: 22
                y: 5
                width: 18
                height: 18
                transformOrigin: Item.BottomLeft
                rotation: 0

                SequentialAnimation on rotation {
                    loops: Animation.Infinite
                    running: true
                    PauseAnimation { duration: 1850 }
                    NumberAnimation { to: 20; duration: 280; easing.type: Easing.OutQuad }
                    NumberAnimation { to: -9; duration: 320; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 0; duration: 260; easing.type: Easing.OutQuad }
                }

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.beginPath();
                    ctx.moveTo(1, 13);
                    ctx.bezierCurveTo(7, 13, 13, 8, 12, 2);
                    ctx.lineWidth = 3.8;
                    ctx.lineCap = "round";
                    ctx.strokeStyle = "#252a34";
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.moveTo(12, 3.5);
                    ctx.lineTo(12, 2);
                    ctx.lineWidth = 3.8;
                    ctx.lineCap = "round";
                    ctx.strokeStyle = "#ffffff";
                    ctx.stroke();
                }
            }

            Canvas {
                id: catBody
                anchors.fill: parent
                scale: sleepingCat.breathScale
                antialiasing: true
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();

                    ctx.beginPath();
                    ctx.ellipse(8, 8, 17, 11);
                    ctx.fillStyle = "#252a34";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.arc(9.5, 12, 6.8, 0, Math.PI * 2);
                    ctx.fillStyle = "#252a34";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.moveTo(4, 8.5);
                    ctx.lineTo(5.2, 2.8);
                    ctx.lineTo(9, 6.5);
                    ctx.closePath();
                    ctx.fillStyle = "#252a34";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.moveTo(10.2, 6.5);
                    ctx.lineTo(14, 2.8);
                    ctx.lineTo(14.8, 8.5);
                    ctx.closePath();
                    ctx.fillStyle = "#252a34";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.moveTo(5.2, 7.5);
                    ctx.lineTo(5.8, 4.4);
                    ctx.lineTo(8.1, 6.5);
                    ctx.closePath();
                    ctx.fillStyle = "#ff9ebb";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.moveTo(11.1, 6.5);
                    ctx.lineTo(13.4, 4.4);
                    ctx.lineTo(13.8, 7.5);
                    ctx.closePath();
                    ctx.fillStyle = "#ff9ebb";
                    ctx.fill();

                    ctx.beginPath();
                    ctx.arc(9, 12.2, 2.4, 0.1 * Math.PI, 0.9 * Math.PI);
                    ctx.lineWidth = 1.4;
                    ctx.strokeStyle = "#88ffdb";
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(6.5, 13.5, 1.3, 0, Math.PI * 2);
                    ctx.fillStyle = "rgba(255, 158, 187, 0.75)";
                    ctx.fill();
                }
            }
        }

        // 3. حروف zzz المتصاعدة للأعلى بهدوء
        Item {
            id: zzzContainer
            x: 13
            y: -10
            width: 26
            height: 26

            Text {
                id: z1
                text: "z"
                font.pixelSize: 10
                font.bold: true
                color: "#88ffdb"
                x: 2; y: 14; opacity: 0
                SequentialAnimation {
                    loops: Animation.Infinite
                    running: true
                    ParallelAnimation {
                        NumberAnimation { target: z1; property: "y"; from: 14; to: 0; duration: 2200; easing.type: Easing.OutQuad }
                        NumberAnimation { target: z1; property: "x"; from: 2; to: 6; duration: 2200; easing.type: Easing.InOutSine }
                        SequentialAnimation {
                            NumberAnimation { target: z1; property: "opacity"; from: 0; to: 0.95; duration: 600 }
                            PauseAnimation { duration: 900 }
                            NumberAnimation { target: z1; property: "opacity"; from: 0.95; to: 0; duration: 700 }
                        }
                    }
                    PauseAnimation { duration: 400 }
                }
            }

            Text {
                id: z2
                text: "z"
                font.pixelSize: 12
                font.bold: true
                color: "#ffffff"
                x: 6; y: 11; opacity: 0
                SequentialAnimation {
                    loops: Animation.Infinite
                    running: true
                    PauseAnimation { duration: 850 }
                    ParallelAnimation {
                        NumberAnimation { target: z2; property: "y"; from: 11; to: -4; duration: 2300; easing.type: Easing.OutQuad }
                        NumberAnimation { target: z2; property: "x"; from: 6; to: 13; duration: 2300; easing.type: Easing.InOutSine }
                        SequentialAnimation {
                            NumberAnimation { target: z2; property: "opacity"; from: 0; to: 0.9; duration: 600 }
                            PauseAnimation { duration: 950 }
                            NumberAnimation { target: z2; property: "opacity"; from: 0.9; to: 0; duration: 750 }
                        }
                    }
                }
            }

            Text {
                id: z3
                text: "Z"
                font.pixelSize: 13
                font.bold: true
                color: "#6be8be"
                x: 11; y: 8; opacity: 0
                SequentialAnimation {
                    loops: Animation.Infinite
                    running: true
                    PauseAnimation { duration: 1700 }
                    ParallelAnimation {
                        NumberAnimation { target: z3; property: "y"; from: 8; to: -9; duration: 2400; easing.type: Easing.OutQuad }
                        NumberAnimation { target: z3; property: "x"; from: 11; to: 18; duration: 2400; easing.type: Easing.InOutSine }
                        SequentialAnimation {
                            NumberAnimation { target: z3; property: "opacity"; from: 0; to: 0.85; duration: 600 }
                            PauseAnimation { duration: 1000 }
                            NumberAnimation { target: z3; property: "opacity"; from: 0.85; to: 0; duration: 800 }
                        }
                    }
                }
            }
        }
    }
}
