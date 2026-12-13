// One-off task: connects every sponsor that is not connected to any event yet
// to the given event, directly in the database.
//   node srv/lib/link-sponsors.js <event code>
// Run in Cloud Foundry with: cf run-task sitnl-srv --command "node srv/lib/link-sponsors.js sitnl2027"
const cds = require('@sap/cds');

(async () => {
    const code = process.argv[2];
    if (!code) throw new Error('Usage: node link-sponsors.js <event code>');
    cds.model = cds.linked(await cds.load(process.env.SITNL_CSN || '*'));
    await cds.connect.to('db');
    const { Events, Sponsors, EventSponsors } = cds.entities('sitnl');
    const ev = await SELECT.one.from(Events).columns('ID').where({ code });
    if (!ev) throw new Error(`Unknown event: ${code}`);
    const linked = new Set((await SELECT.from(EventSponsors).columns('sponsor_ID')).map((l) => l.sponsor_ID));
    const rows = (await SELECT.from(Sponsors).columns('ID')).filter((s) => !linked.has(s.ID))
        .map((s) => ({ event_ID: ev.ID, sponsor_ID: s.ID }));
    if (rows.length) await INSERT.into(EventSponsors).entries(rows);
    console.log(`Connected ${rows.length} sponsor(s) to ${code}`);
    await cds.disconnect();
})().catch((e) => { console.error(e.message); process.exit(1); });
