using sitnlSrv as service from '../../srv/service';

annotate service.Registrations with @(
    UI.HeaderInfo : {
        TypeName       : 'Registration',
        TypeNamePlural : 'Registrations',
        Title          : { Value : name },
        Description    : { Value : event.title },
    },
    UI.SelectionFields : [ event_ID, createdAt ],
    UI.PresentationVariant : {
        SortOrder      : [ { Property : createdAt, Descending : true } ],
        Visualizations : [ '@UI.LineItem' ],
    },
    UI.LineItem : [
        // Name first and most important: it stays visible when the list is
        // narrow (two-pane view); the other columns pop in below it
        { $Type : 'UI.DataField', Value : name, ![@UI.Importance] : #High },
        { $Type : 'UI.DataField', Value : event_ID, ![@UI.Importance] : #Medium, ![@HTML5.CssDefaults] : { width : '12rem' } },
        { $Type : 'UI.DataField', Value : email, ![@UI.Importance] : #Low },
        { $Type : 'UI.DataField', Value : createdAt, Label : 'Registered on', ![@UI.Importance] : #Low },
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'sitnlSrv.EntityContainer/purgeRegistrations',
            Label  : 'Delete registrations of an event',
        },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'Visitor', Label : 'Visitor', Target : '@UI.FieldGroup#Visitor' },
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
        // Drop-down (not a dialog), newest event first
        @Common.ValueListWithFixedValues : true
        @Common.ValueList : {
            CollectionPath                : 'Events',
            PresentationVariantQualifier  : 'newestFirst',
            Parameters                    : [
                { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : event_ID, ValueListProperty : 'ID' },
                { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
                { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'eventDate' },
            ],
        };
};

annotate service.Events with @UI.PresentationVariant #newestFirst : {
    SortOrder : [ { Property : eventDate, Descending : true } ],
};

// In the Event drop-down: the title is the text, the date an extra column
annotate service.Events with {
    ID        @Common.Text : { $value : title, ![@UI.TextArrangement] : #TextOnly };
};


annotate service.Answers with @(
    UI.PresentationVariant : { SortOrder : [ { Property : position } ], Visualizations : [ '@UI.LineItem' ] },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : label },
        { $Type : 'UI.DataField', Value : value },
    ],
);
annotate service.Answers with {
    ID           @UI.Hidden;
    registration @UI.Hidden;
    question     @UI.Hidden;
    code         @UI.Hidden;
    position     @UI.Hidden;
    label        @title : 'Question';
    value        @title : 'Answer' @UI.MultiLineText;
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
