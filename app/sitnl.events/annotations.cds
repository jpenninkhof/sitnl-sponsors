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
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'sitnlSrv.EntityContainer/copyQuestions',
            Label  : 'Add questions to an event',
        },
    ],
    UI.Facets : [
        { $Type : 'UI.ReferenceFacet', ID : 'General', Label : 'General', Target : '@UI.FieldGroup#General' },
        { $Type : 'UI.ReferenceFacet', ID : 'Questions', Label : 'Questions on the form', Target : 'questions/@UI.LineItem' },
        { $Type : 'UI.ReferenceFacet', ID : 'Sessions', Label : 'Sessions (codejams)', Target : 'sessions/@UI.LineItem' },
    ],
    UI.FieldGroup #General : { Data : [
        { Value : title },
        { Value : code },
        { Value : eventDate },
        { Value : open },
    ] },
);

annotate service.Events with {
    ID        @UI.Hidden;
    title     @title : 'Title';
    code      @title : 'Code' @Common.QuickInfo : 'Used by the registration form, e.g. sitnl-2027 or codejam-2027-03';
    eventDate @title : 'Date';
    open      @title : 'Registration open';
};

annotate service.Questions with @(
    UI.HeaderInfo : { TypeName : 'Question', TypeNamePlural : 'Questions', Title : { Value : label } },
    UI.PresentationVariant : {
        SortOrder      : [ { Property : position } ],
        Visualizations : [ '@UI.LineItem' ],
    },
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : position },
        { $Type : 'UI.DataField', Value : code },
        { $Type : 'UI.DataField', Value : label },
        { $Type : 'UI.DataField', Value : type },
        { $Type : 'UI.DataField', Value : options },
        { $Type : 'UI.DataField', Value : required },
        { $Type : 'UI.DataField', Value : sensitive },
        { $Type : 'UI.DataField', Value : showIfCode },
        { $Type : 'UI.DataField', Value : showIfValue },
        { $Type : 'UI.DataField', Value : help },
    ],
);

annotate service.Questions with {
    ID          @UI.Hidden;
    event       @UI.Hidden;
    position    @title : 'Order'
                @Common.QuickInfo : 'Order on the form. A question can only depend on an earlier one.';
    code        @title : 'Code'
                @Common.QuickInfo : 'Short key used in the export, e.g. dinner. Do not change it after people registered.';
    label       @title : 'Question';
    help        @title : 'Help text';
    type        @title : 'Type'
                @Common.QuickInfo : 'text, longtext, yesno, choice or multichoice';
    options     @title : 'Options'
                @Common.QuickInfo : 'For choice and multichoice: one option per line';
    required    @title : 'Required'
                @Common.QuickInfo : 'For yes/no: must be ticked';
    sensitive   @title : 'Sensitive'
                @Common.QuickInfo : 'Can reveal health or religion. The form shows a notice.';
    showIfCode  @title : 'Only ask if question (code)';
    showIfValue @title : 'equals (empty: any answer)';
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
