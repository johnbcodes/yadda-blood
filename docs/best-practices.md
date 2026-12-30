# Best practices

yadda's own [best practices](https://github.com/acuminous/yadda/blob/master/docs/best-practices.md) go into the art of writing features, and nearly all of it applies here. This page has the short version, and what's particular to Blood.

## Writing features

**Use the words of the people who care.** "Then they are told that the wine is sold out" says what should happen. "Then the API returns 404" says how the program does it. The first stays true when the program changes.

**Let each scenario show one thing.** Its title should say what is special about it, so that the titles alone give an overview: "An alternative is offered when a wine has sold out", not "Unavailable wine 1".

**Be concrete.** "Given the Sancerre has sold out" is easier to follow than "Given an unavailable wine". Show the values that matter, and leave out those that don't.

**Look beyond the obvious.** The interesting scenarios are at the edges: limits, mistakes, and rules that meet.

**Use tables for variations.** If scenarios differ only in their values, write one with an [example table](feature-files.md#example-tables).

**Keep backgrounds small.** They're for what all scenarios share. If you have to scroll up to understand a scenario, its background hides too much. A rule can have a background of its own.

## Writing steps

**Fit the code to the language.** If a sentence needs both "is" and "are", let the signature take both: `(?:is|are)`. Don't bend the sentence.

**Name your terms.** `r"$customer orders $wine"` says more than `r"(.+) orders (.+)"`. In a [dictionary](dictionaries.md), `$wine` can also match just what a wine looks like, so that fewer steps are ambiguous.

**Convert in the dictionary.** Then a price is read the same way in all steps.

**Name the variants after what happens.** `match` is the place where you see all steps at once. `.OrderWine` reads better there than `.Step3`.

**Avoid `_ =>`.** The compiler can only tell you about a forgotten step if the `match` lists them all.

**Keep the closure short.** Let it call functions, and share those between steps that do similar things. Two sentences that mean different things should be two variants, even if they run the same code.

**Fail with `expect`, not `assert`.** A failed `assert` ends the whole test. With [`yadda.expect` and `yadda.expect_eq`](step-libraries.md#failing-a-step), the other scenarios still run, and the report shows the step. Give `expect` a reason that makes sense without looking at the code.

**Split large suites.** Give each area a library and an enum, and [put them together](step-libraries.md#several-libraries) where they're needed. A test only has to load the libraries that its features use.

**Write features first.** Mark what isn't ready with `@pending`, or add its steps with `pending`. Reports show both until they're done.
