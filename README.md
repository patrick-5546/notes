# notes

My notes on various programming-related topics, published at <https://patrick-5546.github.io/notes/>.
The site is built with [Zensical](https://zensical.org/), and its
[Zensical page](https://patrick-5546.github.io/notes/reference/zensical/) explains how it's set up and deployed.

## Setup

Install [uv](https://docs.astral.sh/uv/getting-started/installation/), GNU make 4 or newer, and Git.
Then clone the repository and install its dependencies:

```sh
git clone https://github.com/patrick-5546/notes.git
cd notes
uv sync
```

`uv sync` installs the Python version in `.python-version`, Zensical, and the linters into `.venv/`, at the versions in `uv.lock`.
Each task runs its tool with `uv run`, which keeps `.venv/` up to date first, so there's no need to activate it.

On macOS, the tasks stop at once under its own make, GNU make 3.81, which is too old.
Install a newer one with `brew install make`, which names it `gmake`;
to run it as `make`, put `$(brew --prefix make)/libexec/gnubin` first on `PATH`.
On Windows, run the tasks in WSL.

## Commands

| Command | Description |
| ------- | ----------- |
| `make serve` | Preview the site at `http://localhost:8000`, with drafts, rebuilding it as pages change |
| `make build` | Build the site into `site/`, as CI does; a broken link or anchor fails it |
| `make lint` | Check the Markdown with rumdl, the spelling with typos, and the GitHub workflows with actionlint and zizmor |
| `make format` | Fix what rumdl can in the Markdown |
| `make links` | Check the links to other sites with [lychee](https://lychee.cli.rs/), which uv installs the first time |
| `make clean` | Remove the built site and the build caches |

`make help` lists the tasks. zizmor runs its online audits when `GH_TOKEN` is set,
and lychee gets a higher rate limit for github.com links when `GITHUB_TOKEN` is:
for example, `GH_TOKEN=$(gh auth token) make lint`.

## Writing Notes

- Each page is a Markdown file in `docs/`, written in Python Markdown with the extensions that `zensical.toml` enables.
  The [authoring guide](https://zensical.org/docs/authoring/markdown/) describes the syntax.
- Add a new page to `nav` in `zensical.toml`.
  The build doesn't warn about a page missing from it, which only its URL would then reach.
- Indent the content nested in lists, admonitions, and content tabs by four spaces.
- Define an abbreviation in `includes/abbreviations.md`, which every page gets.
- Name a page that isn't ready `<name>.draft.md`: `make serve` shows it, and the published site leaves it out.

## Editors

Opening the repository in VS Code recommends [Zensical Studio](https://zensical.org/studio/), with the other extensions
in `.vscode/extensions.json`. Studio previews the pages, completes links, anchors, snippets, and icons,
and lints and formats the pages as you write. It reads the icons from Zensical in `.venv/`, so run `uv sync` first.

## CI

- The [CI workflow](.github/workflows/ci.yml) runs `make lint` and `make build` on every push and pull request.
- The [Links workflow](.github/workflows/links.yml) runs `make links` every Saturday, on demand,
  and on pull requests that change it or `lychee.toml`, which excludes the sites that refuse automated requests.
- The [Deploy workflow](.github/workflows/deploy.yml) publishes the site, as the
  [Zensical page](https://patrick-5546.github.io/notes/reference/zensical/#building-and-deploying) explains.

The workflows pin their actions to commit SHAs, give each job only the permissions it needs,
and don't keep Git credentials: practices that zizmor checks for.

## Updating Dependencies

Dependabot proposes weekly updates for the Python packages and the workflows' actions, in one pull request per ecosystem;
major Python updates come separately.
Most compromised releases are found and pulled within days, so every update takes only releases at least a week old:
Dependabot waits a week, and `exclude-newer` in `pyproject.toml` sets the limit for uv.
To update the Python packages by hand, edit `pyproject.toml` if needed, then run `uv lock --upgrade`.
KaTeX, which typesets the math, is the latest 0.x release, which jsDelivr serves, so it updates itself.

## Conventions

Changes reach main through pull requests, which a ruleset lets merge only once the `lint` and `build` checks pass
and every conversation is resolved; `gh pr merge --auto --squash` merges one as soon as they are.
Pull requests are squash-merged, and labelled `new`, `update`, or `infrastructure` for the release notes.
Commit subjects are imperative, without a final period, such as "Add a page about Docker".
