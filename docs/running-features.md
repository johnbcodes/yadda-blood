# Running features

## Finding and reading them

```blood
test "features" {
    provide { std.sys.SystemFs } {
        for file in yadda.find_features(["features"])? {
            let feature = yadda.parse_file(file)?
            assert feature.path == file
        }
    }
}
```

`find_features` looks through directories and everything below them, and returns the files that end in `.feature`, `.spec`, `.specification` or `.feature.md`. It fails if a directory doesn't exist. For other names, `find_files` takes a condition: `yadda.find_files(["specs"], { path => path.ends_with(".txt") })?`.

`parse_file` reads files that end in `.md` as [Markdown](feature-files.md#markdown). An error in a file says which line is wrong, and why.

If you already have the text, use `parse` or `parse_markdown`.

## Playing

`y.play(feature, state) { mut state, step, args => ... }` runs the scenarios of a feature, one after the other. The closure returns a `Result<(), yadda.Stop>`. If a step fails, its scenario ends there, and the next one starts.

To run only some scenarios, take the others out of the feature first:

```blood
priv fn without_slow(move feature: yadda.Feature) -> yadda.Feature {
    feature.scenarios = [s.clone() for s in feature.scenarios if yadda.find_annotation(s.annotations, "slow") is .None]
    feature
}
```

`@pending` and `@only` do this without any code:

- `@pending` leaves out a scenario, a rule, a feature or a row of an example table.
- `@only` leaves out everything else in the same feature. Other features still run.

## Reports

`play` returns a `yadda.Report`. In most tests, `report.assert_ok()` is all you need: it fails the test if a scenario failed, and shows the report.

```
Feature: Sums
  ✓ right
  ✗ wrong (line 4)
      ✓ add 1
      ✗ expect 2
          line 6: expected 2, got 1
      · add 1
  Rule: The rest
    - skipped (line 9)
        - skip
            line 10: told to
        · fail
    ? unfinished (line 12)
        ? later
        ✓ add 1
1 passed, 1 failed, 1 skipped, 1 pending
```

| Mark | Outcome | Meaning |
|---|---|---|
| `✓` | `.Passed` | |
| `✗` | `.Failed` | A step failed, or has no definition |
| `-` | `.Skipped` | A step called `yadda.skip`, or other scenarios are marked `@only` |
| `?` | `.Pending` | Marked `@pending`, or has a step that does nothing yet |
| `·` | `.NotRun` | Only for steps: an earlier one ended the scenario |

- `render()` returns this text, and `counts()` the numbers in the last line. `render_steps()` also lists the steps of scenarios that passed.
- `ok()` tells whether nothing failed. Skipped and pending scenarios are fine.
- `scenarios` has everything in detail, for reports of your own.

### Reports of tests that pass

`blood test` prints nothing for a test that passes. To see its report, print it with `dbg` after `assert_ok`:

```blood
priv fn show(report: yadda.Report) needs { std.r#test.Asserts } {
    report.assert_ok()
    let _ = dbg(report.render_steps())
}
```

Then run `blood test --show-output`. Without the flag, tests that pass stay quiet, so the line can stay in the test. If a scenario fails, `assert_ok` shows the report and the test ends there, so you never get it twice. With `--release`, `dbg` prints nothing.

### Several features

`assert_ok` ends the test. If you call it for each file, features after the first failure don't run. To run them all, collect what failed:

```blood
priv fn play_all(y: yadda.Yadda<Step>, features: Vec<yadda.Feature>) needs { std.r#test.Asserts } {
    let failed = ""
    for feature in features {
        let report = y.play(feature, 0) { mut total, step, args => try act(mut total, step, args) }
        if !report.ok() { failed.push(report.render()) }
    }
    if failed != "" { std.r#test.fail_msg(failed) }
}
```

## Watching

`watch` works like `play`, and tells another closure about everything just before it happens:

```blood
priv fn traced(y: yadda.Yadda<Step>, feature: yadda.Feature) -> yadda.Report {
    y.watch(feature, 0, { event => {
        if event is .Step { text, line } { let _ = dbg("$line: $text") }
    } }) { mut total, step, args => try act(mut total, step, args) }
}
```

| Event | When | Fields |
|---|---|---|
| `.Scenario` | A scenario starts | `title`, `line` |
| `.Step` | It gets to a step | `text`, `line` |
| `.Execute` | The step's values are read, and it runs now | `text`, `signature`, `values` |

This shows which step a test stopped in when an `assert` ended it, and which definition a step uses.
