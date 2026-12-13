const cds = require('@sap/cds');
const LOG = cds.log('registrations');

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const LIMITS = { name: 100, email: 254 };
const { check } = require('./lib/questions');

// Same answer for new and repeated registrations, so the endpoint cannot be
// used to find out whether someone else has registered.
const RECEIVED = { status: 'received' };

const clean = (value) => (typeof value === 'string' ? value.trim() : '');

module.exports = class RegistrationService extends cds.ApplicationService {
    init() {
        this.on('register', async (req) => {
            const d = req.data;
            const name = clean(d.name);
            const email = clean(d.email).toLowerCase();

            if (d.consent !== true) return req.reject(400, 'Consent is required.');
            if (!name) return req.reject(400, 'Name is required.');
            if (!EMAIL.test(email)) return req.reject(400, 'A valid email address is required.');
            for (const [field, max] of Object.entries(LIMITS)) {
                const value = { name, email }[field];
                if (value.length > max) return req.reject(400, `${field} is too long (max ${max}).`);
            }

            const { Registrations, Events } = cds.entities('sitnl');
            const { Questions } = cds.entities('sitnl');

            // Unknown or closed event: same neutral answer, nothing to learn from it.
            const ev = await SELECT.one.from(Events).columns('ID', 'open').where({ code: clean(d.event) });
            if (!ev || !ev.open) {
                LOG.info('Registration for unknown or closed event ignored');
                return req.reject(404, 'Registration is not open for this event.');
            }

            const questions = await SELECT.from(Questions).where({ event_ID: ev.ID });
            const checked = check(questions, d.answers);
            if (checked.error) return req.reject(400, checked.error);

            const existing = await SELECT.one.from(Registrations).columns('ID')
                .where({ email, event_ID: ev.ID });
            if (existing) {
                LOG.info('Duplicate registration ignored');
                return RECEIVED;
            }

            try {
                await INSERT.into(Registrations).entries({
                    event_ID: ev.ID,
                    name,
                    email,
                    consentAt: new Date().toISOString(),
                    answers: checked.answers.map((a) => ({ question_ID: a.question, code: a.code, label: a.label, sensitive: a.sensitive, value: a.value }))
                });
            } catch (err) {
                // Unique constraint hit by a parallel submit: treat as duplicate.
                if (/unique/i.test(err.message) || err.code === 301) {
                    LOG.info('Duplicate registration ignored');
                    return RECEIVED;
                }
                throw err;
            }
            // Log the event, never the content (personal data).
            LOG.info('Registration received');
            return RECEIVED;
        });
        return super.init();
    }
};
