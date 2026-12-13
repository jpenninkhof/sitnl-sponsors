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
    code      @title : 'Code' @Common.QuickInfo : 'Proposed from the title, you can change it. It is the part after ?event= in the registration link, so do not change it after you shared the link.';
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
        { $Type : 'UI.DataFieldForAnnotation', Target : '@UI.FieldGroup#Move', Label : 'Order' },
        { $Type : 'UI.DataField', Value : label },
        { $Type : 'UI.DataField', Value : type },
        { $Type : 'UI.DataField', Value : options },
        { $Type : 'UI.DataField', Value : required },
        { $Type : 'UI.DataField', Value : sensitive },
        { $Type : 'UI.DataField', Value : help },
        { $Type : 'UI.DataField', Value : showIfCode },
        { $Type : 'UI.DataField', Value : showIfValue },
    ],
);

annotate service.Questions with @(
    // Both buttons in one column
    UI.FieldGroup #Move : { Data : [
        { $Type : 'UI.DataFieldForAction', Action : 'sitnlSrv.moveUp', Label : 'Up', IconUrl : 'sap-icon://navigation-up-arrow' },
        { $Type : 'UI.DataFieldForAction', Action : 'sitnlSrv.moveDown', Label : 'Down', IconUrl : 'sap-icon://navigation-down-arrow' },
    ] },
);

annotate service.Questions with {
    ID          @UI.Hidden;
    event       @UI.Hidden;
    position    @UI.Hidden;
    code        @UI.Hidden;
    label       @title : 'Question';
    help        @title : 'Help text';
    type        @title : 'Type'
                @Common.ValueListWithFixedValues : true
                @Common.ValueList : {
                    CollectionPath : 'QuestionTypes',
                    Parameters     : [
                        { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : type, ValueListProperty : 'code' },
                        { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'name' },
                        { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'description' },
                    ],
                };
    options     @title : 'Options (separate with ;)'
                @Common.QuickInfo : 'Only for single choice (pick one) and multiple choice (pick several). Separate the options with a semicolon, for example: Lunch (12:00); Dinner (17:30)'
                // Only open for the two choice types
                @Common.FieldControl : { $edmJson : { $If : [
                    { $Or : [ { $Eq : [ { $Path : 'type' }, 'choice' ] }, { $Eq : [ { $Path : 'type' }, 'multichoice' ] } ] },
                    7, 1
                ] } };
    required    @title : 'Required'
                @Common.QuickInfo : 'For yes/no: must be ticked';
    sensitive   @title : 'Sensitive'
                @Common.QuickInfo : 'Can reveal health or religion. The form shows a notice.';
    showIfCode  @title : 'Only ask if question'
                @Common.QuickInfo : 'Pick an earlier question (saved before). Leave empty to always ask.'
                @Common.ValueList : {
                    CollectionPath : 'Questions',
                    Parameters     : [
                        { $Type : 'Common.ValueListParameterIn', LocalDataProperty : event_ID, ValueListProperty : 'event_ID' },
                        { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : showIfCode, ValueListProperty : 'code' },
                        { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'label' },
                    ],
                };
    showIfValue @title : 'has the answer'
                @Common.QuickInfo : 'Leave empty to ask whenever that question has any answer other than no';
};

annotate service.copyQuestions with (
    target @Common.ValueList : {
        CollectionPath : 'Events',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : target, ValueListProperty : 'code' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
        ],
    },
    source @Common.ValueList : {
        CollectionPath : 'Events',
        Parameters     : [
            { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : source, ValueListProperty : 'code' },
            { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title' },
        ],
    }
);

// Proposing the code: refresh it when the title changes
annotate service.Events with @Common.SideEffects #title : {
    SourceProperties : [ title ],
    TargetProperties : [ 'code' ],
};
