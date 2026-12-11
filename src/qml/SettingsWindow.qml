/**
 * SPDX-FileCopyrightText: 2022 by Alexander Stippich <a.stippich@gmx.net>
 * SPDX-FileCopyrightText: 2024 by Milena Cole <mkoul@mail.ru>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Dialogs

import org.kde.kirigami as Kirigami
import org.kde.kirigami.forms as KF

import org.kde.skanpage

ApplicationWindow {
    id: settingsWindow

    title: i18n("Configure")
    color: Kirigami.Theme.backgroundColor

    flags: Qt.Dialog | Qt.CustomizeWindowHint | Qt.WindowTitleHint
        | Qt.WindowCloseButtonHint | Qt.WindowMinimizeButtonHint | Qt.WindowMaximizeButtonHint

    minimumWidth: Kirigami.Units.gridUnit * 30
    minimumHeight: Kirigami.Units.gridUnit * 15
    width: form.implicitWidth + Kirigami.Units.gridUnit * 4
    height: form.implicitHeight + Kirigami.Units.gridUnit * 4

    Kirigami.ScrollablePage {
        anchors.fill: parent
        KF.Form {
            id: form
            anchors.fill: parent
            anchors.margins: Kirigami.Units.gridUnit

            ButtonGroup { id: allDevicesGroup }

            KF.FormGroup {
                KF.FormEntry {
                    title: i18nc("@title:group", "Devices to show:")
                    contentItem: RadioButton {
                        Layout.fillWidth: true
                        text: i18nc("@option:radio Devices to show for scanning", "Scanners only")
                        ButtonGroup.group: allDevicesGroup
                        checked: !skanpage.configuration.showAllDevices
                    }
                }
                KF.FormEntry {
                    contentItem: RadioButton {
                        Layout.fillWidth: true
                        text: i18nc("@option:radio Devices to show for scanning", "Scanners, cameras, and virtual devices")
                        ButtonGroup.group: allDevicesGroup
                        checked: skanpage.configuration.showAllDevices
                        onCheckedChanged: skanpage.configuration.showAllDevices = checked
                    }
                }
                Kirigami.SizeGroup {
                    id: fileControlsSizeGroup
                    mode: Kirigami.SizeGroup.Width
                    items: [
                        formatComboBox,
                        folderLabel,
                        templateLabel
                    ]
                }
                KF.FormEntry {
                    title: i18nc("@label:listbox", "Default file format:")
                    contentItem: ComboBox {
                        id: formatComboBox
                        model: skanpage.formatModel
                        textRole: "comment"
                        valueRole: "nameFilter"
                        onActivated: function (index) {
                            skanpage.configuration.defaultNameFilterIndex = index
                        }
                        Component.onCompleted: {
                            const index = skanpage.configuration.defaultNameFilterIndex
                            currentIndex = index >= 0 ? index : 0
                        }
                    }
                }

                KF.FormEntry {
                    title: i18nc("@label:textbox", "Default save location:")
                    contentItem: Kirigami.ActionTextField {
                        id: folderLabel
                        text: skanpage.configuration.defaultFolder
                        readOnly: true
                    }
                    trailingItems: [
                        Button {
                            icon.name: "document-open-folder"
                            onClicked: selectFolderDialog.open()
                        },
                        Item { Layout.fillWidth: true }
                    ]
                }

                KF.FormEntry {
                    title: i18nc("@label:textbox", "Title template:")
                    contentItem: Kirigami.ActionTextField {
                        id: templateLabel
                        text: skanpage.configuration.nameTemplate
                        onTextEdited: skanpage.configuration.nameTemplate = templateLabel.text
                    }
                }

                KF.FormEntry {
                    title: i18nc("@label file name preview", "Preview:")
                    contentItem: Label {
                        id: namePreview
                        Layout.fillWidth: true
                        Layout.preferredWidth: templateLabel.Layout.preferredWidth
                        wrapMode: Text.WrapAnywhere
                        text: skanpage.nameTemplate.parseSamples(folderLabel.text, templateLabel.text, skanpage.formatModel.getData(formatComboBox.currentIndex, FormatModel.SuffixRole))
                    }
                }

                KF.FormEntry {
                    contentItem: Label {
                        Layout.fillWidth: true
                        Layout.preferredWidth: templateLabel.Layout.preferredWidth
                        wrapMode: Text.Wrap
                        text: i18nc("@title:group", "You can use the following placeholders in the file name, which will be replaced with actual text when the file is saved:")
                    }
                }

                Kirigami.SizeGroup {
                    id: tokenSizeGroup
                    mode: Kirigami.SizeGroup.Width
                }
                Repeater {
                    model: {
                        let array = []
                        for (let i = 0; i < 8; ++i) {
                            array.push({"token": skanpage.nameTemplate.getSample(i),
                                        "label": skanpage.nameTemplate.getSampleName(i)})
                        }
                        return array
                    }
                    delegate: KF.FormEntry {
                        id: delegate
                        required property var modelData
                        // Make gaps between hover handlers
                        contentItem: Button {
                            id: button
                            text: delegate.modelData.token
                            Layout.fillWidth: false
                            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                            onClicked: settingsWindow.addSample(text)
                            Component.onCompleted: tokenSizeGroup.items.push(this)
                        }
                        trailingItems: Label {
                            // Extra spacing between labels
                            Layout.leftMargin: parent?.spacing ?? Kirigami.Units.smallSpacing
                            Layout.fillWidth: true
                            text: delegate.modelData.label
                        }
                    }
                }
            }
        }
    }

    function addSample(text) {
        const pos = templateLabel.cursorPosition;
        templateLabel.text = skanpage.nameTemplate.addSampleToText(templateLabel.text, text, pos);
        skanpage.configuration.nameTemplate = templateLabel.text;
        templateLabel.focus = true;
        templateLabel.cursorPosition = pos + text.length
    }

    FolderDialog {
        id: selectFolderDialog

        currentFolder: skanpage.configuration.defaultFolder
        onAccepted: {
            skanpage.configuration.defaultFolder = selectedFolder
        }
    }
}
