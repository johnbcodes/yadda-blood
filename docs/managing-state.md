# Managing state

Steps often need something that an earlier step set up. That's what the state is for: a value of a type of your choice, which all steps of a scenario share.

```blood
@derive(Copy, Eq, Show)
enum Step { SignedUp, LogIn, Online }

struct World {
    users: Vec<str> = [],
    online: Vec<str> = [],
}

priv fn steps() -> yadda.Library<Step> {
    yadda.Library.new<Step>()
        .given(r"a user called $name", .SignedUp)
        .when(r"$name logs in", .LogIn)
        .then(r"$count users? (?:is|are) online", .Online)
}

priv fn act(mut w: World, step: Step, args: yadda.Args) fails { yadda.Stop } {
    match step {
        .SignedUp => w.users.push(args.text(0)?)
        .LogIn => {
            yadda.expect(w.users.contains(args.text(0)?), "${args.text(0)?} hasn't signed up")?
            w.online.push(args.text(0)?)
        }
        .Online => yadda.expect_eq(w.online.len(), args.uint(0)?)?
    }
}

test "users" {
    let feature = yadda.parse("
        Feature: Users

        Background:
          Given a user called Alice

        Scenario: Nobody is there
          Then 0 users are online

        Scenario: One logs in
          When Alice logs in
          Then 1 user is online
    ")?
    let y = yadda.new([steps()])?
    y.play(feature, World {}) { mut w, step, args => try act(mut w, step, args) }.assert_ok()
}
```

As soon as there are more than a few steps, a function like `act` is easier to read than a long closure.

## One state for each scenario

`play` gives every scenario a copy of the state that you pass in. What one scenario does to it, the next doesn't see. If all scenarios need the same data, put it into the state before you call `play`.

## Data that outlives a scenario

The closure can also use variables around it, and services that the test provides. Those are shared by all scenarios:

```blood
test "counting steps" {
    let feature = yadda.parse("
        Scenario: One
          Given a user called Alice
        Scenario: Two
          Given a user called Bob
    ")?
    let count: u64 = 0
    yadda.new([steps()])?.play(feature, World {}) { mut w, step, args => try {
        count += 1
        act(mut w, step, args)?
    } }.assert_ok()
    assert count == 2
}
```

Use this for what is expensive to set up, such as a connection to a database. Scenarios that change it can get in each other's way.

## With `run`

`run` has no state of its own. Use a variable outside of the closure, as in [getting started](getting-started.md#without-feature-files).
