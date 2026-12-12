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
 * Visitor registrations for the event, submitted once via the
 * registration form on sitnl.nl. Contains personal data (GDPR):
 * only readable for the Organizer role, never through a public API.
 */
@PersonalData.EntitySemantics : 'DataSubject'
@PersonalData.DataSubjectRole : 'Visitor'
entity Registrations : cuid, managed
{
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
}

annotate Registrations with @assert.unique :
{
    email : [ email ],
};
