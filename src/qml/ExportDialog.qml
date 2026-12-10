/**
 * SPDX-FileCopyrightText: 2015 by Kåre Särs <kare.sars@iki .fi>
 * SPDX-FileCopyrightText: 2021 by Alexander Stippich <a.stippich@gmx.net>
 * SPDX-FileCopyrightText: 2024 by Thomas Duckworth <tduck973564@gmail.com>
 * SPDX-FileCopyrightText: 2024 by Milena Cole <mkoul@mail.ru>
 *  
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Dialogs

import org.kde.kirigami as Kirigami

import org.kde.skanpage

Kirigami.Dialog {
    id: exportDialog
    standardButtons: Kirigami.Dialog.Cancel

    implicitWidth: Kirigami.Units.gridUnit * 40

    property string fileTitle

    onAboutToShow: {
        skanpage.updateOCRLanguages();
    }

    header: ColumnLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.margins: Kirigami.Units.smallSpacing
        Layout.fillWidth: true

        Kirigami.Heading {
            Layout.margins: Kirigami.Units.largeSpacing
            text: i18nc("@title:window", "Export PDF")
            level: 1
        }

        RowLayout {
            Layout.alignment: Qt.AlignCenter
            Label {
                id: titleFieldLabel
                text: i18nc("@label", "Title:")
            }
            TextField {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 30 - titleFieldLabel.implicitWidth
                text: skanpage.documentModel.name !== skanpage.documentModel.defaultName ? skanpage.documentModel.name : skanpage.nameTemplate.parseSamples(skanpage.configuration.nameTemplate)
                onTextChanged: fileTitle = text
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            visible: skanpage.languageModel.rowCount() > 0
        }
    }

    contentItem: ListView {
        id: listView
        implicitWidth: exportDialog.implicitWidth
        implicitHeight: visible ? Kirigami.Units.gridUnit * 25 : 0
        clip: true

        ScrollBar.vertical: ScrollBar {
            id: scrollBar
        }

        headerPositioning: ListView.OverlayHeader
        header: Kirigami.InlineViewHeader {
            width: scrollBar.visible ? listView.width - scrollBar.width : listView.width
            topPadding: Kirigami.Units.largeSpacing
            bottomPadding: Kirigami.Units.largeSpacing

            text: i18n("Optical Character Recognition")

            Switch {
                text: i18nc("@option:check Enable optical character recognition", "Enable")
                enabled: skanpage.languageModel.rowCount() > 0
                checked: skanpage.configuration.ocrEnabled
                onToggled: skanpage.configuration.ocrEnabled = checked
            }
            Kirigami.ContextualHelpButton {
                toolTipText: i18nc("@info:usagetip", "If the required languages are not listed, install the appropriate language files for Tesseract (for example with a package manager), and reopen this dialog.")
            }
        }

        footerPositioning: ListView.OverlayFooter
        footer: Kirigami.Separator {
            width: listView.width
        }

        model: skanpage.languageModel
        delegate: CheckDelegate {
            enabled: skanpage.configuration.ocrEnabled
            implicitWidth: scrollBar.visible ? listView.width - scrollBar.width : listView.width
            text: "%1 [%2]".arg(model.name).arg(model.code)
            checked: model.use
            onClicked: model.use = checked
        }
    }

    customFooterActions: [
        /* A custom action for AcceptRole is required because the standard button would close the dialog */
        Kirigami.Action {
            id: actionSave
            text: i18n("Save")
            icon.name: "document-save"
            onTriggered: fileNameDialog.open()
        }
    ]

    FileDialog {
        id: fileNameDialog
        selectedFile: skanpage.configuration.defaultFolder + "/" + fileTitle
        fileMode: FileDialog.SaveFile
        nameFilters: skanpage.formatModel.pdfFormatFilter()
        onAccepted: {
            skanpage.documentModel.exportPDF(selectedFile, fileTitle, skanpage.configuration.ocrEnabled);
            exportDialog.close();
        }
    }
}
