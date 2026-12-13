sap.ui.define([
    "sap/m/Dialog", "sap/m/Button", "sap/m/List", "sap/m/StandardListItem", "sap/m/SearchField", "sap/m/MessageBox",
    "sap/ui/model/Filter", "sap/ui/model/Sorter"
], function (Dialog, Button, List, StandardListItem, SearchField, MessageBox, Filter, Sorter) {
    "use strict";

    // "Select sponsors": tick the sponsors of this event in the full list of sponsors.
    // Changes are made in the draft of the event and saved with the event.
    return {
        onSelect: function (context) {
            var model = context.getModel();
            var links = model.bindList("sponsors", context, null, null, { $$groupId: "$auto" });
            var list = new List({ mode: "MultiSelect", includeItemInSelection: true, growing: true, growingThreshold: 200 });
            var current = {}; // sponsor id -> link context
            var state = {};   // sponsor id -> ticked (also for items hidden by the search)
            var dialog;

            var search = new SearchField({
                placeholder: "Search sponsors",
                liveChange: function (e) {
                    var text = e.getParameter("newValue").toLowerCase();
                    list.getItems().forEach(function (item) {
                        item.setVisible(!text || item.getTitle().toLowerCase().indexOf(text) >= 0);
                    });
                }
            });
            list.attachSelectionChange(function (e) {
                e.getParameter("listItems").forEach(function (item) { state[item.data("id")] = item.getSelected(); });
            });

            dialog = new Dialog({
                title: "Sponsors of this event",
                contentWidth: "28rem",
                contentHeight: "28rem",
                content: [search, list],
                beginButton: new Button({
                    text: "Apply", type: "Emphasized",
                    press: function () {
                        var work = [];
                        Object.keys(state).forEach(function (id) {
                            if (!state[id] && current[id]) work.push(current[id].delete());
                            if (state[id] && !current[id]) links.create({ sponsor_ID: id }, true);
                        });
                        Promise.all(work).then(function () {
                            return model.submitBatch("$auto");
                        }).then(function () {
                            return context.requestSideEffects([{ $NavigationPropertyPath: "sponsors" }]);
                        }).then(function () {
                            dialog.close();
                        }).catch(function (e) {
                            MessageBox.error(e && e.message ? e.message : "The sponsors could not be changed.");
                        });
                    }
                }),
                endButton: new Button({ text: "Cancel", press: function () { dialog.close(); } }),
                afterClose: function () { dialog.destroy(); }
            });
            dialog.addStyleClass("sapUiContentPadding");
            dialog.open();

            Promise.all([
                links.requestContexts(0, 500),
                model.bindList("/Sponsors", null, [new Sorter("name")], [new Filter("IsActiveEntity", "EQ", true)]).requestContexts(0, 500)
            ]).then(function (res) {
                res[0].forEach(function (c) { current[c.getObject().sponsor_ID] = c; });
                res[1].forEach(function (c) {
                    var sp = c.getObject();
                    var item = new StandardListItem({ title: sp.name, description: sp.sponsortype || "", selected: !!current[sp.ID] });
                    item.data("id", sp.ID);
                    list.addItem(item);
                });
            });
        }
    };
});
