// One-off task: adds an empty answer for every visible question a visitor left
// empty on an existing registration (new registrations get these automatically).
//   node srv/lib/backfill-answers.js
// Run in Cloud Foundry with: cf run-task sitnl-srv --command "node srv/lib/backfill-answers.js"
const cds = require('@sap/cds');
const { isVisible } = require('./questions');

(async () => {
    cds.model = cds.linked(await cds.load(process.env.SITNL_CSN || '*'));
    await cds.connect.to('db');
    const { Registrations, Questions, Answers } = cds.entities('sitnl');
    const regs = await SELECT.from(Registrations).columns('ID', 'event_ID');
    const questions = await SELECT.from(Questions).orderBy('position');
    const answers = await SELECT.from(Answers).columns('registration_ID', 'code', 'value');
    const rows = [];
    for (const r of regs) {
        const given = {};
        for (const a of answers) if (a.registration_ID === r.ID) given[a.code] = a.value;
        const accepted = {};
        for (const q of questions.filter((x) => x.event_ID === r.event_ID)) {
            if (!isVisible(q, accepted)) continue;
            accepted[q.code] = String(given[q.code] ?? '').split('; ').join('\n');
            if (!(q.code in given)) rows.push({ registration_ID: r.ID, question_ID: q.ID, code: q.code, label: q.label, value: q.type === 'yesno' ? 'no' : '' });
        }
    }
    if (rows.length) await INSERT.into(Answers).entries(rows);
    console.log(`Added ${rows.length} empty answer(s)`);
    await cds.disconnect();
})().catch((e) => { console.error(e.message); process.exit(1); });
