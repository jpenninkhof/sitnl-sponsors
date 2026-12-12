const cds = require('@sap/cds');
const LOG = cds.log('registrations');

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const LIMITS = { name: 100, email: 254, dietaryRequirements: 500, questions: 2000 };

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
            const dietaryRequirements = clean(d.dietaryRequirements);
            const questions = clean(d.questions);

            if (d.consent !== true) return req.reject(400, 'Consent is required.');
            if (!name) return req.reject(400, 'Name is required.');
            if (!EMAIL.test(email)) return req.reject(400, 'A valid email address is required.');
            for (const [field, max] of Object.entries(LIMITS)) {
                const value = { name, email, dietaryRequirements, questions }[field];
                if (value.length > max) return req.reject(400, `${field} is too long (max ${max}).`);
            }

            const { Registrations } = cds.entities('sitnl');
            const existing = await SELECT.one.from(Registrations).columns('ID').where({ email });
            if (existing) {
                LOG.info('Duplicate registration ignored');
                return RECEIVED;
            }

            try {
                await INSERT.into(Registrations).entries({
                    name,
                    email,
                    lunch: d.lunch === true,
                    dinner: d.dinner === true,
                    dietaryRequirements: dietaryRequirements || null,
                    shareStory: d.shareStory === true,
                    questions: questions || null,
                    consentAt: new Date().toISOString()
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
