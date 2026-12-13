using { sitnl as my } from '../db/schema.cds';

@path : '/api'
@protocol : 'rest'
@impl : './api.js'
service sitnlApi
{
    annotate sponsors
    {
        name
            @cds.api.ignore : ifnull;
    }

    annotate sponsors with @restrict :
    [
        { grant : [ 'READ' ], to : [ 'any' ] }
    ];

    @readonly
    entity sponsors as
        projection on my.Sponsors
        {
            *
        }
        excluding
        {
            active
        }
        where active = true;

    // Open events with their sessions, for the registration form on sitnl.nl.
    // No registrations or counts: only whether a session is full.
    @readonly
    @restrict : [ { grant : [ 'READ' ], to : [ 'any' ] } ]
    entity events as
        projection on my.Events
        {
            ID, code, title, eventDate
        }
        where open = true;

    @readonly
    @restrict : [ { grant : [ 'READ' ], to : [ 'any' ] } ]
    entity questions as
        projection on my.Questions
        {
            ID, event.ID as event_ID, position, code, label, help, type, options,
            required, sensitive, showIfCode, showIfValue
        }
        where event.open = true;

    @readonly
    @restrict : [ { grant : [ 'READ' ], to : [ 'any' ] } ]
    entity sessions as
        projection on my.Sessions
        {
            ID, title, description, startsAt, event.ID as event_ID,
            false as full : Boolean
        }
        where event.open = true;
}

annotate sitnlApi with @requires :
[
    'any'
];
