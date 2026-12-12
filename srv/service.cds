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

    @odata.draft.enabled
    entity Events as
        projection on my.Events;

    entity Sessions as
        projection on my.Sessions;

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

    entity RegistrationSessions as
        projection on my.RegistrationSessions;

    /**
     * Deletes the registrations of one event, e.g. after the event. Requires
     * typing DELETE. Other events are left alone.
     */
    action purgeRegistrations(
        event        : String(40) @title : 'Event code',
        confirmation : String(20) @title : 'Type DELETE to confirm'
    ) returns Integer;
}
