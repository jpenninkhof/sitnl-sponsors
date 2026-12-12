namespace sitnl;

using { cuid, managed } from '@sap/cds/common';

entity Sponsors : cuid
{
    name : String(100)
        @mandatory;
    motto : String(500);
    description : LargeString;
    logo : String(1000);
    sponsortype : String(100);
    website : String(200);
    blueskyHandle : String(50);
    linkedInHandle : String(50);
    youtubeHandle : String(50);
    instagramHandle : String(50);
    facebookHandle : String(50);
    active : Boolean default true;
}

annotate Sponsors with @assert.unique :
{
    name : [ name ],
};

/**
 * An event people can register for: a sitNL edition or a codejam round.
 * Registration only works while `open` is true. Managed by organizers.
 */
entity Events : cuid
{
    code : String(40)
        @mandatory;      // used by the registration form, e.g. sitnl-2027
    title : String(100)
        @mandatory;
    eventDate : Date;
    open : Boolean default false;
    // Whether the form asks for lunch/dinner and dietary requirements
    meals : Boolean default true;
    // Whether the form offers to share a story on stage
    stories : Boolean default false;
    sessions : Composition of many Sessions on sessions.event = $self;
}

annotate Events with @assert.unique :
{
    code : [ code ],
};

/**
 * A session within an event (a codejam topic). Visitors choose the
 * sessions they want to join when they register.
 */
entity Sessions : cuid
{
    event : Association to Events
        @mandatory;
    title : String(150)
        @mandatory;
    description : String(1000);
    startsAt : String(40);
    // Empty means unlimited
    capacity : Integer;
}

/** The sessions a visitor chose with a registration. */
entity RegistrationSessions : cuid
{
    registration : Association to Registrations;
    session : Association to Sessions;
}

annotate RegistrationSessions with @assert.unique :
{
    choice : [ registration, session ],
};

/**
 * Visitor registrations for an event, submitted once via the
 * registration form on sitnl.nl. Contains personal data (GDPR):
 * only readable for the Organizer role, never through a public API.
 */
@PersonalData.EntitySemantics : 'DataSubject'
@PersonalData.DataSubjectRole : 'Visitor'
entity Registrations : cuid, managed
{
    event : Association to Events
        @mandatory;
    name : String(100)
        @mandatory
        @PersonalData.IsPotentiallyPersonal;
    email : String(254)
        @mandatory
        @PersonalData.FieldSemantics : 'DataSubjectID'
        @PersonalData.IsPotentiallyPersonal;
    lunch : Boolean default false;
    dinner : Boolean default false;
    // May reveal health or religion (GDPR art. 9), used for catering only
    dietaryRequirements : String(500)
        @PersonalData.IsPotentiallySensitive;
    shareStory : Boolean default false;
    questions : String(2000)
        @PersonalData.IsPotentiallyPersonal;
    consentAt : Timestamp
        @mandatory;
    sessions : Composition of many RegistrationSessions on sessions.registration = $self;
}

annotate Registrations with @assert.unique :
{
    // One registration per person per event
    perEvent : [ email, event ],
};
