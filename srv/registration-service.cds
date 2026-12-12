/**
 * Write-only endpoint for the registration form on sitnl.nl.
 *
 * Only callable with a client-credentials token that carries the
 * RegistrationWriter authority (used by the Netlify Function). There is
 * deliberately no entity here: registrations cannot be read, listed or
 * changed through this service, not even by the caller that created them.
 */
@path : '/registration'
@protocol : 'rest'
@requires : 'RegistrationWriter'
@impl : './registration-service.js'
service RegistrationService
{
    action register(
        event               : String(40),
        sessions            : many String(36),
        name                : String(100),
        email               : String(254),
        lunch               : Boolean,
        dinner              : Boolean,
        dietaryRequirements : String(500),
        shareStory          : Boolean,
        questions           : String(2000),
        consent             : Boolean
    ) returns {
        status : String;
    };
}
