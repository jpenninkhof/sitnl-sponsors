using sitnlSrv as service from '../../srv/service';

annotate service.Registrations with @(
    UI.HeaderInfo : {
        TypeName       : 'Registration',
        TypeNamePlural : 'Registrations',
        Title          : { Value : name },
        Description    : { Value : email },
    },
    UI.SelectionFields : [ event_ID, lunch, dinner, shareStory, createdAt ],
    UI.PresentationVariant : {
        SortOrder      : [ { Property : createdAt, Descending : true } ],
        Visualizations : [ '@UI.LineItem' ],
    },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : event_ID },
        { $Type : 'UI.DataField', Value : name },
        { $Type : 'UI.DataField', Value : email },
        { $Type : 'UI.DataField', Value : lunch },
        { $Type : 'UI.DataField', Value : dinner },
        { $Type : 'UI.DataField', Value : dietaryRequirements },
        { $Type : 'UI.DataField', Value : shareStory },
        { $Type : 'UI.DataField', Value : questions },
        { $Type : 'UI.DataField', Value : createdAt, Label : 'Registered on' },
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'sitnlSrv.EntityContainer/purgeRegistrations',
            Label  : 'Delete registrations of an event',
        },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'Visitor', Label : 'Visitor', Target : '@UI.FieldGroup#Visitor' },
        { $Type : 'UI.ReferenceFacet', ID : 'Sessions', Label : 'Chosen sessions', Target : 'sessions/@UI.LineItem' },
        { $Type : 'UI.ReferenceFacet', ID : 'Attendance', Label : 'Attendance', Target : '@UI.FieldGroup#Attendance' },
        { $Type : 'UI.ReferenceFacet', ID : 'Admin', Label : 'Administration', Target : '@UI.FieldGroup#Admin' },
    ],
    UI.FieldGroup #Visitor : { Data : [
        { Value : event_ID },
        { Value : name },
        { Value : email },
        { Value : shareStory },
        { Value : questions },
    ] },
    UI.FieldGroup #Attendance : { Data : [
        { Value : lunch },
        { Value : dinner },
        { Value : dietaryRequirements },
    ] },
    UI.FieldGroup #Admin : { Data : [
        { Value : createdAt, Label : 'Registered on' },
        { Value : consentAt },
    ] },
);

annotate service.Registrations with {
    ID                  @UI.Hidden;
    name                @title : 'Name';
    email               @title : 'Email';
    lunch               @title : 'Lunch (12:00)';
    dinner              @title : 'Dinner (17:30)';
    dietaryRequirements @title : 'Dietary requirements';
    shareStory          @title : 'Wants to share a story';
    questions           @title : 'Questions'  @UI.MultiLineText;
    consentAt           @title : 'Privacy consent given on';
};

annotate service.Registrations with {
    event @title : 'Event'
        @Common.Text : { $value : event.title, ![@UI.TextArrangement] : #TextOnly }
        @Common.ValueList : {
            CollectionPath : 'Events',
            Parameters     : [
                { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : event_ID, ValueListProperty : 'ID' },
                { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
            ],
        };
};

annotate service.RegistrationSessions with @(
    UI.LineItem : [ { $Type : 'UI.DataField', Value : session_ID, Label : 'Session' } ],
);
annotate service.RegistrationSessions with {
    ID           @UI.Hidden;
    registration @UI.Hidden;
    session      @title : 'Session'
        @Common.Text : { $value : session.title, ![@UI.TextArrangement] : #TextOnly };
};
