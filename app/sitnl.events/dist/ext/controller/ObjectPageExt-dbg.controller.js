sap.ui.define(["sap/ui/core/mvc/ControllerExtension", "sap/m/MessageToast"], function (ControllerExtension, MessageToast) {
    "use strict";

    // Shows the "Order" column (the arrows) only while the event is being edited.
    // If anything goes wrong the column just stays as it is.
    // Calls the bound action moveUp / moveDown on the question of this row, then
    // reloads the list so the new order shows.
    function move(action, oEvent) {
        var oContext = oEvent.getSource().getBindingContext();
        if (!oContext) {
            return;
        }
        var oListBinding = oContext.getBinding();
        return oContext.getModel()
            .bindContext("sitnlSrv." + action + "(...)", oContext)
            .execute("$auto")
            .then(function () {
                oListBinding.refresh();
            })
            .catch(function (oError) {
                MessageToast.show((oError && oError.message) || "Could not move the question");
            });
    }

    return ControllerExtension.extend("sitnl.events.ext.controller.ObjectPageExt", {
        onMoveUp: function (oEvent) {
            return move("moveUp", oEvent);
        },
        onMoveDown: function (oEvent) {
            return move("moveDown", oEvent);
        },
        override: {
            onAfterRendering: function () {
                try {
                    var oView = this.base.getView();
                    var oUi = oView.getModel("ui");
                    if (!oUi || this._sitnlTimer) {
                        return;
                    }
                    // The table is created after the page and can be rebuilt (edit, save,
                    // discard), so keep the column in step with the edit state.
                    this._sitnlTimer = setInterval(function () {
                        if (!oView.getDomRef()) {
                            return;
                        }
                        var bEditable = !!oUi.getProperty("/isEditable");
                        // the real table column (sap.m.Column) with the header "Order"
                        oView.findAggregatedObjects(true, function (o) {
                            var oHeader = o.isA("sap.m.Column") && o.getHeader();
                            return !!oHeader && oHeader.getText && oHeader.getText() === "Order";
                        }).forEach(function (oColumn) {
                            if (oColumn.getVisible() !== bEditable) {
                                oColumn.setVisible(bEditable);
                            }
                        });
                    }, 250);
                } catch (e) {
                    // cosmetic only
                }
            }
        }
    });
});
