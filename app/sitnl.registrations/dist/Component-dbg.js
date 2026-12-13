sap.ui.define(
    ["sap/fe/core/AppComponent"],
    function (Component) {
        "use strict";

        // The organiser's filter bar values are remembered in this browser (localStorage)
        // and put back when the app is opened again.
        var KEY = "sitnl.registrations.filters";

        function read() {
            try {
                return JSON.parse(window.localStorage.getItem(KEY));
            } catch (e) {
                return null;
            }
        }

        // conditions per filter field, taken from the fields themselves (they include the texts)
        function collect(bar) {
            var used = {};
            bar.getFilterItems().forEach(function (field) {
                var conditions = field.getConditions ? field.getConditions() : [];
                if (conditions && conditions.length) {
                    used[field.getPropertyKey ? field.getPropertyKey() : field.getFieldPath()] = conditions.map(function (c) {
                        return { operator: c.operator, values: c.values, validated: c.validated };
                    });
                }
            });
            return used;
        }

        function write(bar) {
            try {
                var used = collect(bar);
                if (Object.keys(used).length) window.localStorage.setItem(KEY, JSON.stringify(used));
                else window.localStorage.removeItem(KEY);
            } catch (e) {
                /* storage not available: nothing to remember */
            }
        }

        function restore(bar) {
            var saved = read();
            if (saved && !Object.keys(collect(bar)).length) {
                bar.getFilterItems().forEach(function (field) {
                    var name = field.getPropertyKey ? field.getPropertyKey() : field.getFieldPath();
                    if (saved[name]) field.setConditions(saved[name]);
                });
                // let the fields hand their values to the filter bar before searching
                setTimeout(function () { bar.triggerSearch(); }, 500);
            }
            bar.attachFiltersChanged(function () {
                write(bar);
            });
        }

        return Component.extend("sitnl.registrations.Component", {
            metadata: {
                manifest: "json"
            },

            init: function () {
                Component.prototype.init.apply(this, arguments);
                var tries = 0;
                var timer = setInterval(function () {
                    var bar = sap.ui.getCore().byId("sitnl.registrations::RegistrationsList--fe::FilterBar::Registrations");
                    if (!bar || !bar.getFilterConditions || !bar.getDomRef()) {
                        if (++tries > 120) clearInterval(timer);
                        return;
                    }
                    clearInterval(timer);
                    // give the drop-down time to load its entries, so it can show the name
                    setTimeout(function () { restore(bar); }, 1500);
                }, 500);
            }
        });
    }
);
