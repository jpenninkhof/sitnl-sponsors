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

    entity Questions as
        projection on my.Questions
        actions {
            // Change the order on the form by moving a question up or down
            @Common.SideEffects : { TargetEntities : [ '_it/event/questions' ] }
            action moveUp();
            @Common.SideEffects : { TargetEntities : [ '_it/event/questions' ] }
            action moveDown();
        };

    @readonly
    entity QuestionTypes as
        projection on my.QuestionTypes;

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

    @readonly
    entity Answers as
        projection on my.Answers;

    @Core.MediaType : 'text/csv'
    @Core.ContentDisposition.Filename : 'registrations.csv'
    @Core.ContentDisposition.Type : 'attachment'
    type csv : LargeBinary;

    /**
     * Adds questions to an event, copied from another event. Leave the source
     * empty to add the standard set (lunch, dinner, dietary requirements, story, questions).
     * Questions with a code that already exists on the target are skipped.
     */
    action copyQuestions(
        target : String(40) @title : 'Add questions to event',
        source : String(40) @title : 'Copy from event (empty = standard set)'
    ) returns Integer;

    /**
     * All registrations of one event as CSV (opens in Excel): one row per
     * visitor, one column per question, plus the chosen sessions.
     */
    action exportRegistrations(
        event : String(40) @title : 'Event'
    ) returns csv;

    /**
     * Deletes the registrations of one event, e.g. after the event. Requires
     * typing DELETE. Other events are left alone.
     */
    action purgeRegistrations(
        event        : String(40) @title : 'Event',
        confirmation : String(20) @title : 'Type DELETE to confirm'
    ) returns Integer;
}
