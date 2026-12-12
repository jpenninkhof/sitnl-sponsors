using sitnlSrv as service from '../../srv/service';

annotate service.Events with @(
    UI.HeaderInfo : {
        TypeName       : 'Event',
        TypeNamePlural : 'Events',
        Title          : { Value : title },
        Description    : { Value : code },
    },
    UI.SelectionFields : [ open, eventDate ],
    UI.PresentationVariant : {
        SortOrder      : [ { Property : eventDate, Descending : true } ],
        Visualizations : [ '@UI.LineItem' ],
    },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : title },
        { $Type : 'UI.DataField', Value : code },
        { $Type : 'UI.DataField', Value : eventDate },
        { $Type : 'UI.DataField', Value : open },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'General', Label : 'General', Target : '@UI.FieldGroup#General' },
        { $Type : 'UI.ReferenceFacet', ID : 'Form', Label : 'Registration form', Target : '@UI.FieldGroup#Form' },
        { $Type : 'UI.ReferenceFacet', ID : 'Sessions', Label : 'Sessions (codejams)', Target : 'sessions/@UI.LineItem' },
    ],
    UI.FieldGroup #General : { Data : [
        { Value : title },
        { Value : code },
        { Value : eventDate },
        { Value : open },
    ] },
    UI.FieldGroup #Form : { Data : [
        { Value : meals },
        { Value : stories },
    ] },
);

annotate service.Events with {
    ID        @UI.Hidden;
    title     @title : 'Title';
    code      @title : 'Code' @Common.QuickInfo : 'Used by the registration form, e.g. sitnl-2027 or codejam-2027-03';
    eventDate @title : 'Date';
    open      @title : 'Registration open';
    meals     @title : 'Ask about lunch, dinner and dietary requirements';
    stories   @title : 'Offer to share a story';
};

annotate service.Sessions with @(
    UI.HeaderInfo : { TypeName : 'Session', TypeNamePlural : 'Sessions', Title : { Value : title } },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : title },
        { $Type : 'UI.DataField', Value : startsAt },
        { $Type : 'UI.DataField', Value : capacity },
        { $Type : 'UI.DataField', Value : description },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'Session', Label : 'Session', Target : '@UI.FieldGroup#Session' },
    ],
    UI.FieldGroup #Session : { Data : [
        { Value : title },
        { Value : startsAt },
        { Value : capacity },
        { Value : description },
    ] },
);

annotate service.Sessions with {
    ID          @UI.Hidden;
    event       @UI.Hidden;
    title       @title : 'Title';
    description @title : 'Description' @UI.MultiLineText;
    startsAt    @title : 'Starts at';
    capacity    @title : 'Capacity' @Common.QuickInfo : 'Leave empty for unlimited';
};
