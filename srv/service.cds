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
        projection on my.Sponsors
        {
            *,
            events : redirected to EventSponsors
        };

    entity EventSponsors as
        projection on my.EventSponsors;

    // The same links as EventSponsors, seen from the event (a draft child can have only one parent)
    entity SponsorLinks as
        projection on my.EventSponsors;

    @odata.draft.enabled
    entity Events as
        projection on my.Events
        {
            *,
            sponsors : redirected to SponsorLinks
        };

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

    @readonly
    entity Answers as
        projection on my.Answers {
            *,
            // Order of the question on the form, so answers show in that order
            question.position as position : Integer
        };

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
     * All registrations of one event as a table (JSON text with the column
     * headings and the rows): one row per visitor, one column per question. The
     * Registrations app turns it into an Excel file.
     */
    action exportRegistrations(
        event : String(40) @title : 'Event'
    ) returns { filename : String; table : LargeString; };

    /**
     * Deletes the registrations of one event, e.g. after the event. Requires
     * typing DELETE. Other events are left alone.
     */
    action purgeRegistrations(
        event        : String(40) @title : 'Event',
        confirmation : String(20) @title : 'Type DELETE to confirm'
    ) returns Integer;
}
