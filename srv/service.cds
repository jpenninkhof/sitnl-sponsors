using { sitnl as my } from '../db/schema.cds';

/**
 * Admin service behind the sitNL launchpad. Only for users with the
 * Organizer role collection.
 */
@path : '/odata'
@requires : 'Organizer'
@impl : './service.js'
service sitnlSrv
{
    @odata.draft.enabled
    entity Sponsors as
        projection on my.Sponsors;

    // Registrations come in through RegistrationService only. Organizers
    // can read them and delete individual entries (e.g. on request).
    @Capabilities : {
        InsertRestrictions.Insertable : false,
        UpdateRestrictions.Updatable : false,
        DeleteRestrictions.Deletable : true
    }
    @restrict : [ { grant : [ 'READ', 'DELETE' ], to : 'Organizer' } ]
    entity Registrations as
        projection on my.Registrations;

    /** Deletes all registrations, e.g. after the event. Requires typing DELETE. */
    action purgeRegistrations(confirmation : String(20) @title : 'Type DELETE to confirm') returns Integer;
}
