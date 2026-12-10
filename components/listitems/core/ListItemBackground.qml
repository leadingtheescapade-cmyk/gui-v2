/*
** Copyright (C) 2023 Victron Energy B.V.
** See LICENSE.txt for license information.
*/

import QtQuick
import Victron.VenusOS

Rectangle {
	implicitWidth: parent ? parent.width : 0
	color: Theme.color_listItem_background
	radius: Theme.geometry_listItem_radius
    border.width: Theme.colorScheme === Theme.Dark ? 1 : 0
    border.color: "#80683F"
}
