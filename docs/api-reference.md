# API reference

Everything is in the namespace `yadda`. `K` is the type of a library's keys, and has to be `Copy`. `S` is the type of the state.

## Libraries

See [step libraries](step-libraries.md). Each method returns the library, so calls can be chained.

| | |
|---|---|
| `Library.new<K>() -> Library<K>` | An empty library, in English |
| `.with_dictionary(dictionary)` | Takes terms from `dictionary` |
| `.in_language(language)` | Sets the language of the `given`, `when` and `then` that follow |
| `.given(signature, key)`, `.when(...)`, `.then(...)` | Add a step that starts with such a word |
| `.define(signature, key)` | Adds a step that can start with anything |
| `.pending(signature)` | Adds a step that does nothing yet |

## Dictionaries

See [dictionaries](dictionaries.md).

| | |
|---|---|
| `Dictionary.new() -> Dictionary` | An empty dictionary, with the prefix `$` |
| `Dictionary.with_prefix(prefix) -> Dictionary` | One with another prefix |
| `.define(term, pattern) -> Dictionary` | Adds a term whose groups are text |
| `.define_as(term, pattern, converters) -> Dictionary` | Adds a term whose groups are converted |
| `.merge(other) -> Dictionary` | Adds all terms of `other` |
| `.check() fails { Error }` | Fails if something is wrong with it. `yadda.new` does this too. |
| `.expand(signature) -> Expansion fails { Error }` | The `pattern` and `converters` that a signature stands for |

`Converter` is one of `.Text`, `.Int`, `.Float`, `.Date`, `.Time`, `.List`, `.Table` and `.Custom { groups, run }`, where `run` is a `fn(Vec<str>) -> Result<Value, str>`.

## Running

See [running features](running-features.md).

| | |
|---|---|
| `new(libraries) -> Yadda<K> fails { Error }` | Puts libraries together |
| `.play(feature, state) { mut state, key, args => ... } -> Report` | Runs a feature. The closure returns a `Result<(), Stop>`. |
| `.watch(feature, state, { event => ... }) { ... } -> Report` | The same, and reports each `Event` before it happens |
| `.run(steps) { key, args => ... } fails { Invalid, E }` | Runs a list of steps. The closure can fail with any `E`. |
| `.validate(steps) fails { Invalid }` | Checks that each step has a definition |
| `steps_of(text) -> Vec<str>` | The lines of `text` that aren't blank |

`Event` is `.Scenario { title, line }`, `.Step { text, line }` or `.Execute { text, signature, values }`.

## In a step

| | |
|---|---|
| `args.text(i)`, `.int(i)`, `.uint(i)`, `.float(i)`, `.date(i)`, `.time(i)`, `.list(i)`, `.table(i)` | Value `i`, as that type. All fail with `Stop`. |
| `args.value(i) -> Value fails { Stop }` | Value `i`, whatever it is |
| `args.has(i) -> bool` | Whether value `i` is there |
| `args.len() -> u64` | How many values there are |
| `args.values`, `args.step` | All values, and the text of the step |
| `table.columns`, `table.rows` | The names of columns, and the cells of each row |
| `table.cell(row, column) -> Option<str>` | A cell, by the number of its row and the name of its column |
| `expect(ok, why) fails { Stop }` | Fails the step unless `ok` |
| `expect_eq(got, want) fails { Stop }` | Fails the step unless both are equal |
| `skip(why) fails { Stop }` | Leaves out the rest of the scenario |

`Stop` is `.Fail { why }` or `.Skip { why }`. `Value` is one of `.Absent`, `.Text`, `.Int`, `.Float`, `.Date`, `.Time`, `.List`, `.Table` and `.Many`.

## Reports

| | |
|---|---|
| `.assert_ok()` | Fails the test and shows the report if a scenario failed |
| `.ok() -> bool` | Whether no scenario failed |
| `.counts() -> Counts` | How many `passed`, `failed`, `skipped` and are `pending` |
| `.render() -> str` | The report as text, with the steps of scenarios that didn't pass |
| `.render_steps() -> str` | The same, with the steps of scenarios that passed too |
| `.title`, `.path`, `.scenarios` | The feature, its file, and a `PlayedScenario` for each scenario |

`PlayedScenario` has `rule`, `title`, `line`, `outcome` and `steps`, and each `PlayedStep` has `text`, `line` and `outcome`. `Outcome` is `.Passed`, `.Failed { why }`, `.Skipped { why }`, `.Pending` or `.NotRun`.

## Features

See [feature files](feature-files.md). All parsing fails with `ParseError`, and reading files also with `std.sys.IoError`.

| | |
|---|---|
| `parse(text) -> Feature` | Parses a feature |
| `parse_markdown(text) -> Feature` | Parses a feature written as Markdown |
| `parse_file(path) -> Feature` | Reads and parses a file. Files that end in `.md` are Markdown. |
| `parse_with(text, options)`, `parse_markdown_with(...)`, `parse_file_with(...)` | The same with `Options` |
| `find_features(directories) -> Vec<str>` | The feature files in directories and below |
| `find_files(directories, { path => ... }) -> Vec<str>` | All files for which the closure returns `true` |
| `find_annotation(annotations, name) -> Option<Annotation>` | An annotation, by its name in lower case |

| Type | Fields |
|---|---|
| `Options` | `language`, `left` and `right`, the brackets around the names of columns |
| `Feature` | `title`, `annotations`, `description`, `scenarios`, `rules`, `path` |
| `Rule` | `title`, `annotations`, `description`, `scenarios` |
| `Scenario` | `title`, `annotations`, `steps`, `line`, `pending`, `only` |
| `Step` | `text`, `line` |
| `Annotation` | `name`, `value` |
| `ParseError` | `why`, `line`, `text`, `path`, and `message()` with all of them |

`scenario.pending` and `scenario.only` include the annotations of the scenario's rule and feature.

## Languages

See [localisation](localisation.md).

`Language` is one of `.Chinese`, `.Dutch`, `.English`, `.French`, `.German`, `.Norwegian`, `.Pirate`, `.Polish`, `.Portuguese`, `.Russian`, `.Spanish`, `.Ukrainian` and `.Custom { words }`. `language.words()` returns its `Words`: `feature`, `rule`, `scenario`, `background`, `examples`, `pending`, `only`, `given`, `when` and `then`.

## Errors

| | |
|---|---|
| `Error` | Something is wrong with a library or a dictionary. `message()` says what. |
| `ParseError` | Something is wrong with a feature |
| `Invalid` | Steps have no definition, or can't be read. `report` lists them. |
| `Stop` | A step failed or skipped the rest |
