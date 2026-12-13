// The questions of Twan's registration mail (lunch, dinner, dietary
// requirements, story, questions). Added to an event with the action
// copyQuestions when no source event is given.
module.exports = [
    { position: 10, code: 'lunch', label: 'I’ll join for lunch (12:00)', type: 'yesno' },
    { position: 20, code: 'dinner', label: 'I’ll stay for dinner (17:30)', type: 'yesno' },
    { position: 30, code: 'dietary', label: 'Dietary requirements', help: 'For example vegetarian, halal or a food allergy. Only used for catering.', type: 'text', sensitive: true },
    { position: 40, code: 'story', label: 'I’d like to share a story on stage. We’ll get in touch about the call for papers.', type: 'yesno' },
    { position: 50, code: 'questions', label: 'Questions for us', type: 'longtext' }
];
