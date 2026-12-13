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
    // Generated from the title when the event is saved first (e.g. sitnl-2027);
    // used in the registration link on sitnl.nl
    code : String(40);
    title : String(100)
        @mandatory;
    eventDate : Date;
    open : Boolean default false;
    sessions : Composition of many Sessions on sessions.event = $self;
    questions : Composition of many Questions on questions.event = $self;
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

type QuestionType : String(20) enum {
    text;        // one line
    longtext;    // several lines
    yesno;       // checkbox, answer is yes or no
    choice;      // one of the options
    multichoice; // any of the options
};

/** The kinds of question an organizer can pick (reference data, see db/data). */
entity QuestionTypes
{
    key code : String(20);
    name : String(60);
    description : String(200);
}

/**
 * A question on the registration form of one event. Fully defined by the
 * organizers per event; copy them from an earlier event as a starting point.
 */
entity Questions : cuid
{
    event : Association to Events
        @mandatory;
    // Order on the form, set by moving questions up and down; a question can
    // only depend on an earlier one
    position : Integer default 10;
    // Generated from the question text when it is saved first; stays the same
    // when the text changes. Used by the form and the export.
    code : String(40);
    label : String(200)
        @mandatory;
    help : String(500);
    type : QuestionType default 'text'
        @mandatory;
    // choice / multichoice: the options, separated by a semicolon
    options : String(1000);
    // For yes/no this means: must be ticked
    required : Boolean default false;
    // May reveal health or religion (GDPR art. 9), shown with a notice on the form
    sensitive : Boolean default false;
    // Only ask when the answer to this question matches. Value empty: any
    // answer other than empty or no. Value set: that answer (or option).
    showIfCode : String(40);
    showIfValue : String(200);
}

annotate Questions with @assert.unique :
{
    perEvent : [ event, code ],
};

/**
 * What a visitor answered. The question text is copied, so the answer stays
 * readable when the question is changed or removed later.
 */
@PersonalData.EntitySemantics : 'Other'
entity Answers : cuid
{
    registration : Association to Registrations;
    question : Association to Questions;
    code : String(40);
    label : String(200);
    sensitive : Boolean default false;
    // Several choices are separated by a semicolon
    value : String(2000)
        @PersonalData.IsPotentiallyPersonal;
}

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
    consentAt : Timestamp
        @mandatory;
    sessions : Composition of many RegistrationSessions on sessions.registration = $self;
    answers : Composition of many Answers on answers.registration = $self;
}

annotate Registrations with @assert.unique :
{
    // One registration per person per event
    perEvent : [ email, event ],
};
