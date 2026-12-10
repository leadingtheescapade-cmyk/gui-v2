/*
** Copyright (C) 2024 Victron Energy B.V.
** See LICENSE.txt for license information.
*/

import QtQuick
import Victron.VenusOS

Item {
    id: effectRoot
    anchors.fill: parent

    property real radius
    property color color: Qt.rgba(Theme.color_font_primary.r, Theme.color_font_primary.g, Theme.color_font_primary.b, 0.1)
    property bool goldEnabled: true
    property bool brightGold: false
    property bool goldActive: false
    readonly property bool useGold: Theme.colorScheme === Theme.Dark && goldEnabled

    function start(x, y) {
        if (useGold) {
            goldTimer.stop()
            goldActive = true
        } else {
            shaderEffect.start(x, y)
        }
    }

    function stop() {
        if (useGold) {
            if (goldActive)
                goldTimer.restart()
        } else {
            shaderEffect.stop()
        }
    }

    function cancel() {
        goldTimer.stop()
        goldActive = false
        if (!useGold)
            shaderEffect.stop()
    }

    onUseGoldChanged: {
        goldTimer.stop()
        goldActive = false
    }

    Timer {
        id: goldTimer
        interval: 350
        onTriggered: effectRoot.goldActive = false
    }

    Rectangle {
        anchors.fill: parent
        radius: effectRoot.radius
        visible: effectRoot.useGold && effectRoot.goldActive
        color: effectRoot.brightGold ? "#D9BD88" : "#90602D"
        border.width: 1
        border.color: "#FFE0A0"
    }

    ShaderEffect {
    	id: shaderEffect

    	function start(x, y) {
    		shaderEffect.touchPos = Qt.point(x, y)
    		releaseEffect.stop()
    		pressEffect.start()
    		_stopPending = false
    	}

    	function stop() {
    		if (!pressEffect.running) {
    			releaseEffect.start()
    		} else {
    			_stopPending = true
    		}
    	}

    	property bool _stopPending
    	property real radius: effectRoot.radius
    	property real progress
    	property point touchPos
    	property real aspectRatio: height > 0 ? width/height : 1.0
    	property real radiusRatio: height > 0 ? shaderEffect.radius/height : 0.0
    	property color color: effectRoot.color

    	visible: !effectRoot.useGold
    	opacity: 0.0
    	anchors.fill: parent
    	fragmentShader:  "qrc:/components/controls/presseffect.frag.qsb"

    	ParallelAnimation {
    		id: pressEffect

    		onStopped: if (_stopPending) releaseEffect.start()

    		OpacityAnimator {
    			target: shaderEffect
    			from: 0.0
    			to: 1.0
    			duration: 400
    			easing.type: Easing.OutSine
    		}

    		// TODO: Migrate to non-blocking UniformAnimator once QTBUG-124152 has been fixed
    		NumberAnimation {
    			target: shaderEffect
    			property: "progress"
    			from: 0.0
    			to: 1.0
    			duration: 400
    			easing.type: Easing.OutSine
    		}
    	}

    	ParallelAnimation {
    		id: releaseEffect

    		OpacityAnimator {
    			target: shaderEffect
    			from: 1.0
    			to: 0.0
    			duration: 300
    			easing.type: Easing.InSine
    		}

    		// TODO: Migrate to non-blocking UniformAnimator once QTBUG-124152 has been fixed
    		NumberAnimation {
    			target: shaderEffect
    			property: "progress"
    			from: shaderEffect.progress
    			to: 1.0
    			duration: 300
    			easing.type: Easing.InSine
    		}
    	}
    }
}
