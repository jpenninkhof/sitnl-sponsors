const cds = require('@sap/cds');

module.exports = class sitnlSrv extends cds.ApplicationService {
    init() {
        this.on('purgeRegistrations', async (req) => {
            if (req.data.confirmation !== 'DELETE') {
                return req.error(400, 'Type DELETE to remove the registrations.');
            }
            const { Registrations, RegistrationSessions, Events } = cds.entities('sitnl');
            const ev = await SELECT.one.from(Events).columns('ID').where({ code: req.data.event });
            if (!ev) return req.error(404, 'Unknown event code.');
            const regs = SELECT.from(Registrations).columns('ID').where({ event_ID: ev.ID });
            await DELETE.from(RegistrationSessions).where({ registration_ID: { in: regs } });
            const count = await DELETE.from(Registrations).where({ event_ID: ev.ID });
            cds.log('registrations').info(`Registrations purged for ${req.data.event} (${count})`);
            return count;
        });
        return super.init();
    }
};
