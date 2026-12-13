sap.ui.define(["sap/m/MessageToast"], function (MessageToast) {
    "use strict";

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

    return {
        onMoveUp: function (oEvent) {
            return move("moveUp", oEvent);
        },
        onMoveDown: function (oEvent) {
            return move("moveDown", oEvent);
        }
    };
});
