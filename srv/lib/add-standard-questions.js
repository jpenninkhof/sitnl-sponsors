// One-off task: adds the standard questions (the fields of the first
// registration mail) to an existing event, directly in the database.
//   node srv/lib/add-standard-questions.js <event code>
// Run in Cloud Foundry with: cf run-task sitnl-srv --command "node srv/lib/add-standard-questions.js sitnl2027"
// Questions whose code already exists on the event are left alone.
const cds = require('@sap/cds');
const STANDARD = require('./standard-questions');

(async () => {
    const code = process.argv[2];
    if (!code) throw new Error('Usage: node add-standard-questions.js <event code>');
    cds.model = cds.linked(await cds.load(process.env.SITNL_CSN || '*'));
    await cds.connect.to('db');
    const { Events, Questions } = cds.entities('sitnl');
    const ev = await SELECT.one.from(Events).columns('ID').where({ code });
    if (!ev) throw new Error(`Unknown event: ${code}`);
    const have = new Set((await SELECT.from(Questions).columns('code').where({ event_ID: ev.ID })).map((q) => q.code));
    const rows = STANDARD.filter((q) => !have.has(q.code)).map((q) => ({
        event_ID: ev.ID, position: q.position, code: q.code, label: q.label, help: q.help || null, type: q.type,
        options: q.options || null, required: !!q.required, sensitive: !!q.sensitive,
        showIfCode: q.showIfCode || null, showIfValue: q.showIfValue || null
    }));
    if (rows.length) await INSERT.into(Questions).entries(rows);
    console.log(`Added ${rows.length} question(s) to ${code}`);
    await cds.disconnect();
})().catch((e) => { console.error(e.message); process.exit(1); });
