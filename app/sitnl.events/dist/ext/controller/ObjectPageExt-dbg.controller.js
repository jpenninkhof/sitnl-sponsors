sap.ui.define(["sap/ui/core/mvc/ControllerExtension"], function (ControllerExtension) {
    "use strict";

    // Shows the "Order" column (the arrows) only while the event is being edited.
    // If anything goes wrong the column just stays as it is.
    return ControllerExtension.extend("sitnl.events.ext.controller.ObjectPageExt", {
        override: {
            onAfterRendering: function () {
                try {
                    var oView = this.base.getView();
                    var oUi = oView.getModel("ui");
                    if (!oUi) {
                        return;
                    }
                    var update = function () {
                        var bEditable = !!oUi.getProperty("/isEditable");
                        oView.findAggregatedObjects(true, function (o) {
                            return o.isA("sap.ui.mdc.table.Column") && o.getHeader() === "Order";
                        }).forEach(function (oColumn) {
                            oColumn.setVisible(bEditable);
                        });
                    };
                    if (!this._sitnlBinding) {
                        this._sitnlBinding = oUi.bindProperty("/isEditable");
                        this._sitnlBinding.attachChange(update);
                    }
                    update();
                    setTimeout(update, 300); // the table may be created after the page
                } catch (e) {
                    // cosmetic only
                }
            }
        }
    });
});
