const cds = require('@sap/cds');

module.exports = class sitnlApi extends cds.ApplicationService {
    init() {
        // Flag sessions that reached their capacity. Counts are not exposed.
        this.after('READ', 'sessions', async (rows) => {
            const list = (Array.isArray(rows) ? rows : [rows]).filter((r) => r && r.ID);
            if (!list.length) return;
            const { Sessions, RegistrationSessions } = cds.entities('sitnl');
            const ids = list.map((r) => r.ID);
            const caps = await SELECT.from(Sessions).columns('ID', 'capacity').where({ ID: { in: ids } });
            const used = await SELECT.from(RegistrationSessions)
                .columns('session_ID', 'count(*) as n').where({ session_ID: { in: ids } }).groupBy('session_ID');
            const count = Object.fromEntries(used.map((u) => [u.session_ID, Number(u.n)]));
            const cap = Object.fromEntries(caps.map((c) => [c.ID, c.capacity]));
            for (const r of list) r.full = cap[r.ID] != null && (count[r.ID] || 0) >= cap[r.ID];
        });
        return super.init();
    }
};
