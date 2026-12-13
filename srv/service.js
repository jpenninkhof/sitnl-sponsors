const cds = require('@sap/cds');
const { Readable } = require('stream');

const STANDARD_QUESTIONS = require('./lib/standard-questions');
const { slug, unique } = require('./lib/slug');

// Excel: cells starting with these characters would run as a formula
const csvCell = (v) => {
    let t = v == null ? '' : String(v);
    if (/^[=+\-@\t\r]/.test(t)) t = `'${t}`;
    return /[;"\n\r]/.test(t) ? `"${t.replace(/"/g, '""')}"` : t;
};

module.exports = class sitnlSrv extends cds.ApplicationService {
    init() {
        this.on('purgeRegistrations', async (req) => {
            if (req.data.confirmation !== 'DELETE') {
                return req.error(400, 'Type DELETE to remove the registrations.');
            }
            const { Registrations, RegistrationSessions, Answers, Events } = cds.entities('sitnl');
            const ev = await SELECT.one.from(Events).columns('ID').where({ code: req.data.event });
            if (!ev) return req.error(404, 'Unknown event code.');
            const regs = SELECT.from(Registrations).columns('ID').where({ event_ID: ev.ID });
            await DELETE.from(Answers).where({ registration_ID: { in: regs } });
            await DELETE.from(RegistrationSessions).where({ registration_ID: { in: regs } });
            const count = await DELETE.from(Registrations).where({ event_ID: ev.ID });
            cds.log('registrations').info(`Registrations purged for ${req.data.event} (${count})`);
            return count;
        });
        const { Questions, Events } = this.entities;

        // Codes are generated: the event code from the title, a question code from
        // the question text. They stay fixed once set.
        this.before(['CREATE', 'UPDATE'], Events, async (req) => {
            const db = cds.entities('sitnl');
            const d = req.data;
            const current = await SELECT.one.from(db.Events).columns('code').where({ ID: d.ID });
            if (!(d.code || current?.code) && d.title) {
                const others = await SELECT.from(db.Events).columns('code').where({ ID: { '!=': d.ID } });
                d.code = unique(slug(d.title), new Set(others.map((e) => e.code)));
            }
            const kids = d.questions || [];
            const existing = await SELECT.from(db.Questions).columns('code').where({ event_ID: d.ID });
            const taken = new Set([...existing.map((q) => q.code), ...kids.map((q) => q.code)].filter(Boolean));
            for (const q of kids) if (!q.code) q.code = unique(slug(q.label), taken);
        });

        // New questions go to the end of the form: nobody has to type a number.
        this.before('NEW', Questions.drafts, async (req) => {
            if (!req.data.event_ID) return;
            const [{ max }] = await SELECT.from(Questions.drafts).columns('max(position) as max').where({ event_ID: req.data.event_ID });
            req.data.position = (max || 0) + 10;
        });

        // Move a question up or down: renumber the questions of the event, swapping
        // the neighbours. Works on the draft while editing and on the active data.
        const move = (step) => async (req) => {
            const key = req.params.at(-1);
            const ID = typeof key === 'object' ? key.ID : key;
            const entity = req.target;
            const me = await SELECT.one.from(entity).columns('ID', 'event_ID').where({ ID });
            const rows = await SELECT.from(entity).columns('ID').where({ event_ID: me.event_ID }).orderBy('position', 'ID');
            const i = rows.findIndex((r) => r.ID === ID);
            const j = i + step;
            if (j < 0 || j >= rows.length) return;
            [rows[i], rows[j]] = [rows[j], rows[i]];
            for (const [n, r] of rows.entries()) await UPDATE(entity).set({ position: (n + 1) * 10 }).where({ ID: r.ID });
        };
        this.on('moveUp', [Questions, Questions.drafts], move(-1));
        this.on('moveDown', [Questions, Questions.drafts], move(1));

        this.on('copyQuestions', async (req) => {
            const { Events, Questions } = cds.entities('sitnl');
            const to = await SELECT.one.from(Events).columns('ID').where({ code: req.data.target });
            if (!to) return req.error(404, 'Unknown target event.');
            let source = STANDARD_QUESTIONS;
            if (req.data.source) {
                const from = await SELECT.one.from(Events).columns('ID').where({ code: req.data.source });
                if (!from) return req.error(404, 'Unknown source event.');
                source = await SELECT.from(Questions).where({ event_ID: from.ID });
            }
            const have = new Set((await SELECT.from(Questions).columns('code').where({ event_ID: to.ID })).map((q) => q.code));
            const rows = source.filter((q) => !have.has(q.code)).map((q) => ({
                event_ID: to.ID, position: q.position, code: q.code, label: q.label, help: q.help || null,
                type: q.type, options: q.options || null, required: !!q.required, sensitive: !!q.sensitive,
                showIfCode: q.showIfCode || null, showIfValue: q.showIfValue || null
            }));
            if (rows.length) await INSERT.into(Questions).entries(rows);
            return rows.length;
        });

        this.on('exportRegistrations', async (req) => {
            const { Events, Questions, Registrations, Sessions, RegistrationSessions, Answers } = cds.entities('sitnl');
            const ev = await SELECT.one.from(Events).columns('ID', 'title').where({ code: req.data.event });
            if (!ev) return req.error(404, 'Unknown event code.');
            const questions = await SELECT.from(Questions).where({ event_ID: ev.ID }).orderBy('position');
            const regs = await SELECT.from(Registrations).where({ event_ID: ev.ID }).orderBy('createdAt');
            const ids = regs.map((r) => r.ID);
            const answers = ids.length ? await SELECT.from(Answers).where({ registration_ID: { in: ids } }) : [];
            const chosen = ids.length ? await SELECT.from(RegistrationSessions).where({ registration_ID: { in: ids } }) : [];
            const sessions = await SELECT.from(Sessions).columns('ID', 'title').where({ event_ID: ev.ID });
            const title = Object.fromEntries(sessions.map((s) => [s.ID, s.title]));

            // One column per question, also for questions that were removed later
            const columns = new Map(questions.map((q) => [q.code, q.label + (q.sensitive ? ' (sensitive)' : '')]));
            for (const a of answers) if (!columns.has(a.code)) columns.set(a.code, a.label + (a.sensitive ? ' (sensitive)' : ''));
            const byReg = new Map();
            for (const a of answers) (byReg.get(a.registration_ID) || byReg.set(a.registration_ID, {}).get(a.registration_ID))[a.code] = a.value;
            const picks = new Map();
            for (const c of chosen) (picks.get(c.registration_ID) || picks.set(c.registration_ID, []).get(c.registration_ID)).push(title[c.session_ID] || '');

            const head = ['Registered on', 'Name', 'Email', 'Sessions', ...columns.values()];
            const lines = [head.map(csvCell).join(';')];
            for (const r of regs) {
                const a = byReg.get(r.ID) || {};
                lines.push([r.createdAt, r.name, r.email, (picks.get(r.ID) || []).join('; '), ...[...columns.keys()].map((c) => a[c] ?? '')].map(csvCell).join(';'));
            }
            cds.log('registrations').info(`Registrations exported for ${req.data.event} (${regs.length})`);
            return Readable.from(Buffer.from('\ufeff' + lines.join('\r\n') + '\r\n', 'utf8'));
        });

        return super.init();
    }
};
