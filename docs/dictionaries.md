# Dictionaries

A dictionary gives names to patterns. Signatures get easier to read, and the same kind of value is matched and converted in the same way everywhere.

```blood
let terms = yadda.Dictionary.new()
    .define("gender", "(male|female)")
    .define_as("count", r"(\d+)", [.Int])

let library = yadda.Library.new<Step>()
    .with_dictionary(terms)
    .given(r"$count $gender patients", .Patients)
```

The step "Given 3 female patients" has the values `3`, an integer, and `female`.

- Names consist of letters, digits and `_`.
- A term's pattern needs a group, `(...)`, for each value that steps should get.
- Terms that aren't in the dictionary match any text: `(.+)`.
- For a `$` before a letter, write `\$`.

## Terms made of terms

```blood
let terms = yadda.Dictionary.new()
    .define("address", r"$street, $postcode")
    .define("street", r"(\d+ \w+)")
    .define("postcode", r"([A-Z]{1,2}\d{1,2} \d[A-Z]{2})")
```

`$address` gives two values, the street and the postcode. The order of definitions doesn't matter. Such terms can't have converters: give them to the terms inside.

## Converters

`define_as` takes a converter for each group of the pattern:

| Converter | Reads | Value |
|---|---|---|
| `.Text` | Anything | The text. This is what `define` uses. |
| `.Int` | `-12` | `i64` |
| `.Float` | `1.5` | `f64` |
| `.Date` | `2015-07-24` | `std.time.Date` |
| `.Time` | `2015-07-24T09:23:31.283Z` | `std.time.Timestamp` |
| `.List` | One item on each line | `Vec<str>` |
| `.Table` | A heading and rows | `yadda.Table` |
| `.Custom` | Up to you | Any `yadda.Value` |

If the text can't be converted, the step fails and says why.

### Tables

```blood
let terms = yadda.Dictionary.new().define_as("stock", r"([\s\S]+)", [.Table])
let y = yadda.new([yadda.Library.new<Step>().with_dictionary(terms).given(r"the stock:\n$stock", .Stock)])?

y.run(["Given the stock:\nproduct | price\nHammer  | 4.99\nNails   | 0.10"]) { _step, args => {
    let stock = args.table(0)?
    assert stock.columns == ["product", "price"]
    assert stock.rows.len() == 2
    assert stock.cell(1, "price") == .Some("0.10")
} }?
```

Cells are text. Columns are separated by `|` or `┆`, which can also stand at both ends of a row. As in [example tables](feature-files.md#values-with-several-lines), a line of dashes under the heading makes room for cells of several lines. There can't be one above the heading.

### Your own

A custom converter gets the text of one or more groups, and returns a value or says what is wrong:

```blood
priv fn read_money(parts: Vec<str>) -> Result<yadda.Value, str> {
    let amount: Option<i64> = try std.num.parse_i64(parts[0])
    if amount is .Some(n) { .Ok(.Many([.Int(n), .Text(parts[1].clone())])) } else { .Err("${parts[0]} is no amount") }
}

priv fn money() -> yadda.Dictionary {
    yadda.Dictionary.new().define_as("money", r"(\w+) (EUR|USD)", [.Custom { groups: 2, run: read_money }])
}
```

The step reads it with `value`:

```blood
priv fn pay(args: yadda.Args) -> i64 fails { yadda.Stop } {
    if args.value(0)? is .Many(parts) {
        if parts[0] is .Int(amount) { return amount }
    }
    fail .Fail { why: "no money" }
}
```

Converters are plain functions, without access to files, databases or other services. If a term names something that has to be loaded, let the converter read the name, and load it in the step.

## Merging

```blood
let common = yadda.Dictionary.new().define_as("count", r"(\d+)", [.Int])
let terms = yadda.Dictionary.new().define("gender", "(male|female)").merge(common)
```

The result has the terms of both, with their converters. No term can be in both.

## Another prefix

```blood
let terms = yadda.Dictionary.with_prefix(":").define("gender", "(male|female)")
```

Signatures then say `:gender`. Only dictionaries with the same prefix can be merged.

## Mistakes

Defining never fails. `yadda.new` reports the first mistake as a `yadda.Error`, whose `message()` tells what it is: a term that is defined twice, a term that contains itself, a pattern that isn't valid, or converters that don't fit the groups of a pattern.
