// Rules for the per-event registration questions. Shared by the registration
// service (validation) and documented for the form on sitnl.nl, which applies
// the same "show if" rule in the browser.

const MAX_LENGTH = { text: 500, longtext: 2000, yesno: 3, choice: 200, multichoice: 2000 };

// Options are separated by a semicolon
const optionsOf = (q) => (q.options || '').split(';').map((o) => o.trim()).filter(Boolean);

// A question is shown when it has no condition, or when the answer to the
// question it depends on matches. Without a value any answer other than
// empty or "no" matches. The parent must come earlier in the form.
function isVisible(q, answers) {
    if (!q.showIfCode) return true;
    const given = answers[q.showIfCode];
    if (given == null) return false;
    const parts = String(given).split('\n').map((v) => v.trim()).filter(Boolean);
    if (!q.showIfValue) return parts.some((v) => v !== 'no');
    return parts.includes(q.showIfValue);
}

/**
 * Checks the raw answers against the questions of an event.
 * Returns { error } or { answers: [{ question, code, label, sensitive, value }] }.
 * Unknown questions are ignored; answers to hidden questions are dropped.
 */
function check(questions, raw) {
    const byCode = new Map();
    for (const a of Array.isArray(raw) ? raw : []) {
        if (a && typeof a.question === 'string' && typeof a.value === 'string') byCode.set(a.question, a.value.trim());
    }
    const result = [];
    const accepted = {};
    for (const q of [...questions].sort((a, b) => (a.position ?? 0) - (b.position ?? 0))) {
        if (!isVisible(q, accepted)) continue;
        let value = byCode.get(q.code) ?? '';
        if (q.type === 'yesno') value = value === 'yes' ? 'yes' : 'no';
        if (value.length > MAX_LENGTH[q.type]) return { error: `The answer to "${q.label}" is too long.` };
        if (q.type === 'choice' && value && !optionsOf(q).includes(value)) return { error: `Please pick one of the options for "${q.label}".` };
        if (q.type === 'multichoice' && value) {
            const picked = value.split('\n').map((v) => v.trim()).filter(Boolean);
            const allowed = optionsOf(q);
            if (!picked.every((v) => allowed.includes(v))) return { error: `Please pick from the options for "${q.label}".` };
            value = [...new Set(picked)].join('\n');
        }
        const missing = q.type === 'yesno' ? value !== 'yes' : !value;
        if (q.required && missing) return { error: `Please answer: ${q.label}` };
        accepted[q.code] = value;
        // An unanswered optional question is not stored; yes/no always is.
        if (value) result.push({ question: q.ID, code: q.code, label: q.label, sensitive: !!q.sensitive, value: value.split('\n').join('; ') });
    }
    return { answers: result };
}

module.exports = { check, isVisible, optionsOf };
