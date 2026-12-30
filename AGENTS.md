This is a Blood workspace (`workspace.blood` lists member packages). `pkg/yadda` is the library, and `examples` has packages that use it.
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check`, `blood lint` and `blood test` after edits (all auto-sync disk).

`pkg/yadda/fixtures` comes from yadda 3.2.0. Don't change these files to make a test pass.

## Documentation

When the API or its behavior changes, update `README.md` and `docs` too. No test covers the code in them, so run what you change there.
Describe what yadda-blood does, without calling yadda's behavior wrong.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<type>(<scope>): <description>`, for example `fix(yadda): keep blank lines in blocks of text`.

- Types: `feat`, `fix`, `perf`, `refactor`, `test`, `docs`, `build`, `ci`, `chore`.
- Scope: the package the change is in (a directory name under `pkg/`). Leave it out if the change isn't specific to one package.
- Description: imperative mood, starting in lower case, with no full stop at the end.
- Mark a breaking change with `!` before the colon, and explain it in a `BREAKING CHANGE:` footer.

## Workflows

- Refer to actions and reusable workflows of this repository with `$/`, for example `uses: $/.github/workflows/ci.yml`. This is [valid](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), `release.yml` has published releases with it, and zizmor refuses `./`.
- Pin all other actions to a commit, with the version in a comment.
- Run `zizmor --persona pedantic .` after edits.

## Merging pull requests

Commits are signed, and `main` keeps a linear history. Merge only when asked to, and only once the checks have passed.
Do not use GitHub's merge button or `gh pr merge`: "Rebase and merge" rewrites the commits, which makes their signatures invalid. Fast-forward `main` to the pull request's own commits instead:

```sh
gh pr checks <number> && gh api -X PATCH repos/johnbcodes/yadda-blood/git/refs/heads/main \
  -f sha="$(gh pr view <number> --json headRefOid --jq .headRefOid)" -F force=false
```

GitHub then marks the pull request as merged. Never set `force=true`: if GitHub refuses because this is not a fast-forward, `main` has moved on. Then rebase the branch locally (`git fetch origin && git rebase origin/main <branch>`, which signs the commits again), push it with `git push --force-with-lease origin <branch>`, wait for the checks, and run the command again.

## Releasing

A new `version` in `pkg/yadda/package.blood` publishes a release as soon as it gets to `main`, and its tag can't be changed afterwards. Change it only when asked to, and follow "Releasing" in `README.md`.
