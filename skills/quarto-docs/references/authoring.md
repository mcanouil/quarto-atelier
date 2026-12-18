# Authoring the pages

The scaffold produces a site that renders and says nothing.
This is what to put on it.

## Contents

- [The pages](#the-pages)
- [Every page needs a description](#every-page-needs-a-description)
- [Tables](#tables)
- [Pages can configure extensions](#pages-can-configure-extensions)
- [Escaping shortcodes](#escaping-shortcodes)
- [Installs name a tag](#installs-name-a-tag)
- [Writing the reference](#writing-the-reference)
- [Agent guidelines](#agent-guidelines)

## The pages

| File               | Purpose                                                                                                                              |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| `index.qmd`        | The problem the project solves, how to get it, and the smallest thing that works. Readable in under a minute.                        |
| `get-started.qmd`  | Sectioned generic sites only. Install, the first working example, and where to go next.                                              |
| `guides/index.qmd` | Sectioned generic sites only. Opens the guides section, with one sentence for each guide.                                            |
| `reference.qmd`    | Everything the project exposes: options, arguments, commands, defaults.                                                              |
| `examples.qmd`     | Each feature at work, source alongside result.                                                                                       |
| `preview.qmd`      | Extension profile, format extensions only. A document rendered by the format the repository contributes, linked from `examples.qmd`. |
| `changelog.qmd`    | Generated from `CHANGELOG.md` by pre-render, removed by post-render, ignored by Git.                                                 |
| `404.qmd`          | The `.atelier-404` hero. Leave it alone.                                                                                             |

Add pages beyond these where the project needs them, and add them to the navigation in `_quarto.yml`: in the sidebar for either shape, and in the navbar as well for a `sectioned` site.

The homepage answers, in this order: what problem this solves, how it is installed, the smallest thing that works, and where to go next.
On a sectioned site, the homepage keeps the problem and the links, and the install steps and the first example go on `get-started.qmd`.
Open with the situation the reader is in, not with the project's name.

The homepage starts with an atelier hero, inside an `.atelier-landing` div: an eyebrow, the h1, a lead that repeats the `subtitle`, and two buttons.
In the extension profile, the hero also holds the install tabset, with a Terminal tab and a Quarto Wizard tab.

The examples page shows the project working rather than describing it again.
Where the site can produce the result itself, it should: an extension the site has loaded renders its own shortcodes, and a computation Quarto can run belongs in an executable cell, because neither can drift from what the code does.
Use realistic content rather than lorem ipsum: the reader is deciding whether this is the tool for their problem.

A `preview.qmd` in a non-HTML format cannot demonstrate everything the HTML pages can.
Pandoc's Typst writer ignores Div and Span attributes, so a filter driven by attributes shows nothing there, whatever the page claims.
Only `style` survives, through Quarto's `typst-css-property-processing` filter, and only for `color`, `background-color`, `font-family`, `font-size`, `font-weight`, and `font-style`.
Check the rendered artefact rather than assuming the attribute carried.

## Every page needs a description

Give every page a `description` or a `subtitle`.
Without one, the atelier social-metadata filter emits no description tag: `website.description` covers `og:description` but never reaches a Lua filter.

This is an `atelier-html` outcome, so it does not apply to a `preview.qmd` in another format; Quarto emits no `name="description"` for RevealJS at all.

The landing page also carries an `authors` block, as the atelier home page does.
The hero replaces the title block, so the block shows no byline on this page.
Add `orcid` and `url` from the user's identity notes, and leave them out when the author has neither: Quarto warns `Invalid URI` for anything that is not a real value.

## Tables

Every table carries a caption, and the caption carries `tbl-colwidths` whenever the columns hold different amounts of text.
Left to itself Quarto sizes columns from the widest cell, which gives a one-word `Type` column the same share as a `Description` column of full sentences, and wraps the prose into a narrow ribbon.

```markdown
| Option | Type | Required | Description |
| --- | --- | --- | --- |
| `key` | string | Yes | The identifier used as the first shortcode argument. |

: Badge configuration options. {.striped .hover tbl-colwidths="[15,10,10,65]"}
```

The values are percentages and are relative, so they should total 100.
`.striped` and `.hover` are Bootstrap classes, so a table on a RevealJS slide takes `tbl-colwidths` on its own.
As a starting point: a name or key column 15, a type 10 to 13, a yes or no 10, a default 10, and whatever is left to the description.
A table with no caption takes the attribute on its own: `: {tbl-colwidths="[70,30]"}`.

A caption and a set of widths are not enough on their own.
A table that collapses several cases into one row passes every mechanical check while carrying almost nothing: a platforms table listing five platforms in a single row has a caption, has widths summing to 100, and tells the reader none of the five reference forms.
One row per case the reader has to look up.

Any table of values for something that behaves differently across output formats carries a column saying where each value works, written from the format branches in the source rather than from a schema.
A schema is format-blind, so a reference written from it alone documents the HTML behaviour and presents it as universal.

Use Quarto callout divs for warnings and cautions, not bare bold text and not GitHub's `> [!WARNING]` syntax, which Quarto renders as a plain blockquote:

```markdown
::: {.callout-caution}
The caution text.
:::
```

## Pages can configure extensions

A page's front matter may carry an `extensions:` block.

Quarto merges it into the project's `extensions` mapping option by option.
A page declaring `extensions.anything.foo` keeps the site's `extensions.atelier` and `extensions.gitlink`, so the repository widget, `og:url`, and the canonical link stay.
Only the options the page names change.
This holds on the Quarto development build that atelier targets, checked with a page that set an option of another extension.

The generated `changelog.qmd` uses this: pre-render writes `extensions.gitlink.enabled: true` into its front matter, so the changelog turns references such as `#12` and `owner/repo#3` into links while every other page leaves prose alone.
Do not edit that block by hand, because the page is regenerated on every render.

Choose the site's own configuration so that every documented option is reachable in at least one rendered example.
An option that is present in `_quarto.yml` but shadowed by another key there is documented by a section that renders something else.

## Escaping shortcodes

Quarto expands shortcodes inside fenced code blocks, inline code, link targets, attributes, and HTML comments.

That is what makes `{{< var … >}}` work in an install command, and it is the same reason a reference page for a shortcode extension needs the escaped form, `{{{< … >}}}`, wherever it shows the call rather than the effect.
Left unescaped, the example on the page renders as the effect instead of the call.

An `AGENT GUIDELINES` comment is not a safe place to write an example either: a shortcode in a comment is a live call, and one naming a variable that does not exist warns on every render until the comment is deleted.

## Installs name a tag

The website is published from the latest release tag, so every install it offers has to name that tag as well.
An unpinned `quarto add owner/repo` gives the reader whatever is on the default branch, which is not what the page around it documents.

```markdown
quarto add {{< var extension.reference >}}

[Visual Studio Code](vscode://mcanouil.quarto-wizard/install?repo={{< var extension.wizard-reference >}}){title="Install {{< var extension.reference >}} in Visual Studio Code using the Quarto Wizard extension."}
```

`README.md` keeps a literal `owner/repo@version` instead: it is read on GitHub, never rendered by Quarto, and the release workflow rewrites it.

> [!NOTE]
> A page that renders with no variables file keeps the literal `{{< var … >}}` text rather than failing, so check the rendered HTML for it rather than trusting the render to complain.

A repository that ships a `template.qmd` supports two routes in, and `index.qmd` offers both: a `quarto use template` section first and a `quarto add` section after it, each with its own Quarto Wizard button group, `/use?repo=` under the first and `/install?repo=` under the second.
Starting from the template is the usual way in, but adding the format to a document that already exists is not an afterthought, and a reader on that path should not have to drop to the command line because only the other section has buttons.

`{{< var extension.reference >}}` covers the extension the site documents.
An install of a different extension is a judgement call: pin it if the page depends on a specific version, and leave it unpinned where the reader wants whatever is current, as when a superseded extension points at its replacement.
`_variables.yml` carries only this repository's version, so a tag written by hand for another repository is rewritten by nothing.

## Writing the reference

Write it from the source.
A schema, a README, or a sibling repository's page names the options; only the source says what the code does with them.

- A claim about CSS precedence, escaping, or warning behaviour has to be read out of the implementation and the stylesheet, not assumed.
- Document every shortcode, function, or command the project contributes. The manifest lists them; the scaffold has one section for the first, and a second is easily left unwritten.
- A format repository documents the defaults its `_extension.yml` sets. They are user-visible, they differ between repositories that otherwise look alike, and they are the first thing a page copied from a sibling gets wrong: a theme that turns the slide number, the menu, or the progress bar off, or that ships a `footer` naming the theme's author and licence rather than the reader's.
- Say so when the implementation cannot honour an option. A page that repeats a default the code never applies agrees with the schema and disagrees with the code, which is the failure this section exists to prevent. Write what it does today and report the gap; do not fix the code from inside a documentation change.
- Do not write a version number into prose that asserts currency. The release workflow rewrites `owner/repo@version` in `README.md`, `example.qmd`, and `template.qmd`, and `_variables.yml` carries the installable reference, but a bare "X is the current release" in a sentence is rewritten by nothing and is wrong at the next release.

## Agent guidelines

Each page carries HTML comments marked `AGENT GUIDELINES` describing what belongs on it.
Read them, write the page, then delete them.

When every guideline on a page is resolved, remove all HTML comments (`<!-- ... -->`) from the `.qmd` file, not only the ones marked `AGENT GUIDELINES`.
A finished page has no HTML comments.

Delete the scaffold's own commentary as well, where it describes a decision the finished site no longer faces: `docs/_quarto.yml` explains why `sponsor` is quoted, which describes a placeholder that is no longer in the file once substituted.

```bash
grep -rn 'AGENT GUIDELINES' docs              # nothing should be left
grep -rn '<!--' docs --include='*.qmd' --exclude-dir=_extensions   # nothing should be left
```
