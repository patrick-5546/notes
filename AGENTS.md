# Agent instructions

Before changing the site, read `README.md`, and follow its "Writing Notes" section.
Each page is a Markdown file in `docs/`, written in Python Markdown with the extensions that
`zensical.toml` enables; the [authoring guide](https://zensical.org/docs/authoring/markdown/) describes
the syntax. `make help` is the command reference.

Before finishing, run `make lint` and `make build`, plus `make links` after adding or changing links
to other sites. If a check's tool is missing, say which checks did not run.
