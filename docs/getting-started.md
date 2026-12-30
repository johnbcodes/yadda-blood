# Getting started

This sets up a package whose features run with `blood test`.

## 1. Add the dependency

yadda-blood is only needed for tests, so it goes into `test_deps`:

```blood
Package {
    name: "bottles"
    version: "0.1.0"
    caps: []
    test_caps: [.Fs]
    test_deps: [
        Dep { name: "yadda", source: .Git { url: "https://github.com/johnbcodes/yadda-blood.git", tag: "v0.1.0", path: "pkg/yadda" }, caps: [.Fs] }
    ]
    batches: [
        Batch { name: "bottles", include: ["src/*.blood"], exclude: ["src/*_tests.blood"] }
        Batch { name: "tests", marks: [.Test, .Leaf], include: ["src/*_tests.blood"] }
    ]
}
```

`.Fs` lets tests read feature files. Both the package and the dependency need it. The second batch marks files that end in `_tests.blood` as tests. Only those can use `test_deps`.

Then run `blood pkg lock`, once the files below are there.

To keep a copy of yadda-blood in your own repository instead, unpack the archive of a [release](https://github.com/johnbcodes/yadda-blood/releases) in the top folder of your workspace. It goes to `pkg/yadda`, which has to be a member of the workspace. Then leave out `source`.

## 2. Write a feature

`features/bottles.feature`:

```gherkin
Feature: 100 Green Bottles

Scenario: Should fall from the wall

  Given 100 green bottles are standing on the wall
  When 1 green bottle accidentally falls
  Then there are 99 green bottles standing on the wall
```

## 3. Write the code under test

`src/wall.blood`:

```blood
namespace bottles

/// A wall with bottles on it.
@derive(Copy)
pub struct Wall { pub bottles: u64 = 0 }

/// Drops `n` bottles, or as many as there are.
pub fn Wall.fall(mut w: Wall, n: u64) { w.bottles -= std.num.min(n, w.bottles) }
```

## 4. Write the steps and the test

`src/bottles_tests.blood`:

```blood
namespace bottles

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

From top to bottom:

- `Step` lists the kinds of steps. Its variants are the keys of the library.
- `steps` says how each is worded. `$NUM` is a term from the [dictionary](dictionaries.md), and stands for a number.
- `yadda.new` puts libraries together, and fails if something is wrong with one.
- `play` runs every scenario of a feature. The closure gets the scenario's [state](managing-state.md), the variant of the current step, and the values in its text.
- `assert_ok` fails the test if a scenario failed, and shows the [report](running-features.md#reports).

The closure's body is a `try` block, because `play` wants a failed step as a value: that's how it can go on to the next scenario.

## 5. Run it

```sh
blood test
```

Run it in the package's folder, since `["features"]` is relative to it.

## Without feature files

`run` runs a list of steps, and `steps_of` makes one from a text. This needs no file, and its closure can fail with any error:

```blood
test "a few steps" {
    let y = yadda.new([steps()])?
    let wall = Wall {}
    y.run(yadda.steps_of("
        Given 3 green bottles are standing on the wall
        When 1 green bottle accidentally falls
    ")) { step, args => {
        match step {
            .Standing => wall.bottles = args.uint(0)?
            .Fall => wall.fall(args.uint(0)?)
            .Remaining => assert wall.bottles == args.uint(0)?
        }
    } }?
    assert wall.bottles == 2
}
```

Next: [step libraries](step-libraries.md) and [feature files](feature-files.md).
