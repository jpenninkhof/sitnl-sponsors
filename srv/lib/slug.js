// Generates short, readable codes from a title or question, e.g.
// "sitNL 2027" -> "sitnl-2027", "Dietary requirements" -> "dietary-requirements".
function slug(text, max = 40) {
    const s = String(text || '')
        .normalize('NFKD').replace(/[\u0300-\u036f]/g, '')
        .toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')
        .slice(0, max).replace(/-+$/g, '');
    return s;
}

// First slug that is not in `taken` yet (adds -2, -3, ...); adds it to `taken`.
function unique(base, taken, max = 40) {
    const root = base || 'item';
    let code = root;
    for (let n = 2; taken.has(code); n++) {
        const suffix = `-${n}`;
        code = root.slice(0, max - suffix.length) + suffix;
    }
    taken.add(code);
    return code;
}

module.exports = { slug, unique };
