# Feature files

```gherkin
Feature: 100 Green Bottles

Background:

  Given a 6ft wall

Scenario: Bottles should fall from the wall

  Given 100 green bottles are standing on the wall
  When 1 green bottle accidentally falls
  Then there are 99 green bottles standing on the wall

@pending
Scenario: Plastic bottles should not break

  Given 100 plastic bottles are standing on the wall
  When 1 plastic bottle accidentally falls
  Then it does not break
```

The parser returns a `yadda.Feature` with a title, a description, annotations, scenarios and rules. Scenarios are ready to run: the steps of backgrounds come first in each, and each row of an example table is a scenario of its own.

The words "Feature", "Scenario" and so on have a colon after them, and can be in upper or lower case. For other languages, see [localisation](localisation.md).

## Features

```gherkin
@slow
Feature: Some title
A description, which can have
several lines.

Scenario: Some title
  Given something
```

- The line with "Feature" is optional. Without it, the feature gets the title of the first scenario, rule or background.
- Text before it is ignored.
- A feature needs at least one scenario or rule.

## Scenarios

```gherkin
Scenario: Some title

  Given some step
  And another step

  When I do something
  Then I see something
```

- Every line is a step, whatever it starts with. Space around it doesn't matter.
- A scenario needs at least one step.
- Blank lines are ignored, except in blocks of text.

## Blocks of text

A step can have a block of text under it, between two lines of at least three dashes:

```gherkin
Scenario: Poetry

  Given a poem
    ---
    A stormy night, with lashing waves,

    To send the sailors to their graves.
    ---
  Then it has two verses
```

- The block becomes part of the step above it, after a line break.
- The first line of dashes sets the left edge. Text can't start further left. Space at the end of lines is removed.
- At the end of a scenario, the second line of dashes is optional.

See [steps with blocks](step-libraries.md#steps-with-blocks) for how to read them.

## Backgrounds

```gherkin
Feature: Some title

Background:
  Given something that every scenario needs

Scenario: Some title
  When I do something
```

The steps of a background come before the steps of each scenario. A feature can have one, before its scenarios. It can't have annotations or example tables.

## Rules

```gherkin
Feature: Highlander

  Background:
    Given a game with 2 immortals

  Rule: There can be only one

    Background:
      Given the immortals fight

    Scenario: One remains
      Then there is 1 immortal left
```

A rule groups scenarios. It can have a description, annotations, and a background, whose steps come after those of the feature's background. Everything up to the next "Rule" belongs to it, so scenarios without a rule have to come first.

## Annotations

```gherkin
@slow
@browsers=chrome,firefox
Scenario: Some title
  Given something
```

- They stand on lines of their own, above a feature, a rule, a scenario or a row of an example table.
- They can have a value, after `=`. Names can't have spaces in them, and become lower case.
- `@pending` and `@only` choose [what runs](running-features.md#playing). The others are for you: `yadda.find_annotation(scenario.annotations, "browsers")`.

## Example tables

```gherkin
Scenario: [First Name] was born in [Born]

  Given the year is 2015
  When [First Name] [Last Name] turns [Age]
  Then the year of birth is [Born]

Where:

  First Name | Last Name | Age | Born
  John       | Smith     | 41  | 1974
  @pending
  Joe        | Bloggs    | 23  | 1992
```

This makes two scenarios. `[Age]` stands for the value in the column of that name, in steps, titles and backgrounds. "Examples:" means the same as "Where:".

- Columns are separated by `|`. If the heading or a row has a `┆`, that separates its columns instead, and `|` is ordinary text.
- Values can't start further left than the name of their column.
- Annotations above a row are added to its scenario. If both have one of the same name, the scenario's counts.
- You can draw a border around the table:

```gherkin
Scenario: Adding [a] and [b]
  Then the sum is [sum]

Where:
  -----------------
  | a | b  | sum  |
  | 1 | 2  | 3    |
  | 4 | -4 | 0    |
  -----------------
```

### Values with several lines

A line of dashes under the heading means that rows can take several lines. More such lines separate the rows:

```gherkin
Scenario: Reading [name]
  When I read
    ---
    [poem]
    ---

Examples:
  name       | poem
  -----------|----------------------------
  Good Times | May we go our separate ways
             | Finding fortune and friends
  -----------|----------------------------
  Ode        | Should the not so British
             | Rail come to fail
```

### Where a value is from

For a column called `Age`, there are also `[Age.index]`, the number of the row, `[Age.start.line]`, the row's line in the file, and `[Age.start.column]`, the column of the text where the values start. All count from 1.

### Other brackets

If your steps need square brackets themselves, choose others:

```blood
let feature = yadda.parse_with(text, yadda.Options { left: "<", right: ">" })?
```

## Comments

```gherkin
# This is a comment.
Feature: Some title

######
And this is one
with several lines.
######

Scenario: Some title
  Given something
```

Lines that start with `#` are ignored. A line that starts with `###` starts a comment, or ends it.

## Markdown

Features can also be Markdown, so that GitHub and others show them as documents:

````markdown
@issue=1234

# Feature: 100 Green Bottles

Bottles are *fragile*.

## Background:

- Given a 6ft wall

## Scenario: [falling] bottles fall

- Given these bottles:

  | colour | count |
  |--------|-------|
  | green  | 10    |

- When [falling] fall
- Then the wall says

  ```
  [left] to go
  ```

### Examples:

| falling | left |
|---------|------|
| 1       | 9    |
| 3       | 7    |
````

The result is the same as for a text file. Files that end in `.feature.md` are found and read this way.

| Part | In Markdown |
|---|---|
| Feature, rule, scenario, background, examples | A heading of any level |
| Step | A list item. In a scenario, other lines are steps too. |
| Block of text | A fenced code block |
| Table in a step | A table. The step gets its rows without the outer borders and without the line under the heading. |
| Example table | A table under "Examples:" or "Where:" |
| Annotation | As in text files, on a line of its own |
| Comment | `<!-- ... -->`, or a quote that starts with `>` |

`&lt;`, `&gt;`, `&amp;`, `&quot;`, `&apos;` and entities with numbers are decoded, except in fenced code blocks.
