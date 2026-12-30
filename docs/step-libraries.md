# Step libraries

A library says which steps there are, and which key each one stands for:

```blood
@derive(Copy, Eq, Show)
enum Step { SignedUp, LogIn, SeesName, Import }

priv fn steps() -> yadda.Library<Step> {
    yadda.Library.new<Step>()
        .given(r"a user called $name", .SignedUp)
        .when(r"$name logs in", .LogIn)
        .then(r"the page greets $name", .SeesName)
        .define(r"^these users exist:\n$users", .Import)
}
```

Keys can be of any type that can be copied. An enum is best, because a `match` on it has to be complete.

## Given, when and then

`given`, `when` and `then` add a step that starts with one of these words, with or without a capital letter:

| Method | Words |
|---|---|
| `given` | Given, With, And, But, Except |
| `when` | When, If, And, But |
| `then` | Then, Expect, And, But |

[Other languages](localisation.md) have their own. `define` adds a step without such a word, for texts like "The wall is 6 feet high".

## Signatures

Signatures are regular expressions. Write them as raw strings, `r"..."`. In ordinary strings, Blood reads `$` and `\` itself.

- They match anywhere in a step. Use `^` and `$` to match all of it: `define("wall", ...)` also fits "the wallpaper". After `given`, `when` and `then`, the start is already fixed.
- `$name` is a term. If the [dictionary](dictionaries.md) doesn't have it, it matches any text: `(.+)`.
- Groups that only hold choices should be `(?:a|b)`. Every `(...)` makes a value.
- There is no lookahead, lookbehind or backreference.

## Values

The closure gets the values of a step as `args`, counted from 0. Each method fails the step if the value is of another kind:

| Method | Returns |
|---|---|
| `text` | `str` |
| `int`, `uint` | `i64`, `u64` |
| `float` | `f64` |
| `date`, `time` | `std.time.Date`, `std.time.Timestamp` |
| `list` | `Vec<str>` |
| `table` | `yadda.Table` |
| `value` | `yadda.Value`, whatever it is |

All but `text` and `value` also read values that are still text, so simple steps need no converters: `args.int(0)?` works for a plain `(\d+)`.

`args.has(i)` tells whether an optional group matched. `args.len()` is the number of values, and `args.step` is the whole text.

## Steps with blocks

A [block of text](feature-files.md#blocks-of-text) belongs to the step above it, after a line break:

```gherkin
Scenario: Importing users

  Given these users exist:
    ---
    name  | age
    Alice | 41
    Bob   | 23
    ---
```

Match the line break, and use a term that takes several lines:

```blood
let terms = yadda.Dictionary.new().define_as("users", r"([\s\S]+)", [.Table])
let library = yadda.Library.new<Step>().with_dictionary(terms).given(r"these users exist:\n$users", .Import)
```

Without such a term, `$users` would match only the first line.

## Several wordings

To say the same thing in several ways, define each with the same key:

```blood
let library = yadda.Library.new<Step>()
    .given(r"$name has signed up", .SignedUp)
    .given(r"a new user, $name", .SignedUp)
```

## Steps that do nothing yet

```blood
let library = yadda.Library.new<Step>().pending(r"^the user gets a mail")
```

The scenario runs with it, and the report counts the scenario as pending.

## Several libraries

`yadda.new` takes any number of libraries with the same type of keys. Give each part of a large suite an enum of its own, and put them together in another:

```blood
@derive(Copy, Eq, Show) enum Bottle { Break }
@derive(Copy, Eq, Show) enum Vase { Break }
@derive(Copy, Eq, Show) enum Any { Bottle(Bottle), Vase(Vase) }

priv fn bottles() -> yadda.Library<Any> {
    yadda.Library.new<Any>().given("a bottle", .Bottle(.Break)).when("it breaks", .Bottle(.Break))
}

priv fn vases() -> yadda.Library<Any> {
    yadda.Library.new<Any>().given("a vase", .Vase(.Break)).when("it breaks", .Vase(.Break))
}
```

Both know "When it breaks". Which one is meant depends on the step before.

## How a step finds its definition

1. All definitions that match are candidates, from all libraries.
2. The one whose wording is closest to the step wins. What's in groups, sets and repetitions doesn't count as wording.
3. On a tie, the library that had the previous step wins.
4. If there is still a tie, the step is ambiguous.

Before a scenario starts, all its steps are looked up. If one has no definition or is ambiguous, none of them runs, and the scenario fails with a list:

```
Scenario cannot be interpreted
Given a user called Alice
When Alice jumps <-- Undefined Step
```

`y.validate(steps)` does only this check.

## Failing a step

```blood
priv fn check_age(args: yadda.Args) fails { yadda.Stop } {
    let age = args.uint(0)?
    yadda.expect(age < 150, "nobody is $age years old")?
    yadda.expect_eq(age, 41)?
    if age == 42 { yadda.skip("not today")? }
}
```

- `expect` and `expect_eq` fail the step. The rest of the scenario doesn't run.
- `skip` also leaves out the rest of the scenario, but doesn't count as a failure.
- Both are a `yadda.Stop`. To fail with an error of your own, turn it into one: `fail yadda.Stop.Fail { why: "..." }`.
- `assert` works too, but it ends the whole test on the spot, without a report. [Watching](running-features.md#watching) helps to find out which step it was.
