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

| Path                        | Contents                                                                         |
| --------------------------- | -------------------------------------------------------------------------------- |
| `docs/`                     | A Markdown file for every page, and the images and JavaScript they use           |
| `includes/abbreviations.md` | The glossary, which every page gets                                              |
| `zensical.toml`             | The site's configuration: the page tree, theme, plugins, and Markdown extensions |
| `zensical-studio.toml`      | Zensical Studio's lint rules                                                     |

The [README](https://github.com/patrick-5546/notes) explains how to install Zensical and run it,
and the repository's other tools.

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

    ``` toml title="Embed of zensical.toml" linenums="1"
    --8<-- "zensical.toml"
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

| Shortcut                                          | Description                       |
| ------------------------------------------------- | --------------------------------- |
| ++alt++ + (++shift++) + ++tab++                   | Navigate between windows          |
| ++windows+ctrl++ + ++arrow-left++/++arrow-right++ | Navigate between virtual desktops |
| ++f11++                                           | Fullscreen                        |

### Task list, inline math equations

- [x] Result of task list
- [ ] Prove $e=mc^2$

[KaTeX](https://katex.org/docs/supported) typesets the math.

### Diagrams, text formatting

``` mermaid
graph LR
    A[Pull request] --> B[Lint]
    A --> C[Build]
    B --> D[Merge to main]
    C --> D
    D --> E[Deploy to GitHub Pages]
```

==Highlighted==, ^^inserted^^, and ~~deleted~~ text; H~2~O and 2^10^.
See [diagrams](https://zensical.org/docs/authoring/diagrams/) and [formatting](https://zensical.org/docs/authoring/formatting/).

## Building and Deploying

Every push and pull request builds the site in strict mode, which fails on a broken link or anchor,
or a missing snippet. Each build checks out the whole Git history, which the pages' revision dates come from.
The Deploy workflow builds the site again on every push to the main branch, and on demand,
then deploys it to GitHub Pages. Only its deploy job can publish the site.

??? quote "Deploy workflow for this project"

    ``` yaml title=".github/workflows/deploy.yml" linenums="1"
    --8<-- ".github/workflows/deploy.yml"
    ```

- [Publish your site](https://zensical.org/docs/publish-your-site/) with Zensical
- [Publish to GitHub Pages with a custom workflow](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site#publishing-with-a-custom-github-actions-workflow)

## Example Sites

- [Zensical](https://zensical.org/docs/) and [PyMdown Extensions](https://facelessuser.github.io/pymdown-extensions/) documentation
- This site!
