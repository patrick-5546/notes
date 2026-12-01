# :simple-zensical: Zensical

This website is built with Zensical, a static site generator from the team behind Material for MkDocs.
All it requires is a Markdown file for every page, and a configuration file that connects everything together.
With Zensical providing the theme, search, and deployment-ready output, I can focus my time on the content of the site.

The site started out on Material for MkDocs. Zensical builds MkDocs projects with few changes,
and it is where the team now develops new features, so I moved the site to it.

## Useful Documentation Pages

- [Authoring guide](https://zensical.org/docs/authoring/markdown/): the Markdown syntax and extensions
- [Included icon sets](https://zensical.org/docs/authoring/icons-emojis/#included-icon-sets)
- [Admonition types](https://zensical.org/docs/authoring/admonitions/#supported-types)
- [Keyboard keys syntax](https://facelessuser.github.io/pymdown-extensions/extensions/keys/#extendingmodifying-key-map-index)
- [Setup](https://zensical.org/docs/setup/basics/): the settings in `zensical.toml`
- [Migrate from MkDocs](https://zensical.org/docs/compatibility/mkdocs/migration/)

## Setup

### Project Layout

| Path | Contents |
| ---- | -------- |
| `docs/` | A Markdown file for every page, and the images and JavaScript they use |
| `includes/abbreviations.md` | The glossary, which every page gets |
| `zensical.toml` | The site's configuration: the page tree, theme, plugins, and Markdown extensions |
| `pyproject.toml`, `uv.lock` | Zensical and the linters, with their locked versions, and the linters' settings |
| `zensical-studio.toml` | Zensical Studio's lint rules |
| `lychee.toml` | The settings for checking the links to other sites |
| `Makefile` | The tasks for previewing, building, and checking the site |

### Page Tree Example

Based on this site. Paths in the page tree are relative to `docs/`.

``` toml
nav = [
    { "Home" = "index.md" },                         # Homepage, first tab
    { "Setup" = [                                    # Second tab
        "setup/index.md",                            # Second tab homepage
        { "Settings" = "setup/settings.md" },        # Second tab first page
    ] },
    { "Reference" = [                                # Third tab
        { "Zensical" = "reference/zensical.md" },    # Third tab first page (no third tab homepage)
    ] },
]
```

### Plugins

Zensical has its own implementations of popular MkDocs plugins, so they need no installation:

- [git-revision-date-localized](https://zensical.org/docs/compatibility/mkdocs/plugins/#git-revision-date-localized):
    the date of each page's last change, from its Git history
- [social](https://zensical.org/docs/compatibility/mkdocs/plugins/#social): a card for each page, shown when a link to it is shared
- [glightbox](https://zensical.org/docs/compatibility/mkdocs/plugins/#glightbox): opens images in a lightbox
- [llmstxt](https://zensical.org/docs/compatibility/mkdocs/plugins/#llmstxt): `llms.txt` and `llms-full.txt` for language models,
    and the "Copy as Markdown" button at the top of each page
- [Search](https://zensical.org/docs/setup/search/), which is always on

### Drafts

A page named `*.draft.md` appears when previewing the site with `make serve`, but not in the published site.
See [`draft_docs`](https://zensical.org/docs/setup/basics/#draft_docs).

## Reference

Demonstrations of the features I use. Use the "View source" button at the top of this page to see the Markdown syntax used.
View the [authoring guide](https://zensical.org/docs/authoring/markdown/) for what to add to the configuration file to enable a feature.

### Collapsible blocks, code block formatting, embedding external files

??? quote "Click to toggle open/close"

    Syntax highlighting for inline code: Python's `#!python range()` function...

    ``` toml title="Embed of pyproject.toml" linenums="1"
    --8<-- "pyproject.toml"
    ```

### Content tabs, icons, glossary

Markdown:

=== ":octicons-file-code-16: docs/example.md"

    Use the term (i.e. "WSL"). The glossary is
    [appended](https://facelessuser.github.io/pymdown-extensions/extensions/snippets/#auto-append-snippets)
    to every page, so there is nothing to import.

=== ":octicons-file-code-16: includes/abbreviations.md"

    Define the term:

    ``` markdown
    *[WSL]: Windows Subsystem for Linux
    ```

Result:

WSL is a term in the glossary.

### Table, keyboard keys

| Shortcut     | Description                          |
| ----------- | ------------------------------------ |
| ++alt++ + (++shift++) + ++tab++ | Navigate between windows |
| ++windows+ctrl++ + ++arrow-left++/++arrow-right++ | Navigate between virtual desktops |
| ++f11++ | Fullscreen |

### Task list, inline math equations

- [x] Result of task list
- [ ] Prove $e=mc^2$

[KaTeX](https://katex.org/docs/supported) typesets the math.

### Diagrams, text formatting

``` mermaid
graph LR
    A[Push to main] --> B[Lint]
    A --> C[Build]
    B --> D[Deploy to GitHub Pages]
    C --> D
```

==Highlighted==, ^^inserted^^, and ~~deleted~~ text; H~2~O and 2^10^.
See [diagrams](https://zensical.org/docs/authoring/diagrams/) and [formatting](https://zensical.org/docs/authoring/formatting/).

## Tooling

[uv](https://docs.astral.sh/uv/) installs the Python version in `.python-version`, Zensical, and the linters,
with the versions locked in `uv.lock`. The Makefile runs each tool through `uv run`:

| Task | Description |
| ---- | ----------- |
| `make serve` | Preview the site at `http://localhost:8000`, with drafts, rebuilding it as pages change |
| `make build` | Build the site into `site/`, failing on a broken link or anchor |
| `make lint` | Check the Markdown, the spelling, and the GitHub workflows |
| `make format` | Fix what rumdl can in the Markdown |
| `make links` | Check the links to other sites |

- [rumdl](https://rumdl.dev/flavors/mkdocs/) lints and formats the Markdown. Its `mkdocs` flavor understands
    Python Markdown's extensions, such as admonitions, content tabs, and snippets.
- [typos](https://github.com/crate-ci/typos) checks the spelling.
- [actionlint](https://github.com/rhysd/actionlint) checks the workflows for mistakes,
    and [zizmor](https://docs.zizmor.sh/audits/) for security problems.
- Each build checks the site's own links and anchors, and [lychee](https://lychee.cli.rs/) checks the links to other sites.

Dependabot proposes weekly updates for the Python packages and the workflows' actions.
It waits a week before adopting a release, as
[`exclude-newer`](https://docs.astral.sh/uv/reference/settings/#exclude-newer) in `pyproject.toml` does for uv:
most compromised releases are found and pulled within days.

??? quote "Makefile for this project"

    ``` makefile title="Makefile" linenums="1"
    --8<-- "Makefile"
    ```

## CI / CD Using GitHub Actions

### Deploy

The CI workflow runs on every push and pull request to the main branch.
It lints the site and builds it, checking out the whole Git history for the pages' revision dates.
On a push to the main branch, it then deploys the site to GitHub Pages.

The actions are pinned to commit SHAs, each job only gets the permissions it needs,
and the checkouts don't keep Git credentials: practices that zizmor checks for.

??? quote "CI workflow for this project"

    ``` yaml title=".github/workflows/ci.yml" linenums="1"
    --8<-- ".github/workflows/ci.yml"
    ```

### Check Links

Other sites can change at any time, so the Links workflow checks the links to them every Saturday, and on demand.
Sites that refuse automated requests are excluded in `lychee.toml`.

??? quote "Links workflow for this project"

    ``` yaml title=".github/workflows/links.yml" linenums="1"
    --8<-- ".github/workflows/links.yml"
    ```

### Resources

- [Schedule workflow runs](https://docs.github.com/en/actions/using-workflows/events-that-trigger-workflows#schedule)
- [Publish to GitHub Pages with a custom workflow](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site#publishing-with-a-custom-github-actions-workflow)

## Editors

### VS Code

[Zensical Studio](https://zensical.org/studio/) understands Python Markdown and this site's configuration.
It previews pages, completes links, anchors, snippets, and icons, and reports broken links and other problems as I write.
`zensical-studio.toml` turns on its linter.
VS Code recommends Zensical Studio and the rumdl and typos extensions when I open the repository,
and runs the Makefile's tasks from **Terminal > Run Task**.

### Neovim

My [Neovim configuration](https://github.com/patrick-5546/dotfiles/tree/main/dot_config/nvim) lints and formats Markdown
with rumdl, which reads this repository's settings from `pyproject.toml`.
I run `make serve` in another terminal to preview the site.

## Example Sites

- [Zensical](https://zensical.org/docs/) and [PyMdown Extensions](https://facelessuser.github.io/pymdown-extensions/) documentation
- This site!
