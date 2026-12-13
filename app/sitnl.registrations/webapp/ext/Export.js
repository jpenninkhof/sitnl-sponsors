sap.ui.define([
    "sap/m/Dialog", "sap/m/Button", "sap/m/Select", "sap/m/Label", "sap/m/MessageBox", "sap/m/MessageToast",
    "sap/ui/core/Item", "sitnl/registrations/ext/Workbook", "sap/ui/model/Filter", "sap/ui/model/Sorter"
], function (Dialog, Button, Select, Label, MessageBox, MessageToast, Item, Workbook, Filter, Sorter) {
    "use strict";

    // "Download participants (Excel)": the organiser picks an event, the server returns the
    // table and it is saved as an Excel file here (an action cannot return a file to this app).
    function download(model, code, busy) {
        var action = model.bindContext("/exportRegistrations(...)");
        action.setParameter("event", code);
        return action.execute().then(function () {
            var result = action.getBoundContext().getValue();
            var table = JSON.parse(result.table);
            if (!table.rows.length) {
                MessageToast.show("There are no registrations for this event.");
                return;
            }
            return Workbook.build(table.title, table.head, table.rows).then(function (blob) {
                Workbook.save(blob, result.filename);
            });
        });
    }

    return {
        onExport: function (context, selected) {
            var model = (this && this.getModel && this.getModel()) || (selected && selected[0] && selected[0].getModel()) || (context && context.getModel());
            var select = new Select({ width: "100%" });
            var dialog = new Dialog({
                title: "Download participants (Excel)",
                contentWidth: "24rem",
                content: [new Label({ text: "Event", labelFor: select }), select],
                beginButton: new Button({
                    text: "Download", type: "Emphasized", enabled: false,
                    press: function () {
                        var button = this;
                        button.setEnabled(false);
                        download(model, select.getSelectedKey()).then(function () {
                            dialog.close();
                            MessageToast.show("Downloaded");
                        }).catch(function (e) {
                            button.setEnabled(true);
                            MessageBox.error(e && e.message ? e.message : "The download failed.");
                        });
                    }
                }),
                endButton: new Button({ text: "Cancel", press: function () { dialog.close(); } }),
                afterClose: function () { dialog.destroy(); }
            });
            dialog.addStyleClass("sapUiContentPadding");
            dialog.open();
            // newest event first
            model.bindList("/Events", null, [new Sorter("eventDate", true)], [new Filter("IsActiveEntity", "EQ", true)])
                .requestContexts(0, 100).then(function (contexts) {
                    contexts.forEach(function (c) {
                        var ev = c.getObject();
                        select.addItem(new Item({ key: ev.code, text: ev.title }));
                    });
                    if (contexts.length) {
                        select.setSelectedKey(contexts[0].getObject().code);
                        dialog.getBeginButton().setEnabled(true);
                    }
                });
        }
    };
});
