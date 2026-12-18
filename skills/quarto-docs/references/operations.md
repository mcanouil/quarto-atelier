# Building, verifying, deploying, retrofitting, upgrading

## Contents

- [Building](#building)
- [Verifying](#verifying)
- [What Git must carry](#what-git-must-carry)
- [The extension under test](#the-extension-under-test)
- [Deployment](#deployment)
- [Retrofitting onto an existing repository](#retrofitting-onto-an-existing-repository)
- [Upgrading an existing site](#upgrading-an-existing-site)

## Building

```bash
./docs/_scripts/sync-extension.sh   # extension profile only
quarto preview docs                 # or: quarto render docs
```

The rendered site lands in `docs/_site/`, which is excluded from version control.

## Verifying

A page rendering is not evidence that anything worked.
Quarto reports a missing include as `FATAL`, renders the page anyway, and exits 0, and it says nothing at all about a card image that does not resolve.
Read the rendered HTML for the effect itself, not merely for the absence of an error.

```bash
grep -c 'id="navbar-tooltips"' docs/_site/index.html      # atelier scripts
grep -c '<meta name="description"' docs/_site/index.html  # social-metadata filter
grep -c 'iconify-icon' docs/_site/index.html              # footer glyphs
grep -c 'gitlink-widget' docs/_site/index.html            # repository widget
grep -c '{{< var' docs/_site/index.html                   # unexpanded variables, expect 0
grep -c "Shortcode .* not found" docs/_site/*.html        # unresolved extension, expect 0
grep -o 'edit/main/[^"]*' docs/_site/index.html | head -1 # expect edit/main/docs/index.qmd
```

The last one catches a missing `repo-subdir`.
The Quarto project root is `docs/`, so without it every "Edit this page" and "Report an issue" link on every page is built one directory too high and does not resolve.

Check the layout came out as asked, since a mistyped key leaves a site that renders without it:

```bash
grep -c 'class="navbar navbar-expand' docs/_site/index.html  # 0 for flat, 1 for sectioned
grep -c 'id="quarto-sidebar"' docs/_site/index.html          # 1 for both shapes
```

`id="quarto-header"` is not the test: Quarto emits the header element in every layout, including one with `navbar: false`, because the mobile bar lives there.

Check any asset the render generates as well: an artefact written under a dot directory inside `docs/_site/` survives the Actions Pages deployment, which serves the artifact verbatim, and would not survive a Jekyll-processed one.

## What Git must carry

A render works from the working tree; CI works from the checkout.

```bash
git status --ignored --porcelain -- docs | grep '^!!'
```

Only `_site`, `.quarto`, `_extensions/local/` (extension profile) should appear.
`assets/social/og-image.png` appears as well when the card is fetched; a committed card is not ignored.

> [!CAUTION]
> Trust the command above rather than reading the root `.gitignore` and reasoning about it.
> A rule there can drop files the vendored extensions ship, and Git reports nothing: the site still renders locally, from the untracked copies, and loses them in CI, where the Pages workflow renders a fresh checkout.
> Quarto then reports each missing partial as `FATAL`, renders the page anyway, and exits 0, so the step passes and the deploy goes ahead without them.
>
> The common case is already handled. A repository ignoring `*.html` would swallow the HTML partials atelier keeps under `html/scripts/`, and `docs/.gitignore` carries `!/_extensions/**/*.html` for exactly that; the deeper file wins, so the root needs no edit.
> A negation only works where no parent directory is excluded, which holds here because `*.html` matches files rather than directories.
>
> What is not handled is anything else a given root ignores, and one rule in particular: an unanchored `_quarto.yml`, meant for a generated file at the root, also matches `docs/_quarto.yml`, which is both the file the Pages workflow renders and the one `release.yml` reads to detect a documentation website at all.
> Anchor that rule to the root, and add a negation to `docs/.gitignore` for whatever else the command turns up.

A repository that is itself a Quarto template also needs `docs` in `.quartoignore`, or `quarto use template` copies the whole website into the new project.
Quarto's built-in `_extensions` exclude matches the repository root only, so `docs/_extensions/` is not covered by it.

## The extension under test

Extension profile only.

The website demonstrates the extension it documents, so that extension has to be resolvable from `docs/`.
`docs/_scripts/sync-extension.sh` copies it from the repository root into `docs/_extensions/local/<name>/`.
The `local` owner records where the copy came from, keeps it clear of the committed dependencies, and avoids a collision when the extension is named after its owner: `quarto-mcanouil` publishes an extension called `mcanouil`, which would otherwise be written straight over `docs/_extensions/mcanouil/` and destroy every dependency there.

The copy is gitignored; the repository root stays the single source of truth.

> [!CAUTION]
> A real copy is required.
> Quarto builds its extension registry while reading `_quarto.yml`, before any pre-render script runs, and it does not follow symlinks.
> An extension that is symlinked, or copied in by `pre-render`, has its shortcodes reported as `Shortcode '<name>' not found` and rendering as nothing.
> Filters and formats do resolve from a pre-render copy, because they resolve per file, but shortcodes do not, so do not rely on it.

The Pages workflow runs the sync before every render, guarded so a repository without the script is unaffected.

## Deployment

`.github/workflows/pages.yml` calls `mcanouil/quarto-workflows/.github/workflows/pages.yml`, which renders `docs/` from the latest version tag and deploys it to GitHub Pages.
Pull requests render their own head as a check without deploying.
A draft pull request renders nothing, which is why the calling workflow lists `ready_for_review` among its `pull_request` types: the default set fires nothing when a draft is lifted, and the render would otherwise wait for a further push.
A repository with no version tag renders the triggering ref instead, with a warning.

In an extension repository, `release.yml` calls the same workflow with the new tag once a release is created, and decides to do so from the presence of `docs/_quarto.yml`.
Nothing in the calling repository selects it, so a repository gains the behaviour by gaining the directory.

`.github/workflows/quarto-extensions-updates.yml` keeps the vendored dependencies current, through `mcanouil/quarto-extensions-updater`, with `scan-directories: docs`.

Pass `--workflows` to the scaffold to write both files, or copy them from `assets/workflows/`.

## Retrofitting onto an existing repository

Run the scaffold against the repository root; it creates `docs/` beside whatever is already there.

Beyond that, such a repository needs:

- `.github/workflows/pages.yml`, and `quarto-extensions-updates.yml`, neither of which predates the website. `--workflows` writes both.
- A `github-pages` environment that allows the branch `main` and the tags `[0-9]*` and `v[0-9]*`.
  GitHub creates the environment with the default branch only, and a deploy that runs on a version tag is then refused at the environment gate.
  The scaffold writes files only, so set the rules with `gh api`: `PUT /repos/<owner>/<repo>/environments/github-pages` with `deployment_branch_policy` set to `{"protected_branches": false, "custom_branch_policies": true}`, then one `POST .../deployment-branch-policies` for each rule, with `type` (`branch` or `tag`) and `name`.
- The `git status --ignored` check under [What Git must carry](#what-git-must-carry) run once, and a negation added for anything it turns up. An existing repository is where a stray ignore rule is most likely to be waiting.
- `README.md` cut back to a landing page, since the reference now lives on the website.
- Any deep link to a rendered artefact under the site's URL re-pointed. A repository that previously published something else to Pages loses that path.

An extension released before the website publishes its rendered `example.qmd` to Pages instead.
Adding `docs/` takes that URL over, so the rendered example stops being deployed and is attached to the release instead, and `example.qmd` or `template.qmd` is cut back to a short starting point.

## Upgrading an existing site

A site that an older scaffold made does not get the files that the scaffold added later.
An update of `mcanouil/atelier` alone does not add them.
For example, a site without the current `_scripts/pre-render.sh` and the `metadata-files` key shows no version pill beside the title.

Do not run the scaffold with `--force` on the site: it overwrites the pages and `_quarto.yml`.
Scaffold a throwaway copy, and copy only the files that the scaffold owns:

1. Clone the repository into a temporary directory, delete `docs/` there, and run the scaffold against the clone with the same `--repo` and `--profile`.
2. Copy these files from the clone into the site, when the clone has them:
   - `_scripts/pre-render.sh`, `_scripts/post-render.sh`, and `_scripts/sync-extension.sh`.
   - `.gitignore`.
   - `_extensions/README.md` and `assets/social/README.md`.
   - `_icons.yml`, `favicon.ico`, `site.webmanifest`, and `assets/icons/` (extension profile).
3. Do not copy the pages, `_brand.yml`, `assets/theme.scss`, or `assets/social/og-image.png`.
   They hold the content and the look of the site.
4. In `_quarto.yml`, add the keys of `assets/brand/<profile>.yml` that the site does not have.
   The usual case is `metadata-files`, with `_atelier-version.yml`, and `_icons.yml` for an extension.
5. Remove the vendored copy of each extension that atelier now bundles, and its entry in `filters`.
   `_extensions/README.md` lists the bundled extensions.
   Keep a `local/` copy that the site makes of the extension it publishes.
6. Render, run the checks of [Verifying](#verifying) and [What Git must carry](#what-git-must-carry), and make sure that the version pill shows beside the title.

If you update atelier with `quarto add`, add the `source` and `source-type` lines of the old `_extension.yml` back.
`quarto add` removes them, and the Quarto Extensions Updates workflow then no longer updates the extension.
