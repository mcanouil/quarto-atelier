# Chrome: preset, layout, version pill, icons, and the social card

Everything in `docs/_quarto.yml`, and why each key is set the way it is.

## Contents

- [The two layouts](#the-two-layouts)
- [Extensions the website depends on](#extensions-the-website-depends-on)
- [The preset](#the-preset)
- [Icons](#icons)
- [The social card](#the-social-card)
- [Generated variables and the version pill](#generated-variables-and-the-version-pill)

## The two layouts

The shape picks the layout: `flat` copies `assets/chrome/sidebar.yml`, and `sectioned` copies `assets/chrome/navbar.yml`.
Each file is the whole of `_quarto.yml` except the `metadata-files`, `brand`, and `format` blocks, which come from `assets/brand/<profile>.yml`.
The brand file lists `_atelier-version.yml`, and `_icons.yml` as well for an extension, so no other site names it.
The two are concatenated by the scaffold, so a layout and a profile can change independently.

Everything outside the navigation is identical across the two: the pre- and post-render hooks, `repo-subdir: docs`, the `open-graph` and `twitter-card` blocks, the footer, and the `extensions` block.
Two keys differ.
`style-navbar-tools` is `false` in `sidebar.yml` and `true` in `navbar.yml`.
`project.resources` is in neither file: it lives in `profiles/extension/_icons.yml`, which only an extension site receives.
A Quarto extension always uses `sidebar.yml`.

### `sidebar` (shape `flat`)

`navbar: false`, and a docked, pinned sidebar carries the navigation and the search.

```yaml
search:
  location: sidebar
  type: textbox
navbar: false
sidebar:
  style: docked
  search: true
  pinned: true
  align: center
  collapse-level: 2
  tools:
    - href: "#gitlink-widget"
      text: "GitHub"
      icon: github
```

Atelier defaults the search to an overlay button in the navbar; with no navbar there is no button, so the search becomes a field in the sidebar.
Atelier repaints a docked sidebar from the chrome palette, which is why `sidebar.background` and `sidebar.foreground` are left out: neither has any effect on it.
The gitlink widget replaces the sidebar tool pointing at `#gitlink-widget`, so `style-navbar-tools` is `false`; there are no navbar tools to restyle.

> [!NOTE]
> Sidebar item labels are plain text, with no icon of any kind.
> Quarto expands no shortcode in a sidebar item's `text`, and writing the web component out instead does not stay in the sidebar: Quarto reuses the same string for the breadcrumbs and interpolates it without escaping, so the markup is drawn there too.
> Icons belong in the page footer, where the shortcode works.

### `navbar` (shape `sectioned`)

The navbar has one entry for each section: Home, Get started, Guides, Reference, Examples, and Changelog.
One docked sidebar lists every page of the site, with the guides as a group.
The navbar moves the reader between sections, and the sidebar moves the reader inside the site.

```yaml
navbar:
  pinned: true
  left:
    - href: index.qmd
      text: "Home"
    - href: get-started.qmd
      text: "Get started"
    - href: guides/index.qmd
      text: "Guides"
    - href: reference.qmd
      text: "Reference"
    - href: examples.qmd
      text: "Examples"
    - href: changelog.qmd
      text: "Changelog"
  right:
    - href: "#gitlink-widget"
      text: "GitHub"
      icon: github
sidebar:
  style: docked
  search: false
  collapse-level: 2
```

There is no `search` block: atelier's own default puts the search in the navbar as an overlay, so `sidebar.search` is `false`.
Two search fields on one page are a fault, not a convenience.
The widget mounts on the navbar item pointing at `#gitlink-widget`, and `style-navbar-tools: true` gives Quarto's search button and colour-scheme toggle the same bordered pill.

An iconify shortcode does expand in a navbar item's `text`, unlike in a sidebar item's, because the navbar has no breadcrumbs reusing the string.
The templates do not use this: a navbar that mixes glyph-and-word items with bare words looks like an accident.

The site starts with one shared sidebar, so a short section reads in one flow.
Split a section only when it needs it.
When a page of Get started, Guides, or Reference grows long, split it into several pages.
Then give that section its own sidebar with page navigation.

## Extensions the website depends on

Committed under `docs/_extensions/mcanouil/`, where the scaffold puts them.
They are managed by [Quarto Wizard](https://m.canouil.dev/quarto-wizard) and by the Quarto Extensions Updates workflow; never add or update them by hand with the Quarto CLI, which drops the `source` and `source-type` fields the updater reads.

| Extension        | Role                                                                                                                                                                                                                                                                                                                                            | Profile |
| ---------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------- |
| `quarto-atelier` | Project type, theme, 404 styling, accessibility scripts, social metadata, and the landing page classes. Copied from the quarto-atelier repository, and it includes the extensions under its `_extensions/mcanouil/` folder, such as code-window, gitlink and iconify, and runs their filters. | Both    |

The included extensions use the website configuration under `extensions:`: `gitlink` gives the repository widget, `iconify` gives the footer glyphs, and `code-window` frames every code block in a window, with its language once in the title bar and the `filename` as its name when a block has one.
Do not list them under `filters:`, and do not add a copy under `docs/_extensions/`, unless the site must run that copy.
When a page names a project copy in `filters`, atelier skips its bundled copy of the same extension, so only the project copy runs.
Their filters run in `atelier-html` only, so a `preview.qmd` in another format gets none of them.

The site keeps `gitlink` link rewriting off, apart from the generated changelog page, which turns it on in its own front matter so that issue and pull request references in entries become links.

> [!IMPORTANT]
> Configure `atelier-html`, never `html`.
> Declaring `format: html` replaces `atelier-html` rather than configuring it, and Quarto reports nothing: the theme, the bundled scripts, and the social-metadata filter are all dropped while the site still looks broadly right.

## The preset

The atelier preset is a Sass default set in `docs/_brand.yml`, which the scaffold writes from the kind:

```yaml
defaults:
  bootstrap:
    defaults:
      atelier-preset: terminal
```

| Kind       | Preset     |
| ---------- | ---------- |
| `software` | `terminal` |
| `teaching` | `quarto`   |
| `other`    | `default`  |

A Quarto extension is always `software`, so it always gets `terminal`.

Every profile points `_quarto.yml` at the file and lists the brand in both theme lists:

```yaml
brand: _brand.yml
format:
  atelier-html:
    theme:
      light:
        - brand
        - assets/theme.scss
      dark:
        - brand
        - assets/theme.scss
```

The `terminal` preset is dark in both bundles, so both lists are needed.
`assets/theme.scss` stays last in each list, so a repository can still override an accent.

To give a site its own colours, add them to the same `_brand.yml` and keep the `atelier-preset` default there.
The `brand-yml` skill writes the colour entries.

## Icons

Only an extension site has icons.
A generic site has no `favicon`, no icon keys under `extensions.atelier`, and no manifest, until it has a mark of its own.

The extension profile ships the icons in `assets/profiles/extension/`: `favicon.ico`, `site.webmanifest`, and `assets/icons/`.
Its `_icons.yml` holds the keys, and the extension brand file loads it through `metadata-files`.
The generic brand file does not list `_icons.yml`, so a generic site names no file that does not exist.

Atelier's `social-metadata.lua` emits the head tags that Quarto's website machinery leaves out.
Quarto's own `website.favicon` covers `rel="icon"` and nothing else, so the SVG icon, the Apple touch icon, and the manifest go through the extension instead:

```yaml
website:
  favicon: favicon.ico
extensions:
  atelier:
    icon: assets/icons/icon.svg
    apple-touch-icon: assets/icons/apple-touch-icon.png
    manifest: site.webmanifest
```

Every path is written relative to the site root and left that way.
Quarto's resource resolver rewrites every `link[href]` in the rendered page, prefixing the page's own offset, so adding a prefix here doubles it on any page below the root.

`_icons.yml` also lists `favicon.ico`, `site.webmanifest`, and `assets/icons/*.png` under `project.resources`.
Quarto copies only those globs plus whatever it finds behind an `href` or `src`, and the manifest names its icons in JSON, which is never scanned.
The social card is deliberately absent from that list: Quarto registers a project-relative image named under `website.open-graph` as a resource on its own.

No `theme-color` key is set: the filter falls back to the brand background of each mode, which is the colour the page is actually painted with.

The mark is Quarto's own quartered circle, taken as it stands.
Every extension site carries it, so the committed rasters are correct in a freshly scaffolded one and nothing has to be regenerated.
The rasters are flattened onto `#101216`, the background of the `terminal` preset, and `site.webmanifest` uses the same colour.
Quarto blue measures roughly 7.6 against it, so the silhouette survives at favicon size.
`docs/assets/icons/README.md` carries the `rsvg-convert` and `magick` commands; neither tool is a build dependency.

Replace `icon.svg` only when the project has a mark of its own, and regenerate all four rasters when you do, or the site ships a favicon that no longer matches the icon it serves.
Regenerate them too if the preset changes, because the flattened colour belongs to the preset.

## The social card

The card is declared inside `website.open-graph` and `website.twitter-card`, never as
`website.image`:

```yaml
website:
  open-graph:
    image: assets/social/og-image.png
    image-alt: "..."
  twitter-card:
    image: assets/social/og-image.png
    image-alt: "..."
```

Quarto harvests the first image on the page when nothing inside those blocks names one, and that
harvest beats `website.image`.
A page whose first inline image is a data URI therefore serves the data URI as `og:image`, joined
to the site URL, with no dimension tags and no alt text.
`website.image` appears to work only on a page that happens to carry no image at all, which is why
the fault hides.
The blocks merge with the ones the format declares, so `og:locale` survives.

The path is project-relative, with no leading slash.

There are two sources for the card.

A committed card is a PNG that the scaffold copies to `docs/assets/social/og-image.png`.
Pass it with `--social-card <path>`.
The scaffold exits with an error when that file is not a PNG.
For an extension the default is `<repo>.png` in the folder that `QUARTO_DOCS_SOCIAL_CARDS_DIR` names, when that variable is set and the file exists.
The profile `.gitignore` ships with an entry for the cached card, and the scaffold removes that entry when a card is committed.
A card that you add by hand to a fetched site needs the same entry removed from `docs/.gitignore`, or pre-render treats the file as a cache and fetches over it after a day.
The `--force` option keeps a committed card, and resets `image-alt` to the AGENT GUIDELINES placeholder.
When `docs/assets/social/og-image.png` exists and Git does not ignore it, `docs/_scripts/pre-render.sh` skips the GitHub fetch.
A copied card is therefore safe before the first commit.

When there is no committed card, the card is GitHub's own repository preview, from `https://opengraph.githubassets.com/1/<owner>/<repo>`.
The `.gitignore` entry for the cached file stays in place.
When `docs/_quarto.yml` names `assets/social/og-image.png` outside a comment, `docs/_scripts/pre-render.sh` fetches it into `docs/assets/social/og-image.png`, keeps whatever is cached when the fetch fails, and skips the fetch entirely while the cache is under a day old, because the endpoint rate-limits and a preview session re-runs the script on every full render.

The endpoint answers for public repositories only, and does not say so: for a repository that is private or does not exist it returns HTTP 200 with a generic Octocat placeholder rather than an error.
Pre-render therefore checks the picture as well as the status code.
The placeholder is 1200x630 where a real card is 1200x600, and the height sits in the PNG header at byte offset 20, which `od` reads without adding an image tool to the render.
A placeholder is treated exactly like a failed fetch, so it is never cached and never published: it carries none of the name, description, avatar, or counts that `image-alt` tells a screen reader are in the picture.

Pre-render also checks that a file arrived.
curl 8.18.0 exits 0 and writes no file when a `Retry-After` is longer than `--retry-max-time`.
A missing or empty file is therefore also a failed fetch.

A failure is fatal on the render that publishes, and only there.
Quarto reports a missing include as `FATAL` and then renders anyway, and says nothing at all about a card image that does not resolve, so a card that failed to arrive would otherwise reach the live site as an `og:image` pointing at a 404, behind a green check.
A local render and a pull request check both carry on with a warning, since neither deploys.

> [!IMPORTANT]
> Cache the card locally; do not point the `open-graph` image at the endpoint.
> Quarto measures a project-relative image to fill `og:image:width` and `og:image:height`, and returns no size at all for an absolute URL, then writes that absence over whatever the configuration set.
> A remote image therefore emits `og:image` with neither dimension tag, and every scraper has to download the image before it can lay the card out.

`image-alt` describes the card.
When the scaffold copies a card, it leaves a placeholder: describe the card that you copied.
When the card is fetched, the text describes GitHub's layout, so correct it if GitHub changes that layout.

## Generated variables and the version pill

In an extension repository, `docs/_scripts/pre-render.sh` writes `docs/_variables.yml`, and `post-render.sh` removes it.
Quarto re-reads the project configuration after pre-render, which is what makes a generated variables file work at all.
Any other repository gets no variables file from the script: the gitlink widget already links the repository, its issues and its releases.

The file holds one `extension` block, whose version comes from `_extensions/<name>/_extension.yml`, because the release workflow bumps that manifest:

```yaml
extension:
  name: "badge"
  repo: "mcanouil/quarto-badge"
  version: "1.2.0"
  reference: "mcanouil/quarto-badge@1.2.0"
  wizard-reference: "mcanouil%2Fquarto-badge%401.2.0"
```

`reference` is what a reader types; `wizard-reference` is the same string encoded for the `repo` query parameter of a Quarto Wizard URI.

Every site that has a version source also gets a version pill.
The same script writes `docs/_atelier-version.yml`, and `post-render.sh` removes it when its first line marks it as generated.
The version comes from the extension manifest for an extension, and from `CITATION.cff` for any other repository.
With no source, the script writes no file and prints an info line.

```yaml
extensions:
  atelier:
    version: "1.2.0"
```

Atelier shows `extensions.atelier.version` beside the site title: in the sidebar header for a `flat` site, and next to the brand in the navbar for a `sectioned` site.
Both brand files load the file through `metadata-files`, and Quarto merges it into the `extensions.atelier` block that `_quarto.yml` already sets.
A missing file is skipped, so a render with no version source still works.
A `{{< var extension.version >}}` shortcode does not work for this option, because atelier reads it as plain metadata and gets an empty value.
Whatever bumps the release version updates the manifest or `CITATION.cff`, so the version needs no bump of its own.
