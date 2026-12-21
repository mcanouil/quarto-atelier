---
name: quarto-docs
description: >-
  Build the documentation website under docs/ for a GitHub repository: a Quarto site on the atelier project type, with preset and layout chosen from the project kind, changelog, social card, and GitHub Pages deployment.
  Use when the user asks for a documentation or project website, a docs/ folder, a GitHub Pages site, or docs for a Quarto extension, R or Python package, or CLI tool, including adding pages, retrofitting docs/, or upgrading an existing docs/ site to the current scaffold.
  Always scaffold through scripts/scaffold-docs.sh.
license: MIT
metadata:
  author: Mickaël Canouil
compatibility: >
  Requires Quarto CLI 1.12.4 or later, Bash, and Git.
  The social card and the published site assume a public GitHub repository.
---

# Quarto Documentation Websites

This skill creates and maintains the documentation website a repository serves from GitHub Pages.

The site is a Quarto website on the [`atelier`](https://github.com/mcanouil/quarto-atelier) project type, rendered from `docs/`.
It carries its own dependencies, generates its changelog from `CHANGELOG.md`, shows the project version beside the site title, uses a social card as its Open Graph image, and deploys through a reusable workflow.

The website is where the documentation lives.
`README.md` is a landing page that points at it.

> [!IMPORTANT]
> Scaffolding always goes through `scripts/scaffold-docs.sh`.
> Copying `assets/` by hand skips the layout assembly, the placeholder substitution, and the profile overlay, and produces a site that renders but is subtly wrong: the wrong preset, a stale `site-url`, or a `%%name%%` left in the manifest.
> If the script fails, fix the script or the environment and run it again.

## Decide the profile, the kind, and the shape

### Profile

| Profile     | When                                                                                     | What it adds                                                                                                                                     |
| ----------- | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `extension` | The repository publishes a Quarto extension: `_extensions/<name>/_extension.yml` exists. | Install commands pinned to the release tag, Quarto Wizard buttons, `_scripts/sync-extension.sh`, `preview.qmd`, and the Quarto mark as the icon. |
| `generic`   | Anything else: a package, a tool, a library, a dataset.                                  | The same chrome without any of the extension machinery, and no icon until the project has a mark.                                                |

The script detects the profile from `_extensions/`, so pass `--profile` only to override it.

### Kind and shape

The kind picks the atelier preset.
The shape picks the layout.
The script writes the preset to `docs/_brand.yml` and copies the layout from `assets/chrome/`.

| Kind       | Preset     | Choose it when                                      |
| ---------- | ---------- | --------------------------------------------------- |
| `software` | `terminal` | The project is code: a package, a tool, a library.  |
| `teaching` | `quarto`   | The project is a course, a workshop, or a tutorial. |
| `other`    | `default`  | The project is neither, for example a dataset.      |

| Shape       | Layout                                                                                                                           | Choose it when                                                                                           |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `flat`      | `chrome/sidebar.yml`: no navbar, and one docked sidebar with every page and the search.                                          | The site is one list of pages, read front to back.                                                       |
| `sectioned` | `chrome/navbar.yml`: a navbar with Home, Get started, Guides, Reference, Examples, and Changelog, and one shared docked sidebar. | The documentation has sections, each with its own page: a getting started page, guides, and a reference. |

A Quarto extension is always `software` and `flat`.
Do not ask the user about it, and do not pass `--kind` or `--shape`.
The script ignores `--kind` and `--shape` for an extension.

For any other repository, ask the user these two questions before you run the script.
The script never prompts: without the two flags it exits with 1 and names the missing flag.

1. What kind of project is this: `software`, `teaching`, or `other`?
2. What shape must the site have: `flat` (one list of pages) or `sectioned` (sections in a navbar)?

Give each question its choices with a recommendation.
Recommend `software` and `flat` for a package or a tool with a small amount of documentation.
Pass the two answers as `--kind` and `--shape`.

A `sectioned` site starts with one shared sidebar for the whole site, with the guides as a group.
A short section then reads in one flow.
If a page of Get started, Guides, or Reference grows long, split it into several pages.
Then give that section its own sidebar with page navigation.
Do not split a section before it needs it.

Each layout moves the search and the repository widget to a different place.
`references/chrome.md` explains why each key is set the way it is.
To change the shape later, edit `docs/_quarto.yml` against that reference.
Do not run the script again with `--force`: it overwrites the pages you wrote and `docs/_brand.yml`.

## Scaffold

```bash
${CLAUDE_SKILL_DIR}/scripts/scaffold-docs.sh \
  --path ../quarto-badge \
  --description "Inline status badges for Quarto documents." \
  --workflows
```

For a repository that is not an extension, add the answers to the two questions:

```bash
${CLAUDE_SKILL_DIR}/scripts/scaffold-docs.sh \
  --path ../my-package \
  --profile generic \
  --kind software \
  --shape sectioned \
  --description "A package that does one thing." \
  --workflows
```

| Option                    | Description                                                                                                                                                                                               |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `-p, --path`              | Repository root to scaffold into. Default: the current directory.                                                                                                                                         |
| `--kind`                  | `software`, `teaching`, or `other`. Picks the preset. Required for `generic`; ignored for `extension`.                                                                                                    |
| `--shape`                 | `flat` or `sectioned`. Picks the layout. Required for `generic`; ignored for `extension`.                                                                                                                 |
| `--profile`               | `extension` or `generic`. Default: detected from `_extensions/`.                                                                                                                                          |
| `-r, --repo`              | Repository as `owner/name`. Default: the `origin` remote.                                                                                                                                                 |
| `-t, --title`             | Site title. Default: the repository name, without a `quarto-` prefix, title-cased.                                                                                                                        |
| `-d, --description`       | One sentence describing the project. Pass it: it is the site's description tag and its Open Graph description, and the scaffold leaves a visible placeholder rather than inventing one.                   |
| `--author-url`            | Link on the author's name in the footer. Default: `$QUARTO_DOCS_AUTHOR_URL` or `https://github.com/<owner>`.                                                                                              |
| `-a, --author`            | Default: `git config user.name`.                                                                                                                                                                          |
| `-u, --site-url`          | Published URL. Default: `$QUARTO_DOCS_SITE_URL_BASE` or `https://<owner>.github.io`, then `/<name>`.                                                                                                                                                   |
| `--license`               | Licence named in the generated script headers. Default: `MIT License`.                                                                                                                                    |
| `--social-card`           | PNG to commit as the Open Graph card. For an extension the default is `<repo>.png` in `$QUARTO_DOCS_SOCIAL_CARDS_DIR`, when that variable is set and the file exists. Without a card, pre-render fetches GitHub's. |
| `--preview`               | Keep `preview.qmd`, rendered by `<name>-<FORMAT>`. Format and journal extensions only.                                                                                                                    |
| `-w, --workflows`         | Also write `.github/workflows/pages.yml` and `quarto-extensions-updates.yml`. Pass this unless the repository already has them.                                                                           |
| `--gallery` | Also write `docs/shashin.yml`, `docs/_scripts/capture.sh`, `docs/_scripts/render-samples.sh`, `docs/_samples/_quarto.yml` and `docs/assets/gallery/`, for a gallery of output screenshots. The `shashin` skill holds the pinned version and the capture steps. |
| `--gallery-only` | Retrofit the gallery files into an existing `docs/`, with no other change. A file that exists is kept. Pass `--site-url` or `--repo` for the URL path of the site. |
| `-k, --keep-placeholders` | Copy only, leaving `%%…%%` for a caller that substitutes them itself. A scaffolder that creates a whole repository uses it.                                                                                 |
| `-f, --force`             | Write into an existing `docs/`. Files with the same names are overwritten; nothing is deleted. A committed social card is kept, and `image-alt` resets to the AGENT GUIDELINES placeholder.               |
| `-N, --dry-run`           | Print what would happen.                                                                                                                                                                                  |

## Defaults from the environment

Three variables set the defaults that belong to one person rather than to the project.
A flag always wins over its variable.

| Variable                       | Sets                                                      | Default                                  |
| ------------------------------ | --------------------------------------------------------- | ---------------------------------------- |
| `QUARTO_DOCS_SITE_URL_BASE`    | The host part of the published URL, before `/<name>`.     | `https://<owner>.github.io`              |
| `QUARTO_DOCS_AUTHOR_URL`       | The link on the author's name in the footer.              | `https://github.com/<owner>`             |
| `QUARTO_DOCS_SOCIAL_CARDS_DIR` | A folder of `<repo>.png` cards, used for an extension.    | Unset, so GitHub's card is fetched.      |

Set them in the shell profile, or in the `env` block of the Claude Code settings, so that every run picks them up.

## Then write the pages

The scaffold produces a site that renders and says nothing.
Every page carries `AGENT GUIDELINES` HTML comments describing what belongs on it.
Read them, write the page from the project's own source, and delete the comments, including the ones in `_quarto.yml`.
Once a page is done, its `.qmd` file has no HTML comments left, `AGENT GUIDELINES` or otherwise.

Read `references/authoring.md` before writing: it covers what goes on each page, the table conventions, the shortcode escaping rules, and the failures that render green while being wrong.

The single most common mistake is writing the reference from a schema, a README, or memory.
Only the source says what the code does, and a page that disagrees with the code is worse than no page.

## Then verify

```bash
./docs/_scripts/sync-extension.sh   # extension profile only, before every render
quarto render docs
```

A page rendering is not evidence that anything worked.
`references/operations.md` carries the checks that read the rendered HTML for the effect itself, the `git status --ignored` check that catches files the commit is missing, and the deployment, retrofit and upgrade recipes.

## Reference files

| File                       | Read it when                                                                                             |
| -------------------------- | -------------------------------------------------------------------------------------------------------- |
| `references/chrome.md`     | Changing the preset, the layout, the version pill, the icons, the social card, or any `_quarto.yml` key. |
| `references/authoring.md`  | Writing or reviewing the pages themselves.                                                               |
| `references/operations.md` | Building, verifying, deploying, retrofitting onto an existing repository, or upgrading an existing site. |

## Assets

| Path                | Contents                                                                                                                                                     |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `assets/common/`    | Everything shared: the scripts and the 404 page. |
| `assets/chrome/`    | One complete `_quarto.yml` per shape, minus the `brand` and `format` blocks.                                                                                 |
| `assets/brand/`     | The `brand` and `format` block per profile, appended to the chosen layout. The preset goes in `docs/_brand.yml`.                                             |
| `assets/profiles/`  | The page templates and the profile-specific files, copied over `common/`. The extension profile holds the icons, the favicon, and the manifest.              |
| `assets/shapes/`    | The extra pages of a `sectioned` site: get started, guides, and a landing page.                                                                              |
| `assets/workflows/` | The Pages and Quarto Extensions Updates workflow callers.                                                                                                    |

The `atelier` extension is not under `assets/`. The scaffold copies it from `_extensions/atelier` of the quarto-atelier repository that holds this skill, so scaffolding needs no network and a new site starts on the version that the skill was released with. The extensions that atelier includes are described in `references/chrome.md`.
`quarto add` could not install them anyway: `docs/_quarto.yml` declares `project: type: atelier`, and `quarto add` builds a project context before installing, so it fails with `Unsupported project type atelier` until atelier is already on disk.

## Related skills

| Skill                       | Relationship                                                                       |
| --------------------------- | ---------------------------------------------------------------------------------- |
| `creating-quarto-extension` | Public skill (plugin `quarto-skills`): coding standards for the extension the site documents.                          |
| `brand-yml`                 | Writes the colours that go in the `_brand.yml` of the site.                        |
