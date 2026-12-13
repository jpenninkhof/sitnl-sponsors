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
        answers             : many {
            question : String(40);   // code of the question
            value    : String(2000); // several choices separated by a line break
        },
        consent             : Boolean
    ) returns {
        status : String;
    };
}
