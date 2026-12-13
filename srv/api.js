const cds = require('@sap/cds');

// Public sponsors list. Sponsors are master data; they are listed on the events
// they are connected to:
//   /api/sponsors                 sponsors connected to at least one open event
//   /api/sponsors?event=<code>    sponsors connected to that event
module.exports = class sitnlApi extends cds.ApplicationService {
    init() {
        this.before('READ', 'sponsors', async (req) => {
            const code = req.http?.req?.query?.event;
            const { EventSponsors } = cds.entities('sitnl');
            const where = code ? { 'event.code': String(code) } : { 'event.open': true };
            const links = await SELECT.from(EventSponsors).columns('sponsor_ID').where(where);
            const ids = [...new Set(links.map((l) => l.sponsor_ID))];
            if (!ids.length) ids.push('00000000-0000-0000-0000-000000000000'); // none: empty list
            req.query.where({ ID: { in: ids } });
        });
        return super.init();
    }
};
