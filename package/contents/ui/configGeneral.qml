import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_leftClickMinimize: leftClick.checked
    property alias cfg_rightClickClose: rightClick.checked
    // Plasma also passes each entry's default value; declared to avoid load warnings
    property bool cfg_leftClickMinimizeDefault
    property bool cfg_rightClickCloseDefault

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: leftClick
            Kirigami.FormData.label: i18n("Clicks:")
            text: i18n("Left-click to minimize the focused window")
        }
        QQC2.CheckBox {
            id: rightClick
            text: i18n("Right-click to close the focused window")
        }
    }
}
