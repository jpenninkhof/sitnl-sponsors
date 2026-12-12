const cds = require('@sap/cds');

module.exports = class sitnlSrv extends cds.ApplicationService {
    init() {
        this.on('purgeRegistrations', async (req) => {
            if (req.data.confirmation !== 'DELETE') {
                return req.error(400, 'Type DELETE to remove all registrations.');
            }
            const { Registrations } = cds.entities('sitnl');
            const count = await DELETE.from(Registrations);
            cds.log('registrations').info(`All registrations purged (${count})`);
            return count;
        });
        return super.init();
    }
};
