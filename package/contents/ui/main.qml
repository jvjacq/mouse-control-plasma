import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

// An expanding panel spacer (sized like org.kde.plasma.panelspacer) whose empty
// space minimizes the focused window on left click and closes it on right click.
PlasmoidItem {
    id: root

    readonly property bool horizontal: Plasmoid.formFactor !== PlasmaCore.Types.Vertical
    readonly property bool editMode: Plasmoid.containment.corona?.editMode ?? false

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: editMode ? Kirigami.Units.gridUnit * 2 : 1
    Layout.minimumHeight: editMode ? Kirigami.Units.gridUnit * 2 : 1
    Layout.preferredWidth: horizontal ? optimalSize : 0
    Layout.preferredHeight: horizontal ? 0 : optimalSize

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // The panel's GridLayout that holds all applets.
    readonly property GridLayout panelLayout: {
        let candidate = root.parent;
        while (candidate) {
            if (candidate instanceof GridLayout)
                return candidate;
            candidate = candidate.parent;
        }
        return null;
    }

    // Topmost item of the panel scene, i.e. the full panel length.
    readonly property Item panelItem: {
        let candidate = panelLayout;
        while (candidate?.parent)
            candidate = candidate.parent;
        return candidate;
    }

    function isExpandingSpacer(child) {
        const plasmoid = child.applet?.plasmoid;
        if (!plasmoid)
            return false;
        if (plasmoid.pluginName === Plasmoid.pluginName)
            return true;
        return plasmoid.pluginName === "org.kde.plasma.panelspacer" && plasmoid.configuration.expanding;
    }

    // Same algorithm as the stock spacer, so widgets between two spacers
    // (e.g. a clock) stay centred on the panel.
    readonly property real optimalSize: {
        if (!panelLayout || !panelItem)
            return 0;
        let expandingSpacers = 0;
        let thisSpacerIndex = null;
        let sizeHints = [0];
        for (const child of panelLayout.children) {
            if (!child.visible)
                continue;
            if (isExpandingSpacer(child)) {
                if (child.applet.plasmoid === Plasmoid)
                    thisSpacerIndex = expandingSpacers;
                sizeHints.push(0);
                expandingSpacers += 1;
            } else if (horizontal) {
                sizeHints[sizeHints.length - 1] += Math.min(child.Layout.maximumWidth, Math.max(child.Layout.minimumWidth, child.Layout.preferredWidth)) + panelLayout.rowSpacing;
            } else {
                sizeHints[sizeHints.length - 1] += Math.min(child.Layout.maximumHeight, Math.max(child.Layout.minimumHeight, child.Layout.preferredHeight)) + panelLayout.columnSpacing;
            }
        }
        if (thisSpacerIndex === null)
            return 0;
        sizeHints[0] *= 2;
        sizeHints[sizeHints.length - 1] *= 2;
        const length = horizontal ? panelItem.width : panelItem.height;
        const opt = length / expandingSpacers - sizeHints[thisSpacerIndex] / 2 - sizeHints[thisSpacerIndex + 1] / 2;
        return Math.max(opt, 0);
    }

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
    }

    function activeWindow() {
        const index = tasksModel.activeTask;
        return index.valid ? index : null;
    }

    fullRepresentation: MouseArea {
        // Let the panel handle clicks while it is being edited.
        enabled: !root.editMode
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: mouse => {
            const index = root.activeWindow();
            if (!index)
                return;
            if (mouse.button === Qt.LeftButton && Plasmoid.configuration.leftClickMinimize) {
                if (!tasksModel.data(index, TaskManager.AbstractTasksModel.IsMinimized))
                    tasksModel.requestToggleMinimized(index);
            } else if (mouse.button === Qt.RightButton && Plasmoid.configuration.rightClickClose) {
                tasksModel.requestClose(index);
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Kirigami.Theme.highlightColor
            opacity: root.editMode ? 1 : 0.2
            visible: root.editMode || animator.running
            Behavior on opacity {
                NumberAnimation {
                    id: animator
                    duration: Kirigami.Units.longDuration
                    easing.type: root.editMode ? Easing.InCubic : Easing.OutCubic
                }
            }
        }
    }
}
