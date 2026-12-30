# Localisation

Features can be written in Chinese, Dutch, English, French, German, Norwegian, Pirate, Polish, Portuguese, Russian, Spanish and Ukrainian. English is the default.

Both the parser and the library need to know the language: the parser for words like "Scenario", and the library for words like "Given".

```blood
@derive(Copy, Eq, Show)
enum Step { SignedUp, LogIn }

priv fn steps() -> yadda.Library<Step> {
    yadda.Library.new<Step>()
        .in_language(.French)
        .given(r"un utilisateur nommé $name", .SignedUp)
        .when(r"$name se connecte", .LogIn)
}

test "en français" {
    let feature = yadda.parse_with("
        Fonctionnalité: Connexion

        Scénario: Un utilisateur se connecte
          Soit un utilisateur nommé Alice
          Quand Alice se connecte
    ", yadda.Options { language: .French })?
    let seen: Vec<Step> = []
    yadda.new([steps()])?.run([s.text.clone() for s in feature.scenarios[0].steps]) { step, _args => seen.push(step) }?
    assert seen == [.SignedUp, .LogIn]
}
```

- `in_language` applies to the `given`, `when` and `then` that come after it. One library can hold steps in several languages.
- `parse_file_with` and `parse_markdown_with` take the same `Options`.
- `@pending` and `@only` also have words in each language. If one has spaces, write `_` or `-` instead: `@en_attente`.

[`language.blood`](../pkg/yadda/language.blood) has all the words.

## Your own words

`.Custom` takes words for a language that isn't there, or for a team that says things differently. Each entry is a regular expression, so it can hold several words:

```blood
priv fn our_words() -> yadda.Language {
    .Custom { words: yadda.Words { feature: "[Ss]tory|[Ff]eature", scenario: "[Cc]ase", ..yadda.Language.English.words() } }
}

test "our words" {
    let feature = yadda.parse_with("Story: Bottles\nCase: One\n  Given a bottle\n", yadda.Options { language: our_words() })?
    assert feature.title == "Bottles"
}
```

Use `(?:...)` for groups. Without a word for `rule`, features can't have rules.
