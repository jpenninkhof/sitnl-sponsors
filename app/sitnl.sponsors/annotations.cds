using sitnlSrv as service from '../../srv/service';
using from '../annotations';

annotate service.Sponsors with @(
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Value : name,
        },
        {
            $Type : 'UI.DataField',
            Value : motto,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : description,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : logo,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : sponsortype,
        },
        {
            $Type : 'UI.DataField',
            Value : website,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : blueskyHandle,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : linkedInHandle,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : youtubeHandle,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : instagramHandle,
            ![@UI.Hidden],
        },
        {
            $Type : 'UI.DataField',
            Value : facebookHandle,
            ![@UI.Hidden],
        },
    ],
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'Main',
            Label : 'General Information',
            Target : '@UI.FieldGroup#Main',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Details',
            ID : 'Details',
            Target : '@UI.FieldGroup#Details',
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'Events',
            Label : 'Events',
            Target : 'events/@UI.LineItem',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : 'Socials',
            ID : 'Socials',
            Target : '@UI.FieldGroup#Socials',
        },
    ],
    UI.FieldGroup #Socials : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : website,
            },
            {
                $Type : 'UI.DataField',
                Value : facebookHandle,
            },
            {
                $Type : 'UI.DataField',
                Value : linkedInHandle,
            },
            {
                $Type : 'UI.DataField',
                Value : youtubeHandle,
            },
            {
                $Type : 'UI.DataField',
                Value : instagramHandle,
            },
            {
                $Type : 'UI.DataField',
                Value : blueskyHandle,
            },
        ],
    },
    UI.FieldGroup #Main : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : name,
            },
            {
                $Type : 'UI.DataField',
                Value : sponsortype,
            },
        ],
    },
    UI.FieldGroup #Details : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : motto,
            },
            {
                $Type : 'UI.DataField',
                Value : description,
            },
            {
                $Type : 'UI.DataField',
                Value : logo,
            },
        ],
    },
);

annotate service.Sponsors with {
    description @UI.MultiLineText : true
};

annotate service.Sponsors with {
    logo @UI.MultiLineText : true
};


// The events a sponsor is connected to; the sponsor is listed on these events
annotate service.EventSponsors with @(
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : event_ID },
    ],
);
// The same links, seen from an event (Events app)
annotate service.SponsorLinks with @(
    UI.LineItem #sponsors : [
        { $Type : 'UI.DataField', Value : sponsor_ID },
    ],
);
annotate service.SponsorLinks with {
    sponsor @title : 'Sponsor'
        @Common.Text : { $value : sponsor.name, ![@UI.TextArrangement] : #TextOnly }
        @Common.ValueListWithFixedValues : true
        @Common.ValueList : {
            CollectionPath : 'Sponsors',
            Parameters     : [
                { $Type : 'Common.ValueListParameterInOut', LocalDataProperty : sponsor_ID, ValueListProperty : 'ID' },
                { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'name' },
                { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'sponsortype' },
            ],
        };
};
annotate service.SponsorLinks with {
    ID    @UI.Hidden;
    event @UI.Hidden;
};

annotate service.EventSponsors with {
    ID    @UI.Hidden;
    event @title : 'Event'
        @Common.Text : { $value : event.title, ![@UI.TextArrangement] : #TextOnly }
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
