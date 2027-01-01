# yadda-blood

[![CI](https://github.com/johnbcodes/yadda-blood/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/johnbcodes/yadda-blood/actions/workflows/ci.yml?query=branch%3Amain)
[![Release](https://img.shields.io/github/v/release/johnbcodes/yadda-blood?label=Release)](https://github.com/johnbcodes/yadda-blood/releases/latest)
[![Blood version](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fjohnbcodes%2Fyadda-blood%2Fmain%2F.github%2Factions%2Fsetup-blood%2FSHA256SUMS.txt&search=blood-%28%5B0-9.%5D%2B%29-linux&replace=%241&label=Blood&color=8b0000)](https://github.com/anomalyco/blood/releases)

Behaviour-driven tests for [Blood](https://blood-lang.org): describe what your program should do in plain language, and run the description as a test.

This is a Blood version of Stephen Cresswell's [yadda](https://github.com/acuminous/yadda) for JavaScript. It reads the same feature files, and has an API made for Blood.

> [!WARNING]
> This is new and has no users yet, and Blood itself is in pre-alpha. It is written for Blood 0.0.30, and tested on Linux (x86-64), macOS (ARM) and Windows (x86-64).

## Example

`features/bottles.feature`:

```gherkin
Feature: 100 Green Bottles

Scenario: Should fall from the wall

  Given 100 green bottles are standing on the wall
  When 1 green bottle accidentally falls
  Then there are 99 green bottles standing on the wall
```

The test:

```blood
/// Everything that the features can say.
@derive(Copy, Eq, Show)
enum Step { Standing, Fall, Remaining }

priv fn steps() -> yadda.Library<Step> {
    let terms = yadda.Dictionary.new().define_as("NUM", r"(\d+)", [.Int])
    yadda.Library.new<Step>()
        .with_dictionary(terms)
        .given(r"$NUM green bottles? (?:is|are) standing on the wall", .Standing)
        .when(r"$NUM green bottles? accidentally falls?", .Fall)
        .then(r"there are $NUM green bottles standing on the wall", .Remaining)
}

test "features" {
    provide { std.sys.SystemFs } {
        let y = yadda.new([steps()])?
        for file in yadda.find_features(["features"])? {
            let report = y.play(yadda.parse_file(file)?, Wall {}) { mut wall, step, args => try {
                match step {
                    .Standing => wall.bottles = args.uint(0)?
                    .Fall => wall.fall(args.uint(0)?)
                    .Remaining => yadda.expect_eq(wall.bottles, args.uint(0)?)?
                }
            } }
            report.assert_ok()
        }
    }
}
```

When a scenario fails, the test shows a report:

```
Feature: 100 Green Bottles (features/bottles.feature)
  ✗ Should fall from the wall (line 3)
      ✓ Given 100 green bottles are standing on the wall
      ✓ When 1 green bottle accidentally falls
      ✗ Then there are 98 green bottles standing on the wall
          line 7: expected 98, got 99
0 passed, 1 failed, 0 skipped, 0 pending
```

[Getting started](docs/getting-started.md) shows how to set this up in a package of your own.

## Running the examples

You need [Blood](https://blood-lang.org) 0.0.30. In the top folder of this repository:

```sh
blood test examples/bottles
```

Feature files are found relative to the folder you're in, so this doesn't work from inside `examples/bottles`.

| Example | Shows |
|---|---|
| [`bottles`](examples/bottles) | A package with a feature, its steps and the test that runs them. It uses a dictionary, an example table, a rule and a pending scenario. |

Tests that pass print nothing. To see their steps too:

```sh
blood test examples/bottles --show-output
```

```
Feature: 100 Green Bottles (examples/bottles/features/bottles.feature)
  ✓ Should fall from the wall
      ✓ Given 100 green bottles are standing on the wall
      ✓ When 1 green bottle accidentally falls
      ✓ Then there are 99 green bottles standing on the wall
  ...
3 passed, 0 failed, 0 skipped, 1 pending
```

This needs [a line in the test](docs/running-features.md#reports-of-tests-that-pass). To see a scenario fail, change a number in [`bottles.feature`](examples/bottles/features/bottles.feature) and run it again.

## Steps

A step library maps signatures, the wording of steps, to the variants of an enum. One closure runs all steps. Its `match` has to cover every variant, so the compiler finds the ones you forgot.

- `given`, `when` and `then` add a step that starts with that word, or with "And" or "But". `define` adds one that starts with anything.
- A signature is a regular expression. Its groups become the step's values, which the closure reads with `args.int(0)`, `args.text(1)` and so on.
- Each scenario has a state of its own, a copy of the one you pass to `play`.
- `yadda.expect` and `yadda.expect_eq` fail a step. The next scenario still runs.

More: [step libraries](docs/step-libraries.md), [managing state](docs/managing-state.md)

## Dictionaries

A dictionary names patterns, so that signatures can say `$NUM` instead of `(\d+)`. It can also convert what they match, to numbers, dates, lists, tables or types of your own.

More: [dictionaries](docs/dictionaries.md)

## Features

Feature files can have rules, backgrounds, example tables, annotations, comments and blocks of text. You can also write them as Markdown, and in 12 languages.

More: [feature files](docs/feature-files.md), [localisation](docs/localisation.md), [running features](docs/running-features.md)

## Documentation

- [Getting started](docs/getting-started.md): set up a package and run its first feature
- [Step libraries](docs/step-libraries.md): signatures, values, and how a step finds its definition
- [Dictionaries](docs/dictionaries.md): terms and converters
- [Managing state](docs/managing-state.md): share data between steps
- [Feature files](docs/feature-files.md): the whole syntax, as text and as Markdown
- [Running features](docs/running-features.md): reports, `@pending` and `@only`, and watching steps run
- [Localisation](docs/localisation.md): write features in other languages
- [Best practices](docs/best-practices.md): write features that are worth reading
- [API reference](docs/api-reference.md)

## Coming from yadda

Your feature files should work as they are. The code around them is different:

| yadda | yadda-blood |
|---|---|
| Each step has a function | Each step has an enum variant, and one closure with a `match` runs them |
| An array of signatures for a step | A `define` for each, all with the same variant |
| The context | The state you pass to `play` |
| Converters that load data | Convert the text, and load the data in the step |
| `EventBus` | [`watch`](docs/running-features.md#watching) |
| Plugins for test runners | `blood test` |
| Localised method names, such as `quand` | `when`, after [`in_language`](docs/localisation.md) |

Two things are strict here: numbers can't have other text after them, so `12abc` is not an integer, and `find_features` fails if a directory doesn't exist.

## Working on it

```sh
blood check
blood test
blood lint
```

`pkg/yadda` is the library. Its tests compare the parser with yadda 3.2.0 on the 74 feature files of yadda's own test suite, which are in `pkg/yadda/fixtures`. All but one give the same result or the same error. The other is a malformed table that both refuse, at different lines.

### Releasing

1. Change `version` in `pkg/yadda/package.blood`, and the version in [getting started](docs/getting-started.md).
2. Say what's new in [`CHANGELOG.md`](CHANGELOG.md), under a heading with the version and the date.

When that gets to `main`, a workflow runs all tests again, tags the version and publishes a release. `dev/release.sh` checks both steps, and CI runs it for every pull request.

## License

[ISC](LICENSE), like yadda.
