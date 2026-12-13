using sitnlSrv as service from '../../srv/service';

annotate service.Registrations with @(
    UI.HeaderInfo : {
        TypeName       : 'Registration',
        TypeNamePlural : 'Registrations',
        Title          : { Value : name },
        Description    : { Value : email },
    },
    UI.SelectionFields : [ event_ID, createdAt ],
    UI.PresentationVariant : {
        SortOrder      : [ { Property : createdAt, Descending : true } ],
        Visualizations : [ '@UI.LineItem' ],
    },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : event_ID },
        { $Type : 'UI.DataField', Value : name },
        { $Type : 'UI.DataField', Value : email },
        { $Type : 'UI.DataField', Value : createdAt, Label : 'Registered on' },
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'sitnlSrv.EntityContainer/purgeRegistrations',
            Label  : 'Delete registrations of an event',
        },
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'sitnlSrv.EntityContainer/exportRegistrations',
            Label  : 'Download participants (CSV)',
        },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'Visitor', Label : 'Visitor', Target : '@UI.FieldGroup#Visitor' },
        { $Type : 'UI.ReferenceFacet', ID : 'Sessions', Label : 'Chosen sessions', Target : 'sessions/@UI.LineItem' },
        { $Type : 'UI.ReferenceFacet', ID : 'Answers', Label : 'Answers', Target : 'answers/@UI.LineItem' },
        { $Type : 'UI.ReferenceFacet', ID : 'Admin', Label : 'Administration', Target : '@UI.FieldGroup#Admin' },
    ],
    UI.FieldGroup #Visitor : { Data : [
        { Value : event_ID },
        { Value : name },
        { Value : email },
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

annotate service.Answers with @(
    UI.PresentationVariant : { SortOrder : [ { Property : code } ], Visualizations : [ '@UI.LineItem' ] },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : label },
        { $Type : 'UI.DataField', Value : value },
        { $Type : 'UI.DataField', Value : sensitive },
    ],
);
annotate service.Answers with {
    ID           @UI.Hidden;
    registration @UI.Hidden;
    question     @UI.Hidden;
    code         @UI.Hidden;
    label        @title : 'Question';
    value        @title : 'Answer' @UI.MultiLineText;
    sensitive    @title : 'Sensitive';
};

annotate service.exportRegistrations with (
    event @Common.ValueList : {
        CollectionPath : 'Events',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : event, ValueListProperty : 'code' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
        ],
    }
);

annotate service.purgeRegistrations with (
    event @Common.ValueList : {
        CollectionPath : 'Events',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : event, ValueListProperty : 'code' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
        ],
    }
);
