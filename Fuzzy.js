.pragma library

// Subsequence matching with scoring, in the spirit of fzf (not the same algorithm)

// True if position i starts a word: "Visual Studio", "obs-studio", "FreeTube"
function boundary(text, i) {
    if (i === 0)
        return true
    const prev = text[i - 1]
    if (" -_./".indexOf(prev) >= 0)
        return true
    return prev === prev.toLowerCase() && text[i] !== text[i].toLowerCase()
}

// Best score over all alignments of `query` (lower case) in `text`,
// or null if its characters don't all appear in order
function score(query, text) {
    const lower = text.toLowerCase()
    const n = lower.length
    const gap = 1
    let prev = null

    for (let i = 0; i < query.length; ++i) {
        const row = new Array(n).fill(-Infinity)
        let best = -Infinity   // max of prev[k] + gap * k, for k <= j - 2
        for (let j = 0; j < n; ++j) {
            if (prev && j >= 2)
                best = Math.max(best, prev[j - 2] + gap * (j - 2))
            if (lower[j] !== query[i])
                continue
            const bonus = 16 + (boundary(text, j) ? 10 : 0)
            if (!prev) {
                row[j] = bonus - Math.min(j, 10)   // earlier is better
                continue
            }
            const skipped = best - gap * (j - 1)
            const adjacent = j > 0 ? prev[j - 1] + 12 : -Infinity
            row[j] = bonus + Math.max(skipped, adjacent)
        }
        prev = row
    }

    const result = prev ? Math.max(...prev) : 0
    return result === -Infinity ? null : result
}

// Every space-separated word must match some field: [{ text, weight }]
function match(query, fields) {
    let total = 0
    for (const word of query.toLowerCase().split(/\s+/).filter(w => w)) {
        let best = null
        for (const field of fields) {
            const s = score(word, field.text)
            if (s !== null && (best === null || s * field.weight > best))
                best = s * field.weight
        }
        if (best === null)
            return null
        total += best
    }
    return total
}
