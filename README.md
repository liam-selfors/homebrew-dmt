# homebrew-dmt

Homebrew tap for [dmt](https://github.com/liam-selfors/dmt), the data model as code: compile, plan and deploy warehouse schemas with constraints and referential integrity.

```
brew install liam-selfors/dmt/dmt
```

The formula installs the release's sdist from PyPI (`biform-dmt`), checked against its pinned `sha256`, with its pinned dependencies and the `postgres` extra, into a private virtual environment. DuckDB works out of the box, and PostgreSQL targets use Homebrew's `libpq`, which the formula depends on.

Cloud warehouse drivers are optional extras; install one the same way, for example `"$(brew --prefix dmt)/libexec/bin/pip" install 'biform-dmt[snowflake]'`.

dmt is alpha software. See its [README](https://github.com/liam-selfors/dmt#readme) to start a project.

## How the formula stays current

`.github/workflows/follow-pypi.yml` checks PyPI every three hours (and on demand). When a newer `biform-dmt` sdist is there, it points `url` and `sha256` at it, installs the formula from source on macOS, runs its test, and commits the change to `main`. Every pull request that changes a formula runs the same install and test.
