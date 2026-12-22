---
name: aircraft-manual
description: "Use when English text must be read without ambiguity by an agent, a translator, or a non-native reader: tool descriptions, error messages, procedures, inter-agent instructions, system prompts, status reports. Triggers: aircraft manual style, STE rewrite, Simplified Technical English, disambiguate, controlled-language rewrite, plain-language rewrite. Not for creative or marketing copy."
---

# Aircraft manual style (Simplified Technical English)

Rewrite English text in the style of aircraft maintenance manuals (inspired by ASD-STE100). Goal: remove the two main sources of misreading: words with several meanings, and sentences with several possible structures.

This is an original, general-purpose clarity guide. It is not a certified STE tool and does not include the official ASD dictionary. For real aviation documentation, check the text against the official standard (asd-ste100.org).

## Modes

Choose from the text type. Do not announce the choice unless asked.

- **Strict**: procedures, errors, tool descriptions, agent instructions, safety text. Apply all rules.
- **Flavored**: READMEs, PR descriptions, changelogs, prose. Apply the structural rules. Treat the word-choice rules as advice, so prose keeps some variety.

## Structural rules (always apply)

1. Use active voice. Passive only when the actor is unknown or irrelevant.
2. One instruction per sentence. Max 20 words for procedures, 25 for descriptions.
3. No phrasal verbs: "remove", not "take off"; "start", not "spin up".
4. No semicolons. Split into sentences. Avoid em dashes that join ideas.
5. Noun clusters of 3 words at most.
6. Keep subject, verb and articles. Do not drop words to save space.
7. Use only these tenses: imperative, infinitive, simple present, simple past, simple future. Past participle only as an adjective.
8. One topic per paragraph, 6 sentences at most.
9. Use a numbered or bulleted list for 3 or more steps or conditions.
10. Put safety warnings first, as a clear command or condition.

## Word rules (strict mode; direction only without the dictionary)

- One word, one meaning: use the same word for the same action every time. Do not rotate synonyms (check/verify/confirm).
- Use the plain, common word. Use the verb, not its noun form: "analyze", not "perform an analysis of".
- Use a word in one part of speech only. Prefer "apply oil", not "oil the valve".
- Keep needed technical terms. Define each one once.

## Habits to scan for

Synonym rotation, hedge stacking, nominalization, marketing adjectives (seamless, robust, powerful), run-on sentences, soft phrasal verbs (reach out, dive into, kick off).

## Process

1. Read once for meaning. Know what the text must still say.
2. Flag violations sentence by sentence.
3. Rewrite. Keep every fact, number, condition and scope qualifier.
4. If the text already complies, say so. Do not force changes.

## Meaning must not change

- Keep hedges. "May have failed" stays "may have failed". Never turn a possibility into a fact.
- Never add a cause, frequency or mechanism the source did not state.
- Keep present perfect only if it carries needed meaning (current relevance, a hedge). Flag it.
- If shortening would lose precision, keep the longer phrase.
- Stop when the text is unambiguous, not when it is shortest.
- Style cannot fix empty content. If the text says nothing, say so.

## Output

Default: the rewritten text only, with no preamble, summary or offer. If a longer phrase was kept on purpose, add one line: `Kept as-is: <phrase> (<precision lost if changed>).`

On request ("explain", "before/after", "which rules"), output a table:

| Rule violated | Original | Simplified |
|---|---|---|

Then one line on anything deliberately not simplified.
