sap.ui.define(["sap/m/MessageToast"], function (MessageToast) {
    "use strict";

    // "Refresh": reload the list of registrations with the current filters.
    return {
        onRefresh: function (context, selected) {
            var model = (this && this.getModel && this.getModel()) || (selected && selected[0] && selected[0].getModel()) || (context && context.getModel());
            var done = function () { MessageToast.show("Registrations refreshed."); };
            if (this && typeof this.refresh === "function") {
                // ExtensionAPI of the list report: runs the search again
                return Promise.resolve(this.refresh()).then(done);
            }
            model.refresh();
            done();
        }
    };
});
