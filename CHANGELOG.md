# Changelog

## Unreleased

- feat: Images on an Atelier HTML page open in a lightbox by default. An image inside a link keeps its link, and `lightbox: false` turns the lightbox off for a page or the whole site.
- feat: Atelier now embeds Checkin 0.3.0, which stays off until you set a relay. In workshop mode, the trainer sees the pages that each participant opened in every module and the objectives they ticked.
- feat: Equations written with `math: typst` can use imported packages and your own definitions, set with `math-preamble` under `extensions.typst-render`. Atelier now embeds Typst Render 0.24.0. (#281)
- feat: Set `embed: true` under `extensions.iconify` to put the SVG of each icon in the HTML page during the render, so that visitors send no request to the Iconify API. Atelier now embeds Iconify 4.4.1.
- feat: In a book or a website, the Veil state follows the reader to the other pages in the same browser tab. Atelier now embeds Veil 0.6.0.
- fix: The HTML theme compiles with the Sass compiler of Quarto 2, which has no `color.channel()` and no `focus-ring` mixin. The CSS on Quarto 1 does not change.
- fix: An `atelier-html` page with no `brand` key no longer stops Quarto 2 with the error `Q-14-1`.
- fix: The `og:url` filter finds `website.site-url` on Quarto 2, so there is no need to repeat it under `extensions.atelier.site-url`.
- fix: The HTML filters find the website, its title and its logos on Quarto 2.
- fix: In a Reveal.js deck, readers can reach the links of the transcript with Tab and Shift+Tab. Atelier now embeds A11y 0.4.4. (#281)
- fix: Your own SVG files stay in the icon cache folder of a Typst document, and a failed icon download is tried once for each render. (#281)
- fix: The `fetch-titles` option of Gitlink runs `curl` without a shell and reads only the pages of the platform. (#281)
- fix: Links are right for a repository with a dot in its name, such as `owner.github.io`, and for a GitLab subgroup. Before, the full remote address, with any credentials in it, could be written into the page. Atelier now embeds Gitlink 1.16.3.
- fix: The text of an Iconify preload file can no longer run as a script, and preloaded icons show without a request to the Iconify API.
- fix: Escaped text next to a colour stays as you wrote it, and a colour with spaces, such as `rgb( 1, 2, 3)`, no longer stops the render. Atelier now embeds Preview Colour 2.2.1.
- fix: Resume ignores a stored position that leads to another site. Atelier now embeds Remember 2.2.1.
- fix: A page stays complete when the `mobile-toc-close` text holds HTML. Atelier now embeds Mobile TOC 0.4.2.
- fix: When the Iconify API refuses a request because of its limit, the render stops the downloads and gives one warning with the time to wait. (#283)
- fix: In Word, coloured text keeps its links and formatting, and a coloured block shows its background and border. Atelier now embeds Highlight Text 3.1.5. (#283)
- fix: The footer of a website keeps its normal height. At the end of a page, the "Back to top" button stops above the footer and the previous and next links, so it covers none of them.
- fix: An Atelier HTML page or deck no longer stops Quarto 2 in the social metadata filter.
- fix: An Atelier deck no longer stops Quarto 2 with the error "attempt to compare userdata with number" on the slide level. A slide show also needs a fix in Quarto 2 itself.
- fix: An `atelier-html` page with a local `title-block-banner` image renders on Quarto 2. (#287)
- fix: On Quarto 2, the title block of an HTML page shows its authors, logo and corner motif, with the kicker and DOI escaped, and a book page lists its sections and names its title region. (#289)
- fix: A book takes its own title as the document title in Typst, so Quarto 2 no longer stops on a missing title. (#289)
- fix: On Quarto 2, an HTML page or deck has its colour tokens again, so the brand and preset colours apply. (#290)
- perf: A page with many words renders a little faster, because Gitlink checks fewer words and the embedded filters read the Quarto version once. (#281)

## 0.20.0 (2026-12-24)

- feat: The documentation and workshop templates, and the sites that the `quarto-docs` skill scaffolds, start with every top-level sidebar section collapsed (`collapse-level: 1`). (#246)
- feat: Set `margin-geometry` in the front matter of a PDF to keep Quarto's note column on every page. Atelier fills each key that you leave out.
- feat: In workshop mode, `.objectives` items with the same text share one tick on every page of the workshop, so a later list can repeat items of the full list. Readers lose the objectives that they ticked before this version, once.
- feat: In workshop mode, a "Reset progress" button at the end of the sidebar clears the saved progress of the reader, after a confirmation.
- feat: In a Reveal.js deck, a footer slot with a long text wraps onto a second line, and the logo stays clear of the text beside it.
- feat: In a Reveal.js deck, a wide table shrinks its text to fit the slide, and the logo and the footer text follow a dark background that you set yourself.
- feat: A wide table or a long line of code shows its scroll bar at all times in HTML.
- feat: Mermaid diagrams take their colours from the preset in HTML and Reveal.js.
- feat: In workshop mode, exercises are numbered with the session, such as 2.1, when the page sets one.
- fix: A code block with the `.visually-hidden` class no longer shows a Code Window title bar, so nothing of it shows on the page. Atelier now embeds Code Window 1.11.1. (#248)
- fix: On a page with a table of contents card, the title motif sits in the top right corner of the body column, so the card no longer covers it. (#247)
- fix: A Code Window that opens a callout no longer has extra space above its title bar. (#247)
- fix: When content covers the table of contents or the sidebar, the toggle that Quarto shows in its place keeps the gap under the header, with a border on all four sides. (#247)
- fix: On an about page, the title rule lines up with the title when the template centres it, and the motif no longer shows. (#247)
- fix: The sidebar of the workshop template no longer keeps an empty search box when the search moves to a navbar, so its contents start just under the header. (#247)
- fix: Callout borders, and the border of the announcement bar, now have a contrast of 3:1 or more against the page in HTML, Reveal.js and Typst, in both colour schemes.
- fix: The labels of a Mermaid diagram have a contrast of 4.5:1 on the page and on the node fill, and the node outline 3:1, in every preset and both colour schemes.
- fix: In the terminal preset, a minimal callout keeps the solid bar on its left side.
- fix: In the terminal preset, the closing links no longer show the "- " marker.
- fix: In HTML, the title of a theorem is in the accent colour and the title of a proof is muted, and the text of both stays in the body colour.
- fix: In a Reveal.js deck, a terminal block shows no line numbers unless the block sets `code-line-numbers`, and with them on the prompt follows the number. The three dots of its title bar are as wide as three dots.
- fix: In a Reveal.js deck, the footnotes of a slide have a contrast of 4.5:1 on a dark background.
- fix: In a Reveal.js deck, the markers of code annotations have a contrast of 4.5:1 on the code, and the popup of a note on a dark slide takes the dark colours.
- fix: In a Reveal.js deck, the veil panel opens above the footer row and uses the font of the preset.
- fix: In a Reveal.js deck, the table of contents leaves out the end matter slides and shows two columns above eight entries, so it no longer runs into the footer.
- fix: In a Reveal.js deck, a level-1 heading with content under it makes a content slide with a slide number, not a section slide.
- fix: In a Reveal.js deck, the funding, author contributions and citation slides keep the type size of the other slides, with a smaller body, and scroll when they are long.
- fix: In a Reveal.js deck, every content slide keeps a band at the bottom clear for the footer row.
- fix: In a Reveal.js deck, the title of a theorem is in the accent colour and the title of a proof is muted.
- fix: In a PDF, only the highlight marks that Atelier draws set the text colour, so a highlight from another source, such as a highlighted span on a dark page, keeps its own colour.
- fix: In a PDF, an icon takes the colour of the text by default, so it stays visible on a dark page.
- fix: In a PDF, inline code and a key written with the `kbd` shortcode have the same chip, and the colour swatch of a colour value sits inside the chip.
- fix: In a PDF, the bullets of a list use glyphs from the bundled fonts, so no glyph comes from a fallback font.
- fix: In a PDF, the title of a theorem is in the accent colour and the title of a proof is muted, and the text of both stays in the body colour.
- fix: In a PDF, a `::: {#refs}` div holds the bibliography under its own heading, and the bibliography is not printed again at the end. A PDF with no citation, counting `nocite` and the answers of a workshop, has no bibliography.
- fix: In a PDF with chapter dividers, the funding, the author contributions, the bibliography and the citation start a new page with no divider page. An unnumbered chapter keeps its divider.
- fix: In a PDF, a `<footer>` at the end of a block quote is the attribution of the quote, and it stays on the page of the last paragraph.
- fix: In a PDF, an image with a fixed width larger than the column, such as a Mermaid diagram, is scaled down to the column.
- fix: In a PDF, a code line with a long token, such as a URL or a path, wraps inside its code window and is no longer cut off.
- fix: In a Reveal.js deck with numbered sections, a slide that continues after `---` keeps the section number of the slide it continues, and the table of contents lists the section once. Atelier now embeds Cascade 2.2.1.
- fix: In a dark PDF, inline code no longer has a light box around it, and a code window with a long annotated line lays out in one pass, with its annotation marker on its line. Atelier now embeds Code Window 1.12.0.
- fix: In a PDF, margin content no longer narrows the whole document. A margin note, figure, table, caption, reference or citation sits beside its own paragraph, and the other paragraphs, the header and the footer keep the full width of the page. (#256)
- fix: The header and footer of a PDF page, and the rights line of the cover and of a chapter divider, keep the document margins when the document has margin content.
- fix: In a PDF, the `column-body-outset`, `column-page`, `column-page-inset`, `column-screen` and `column-screen-inset` classes, and their `-left` and `-right` forms, grow a block into the page margins by a share of the margin, and a block in a page column keeps its width.
- fix: In a Reveal.js deck, a long section heading wraps around the whole corner motif, so its second line no longer runs under the lowest dots of the terminal preset.
- fix: A PDF with a citation, a cross-reference or a footnote in a chapter heading now passes the PDF/UA-1 check. The page header shows the heading without them.
- fix: In a Reveal.js deck, a section heading followed by `---`, by speaker notes or by the end of the deck keeps the look of a section slide.
- fix: In a Reveal.js deck, the bibliography goes on a slide of its own, with or without a `#refs` div, so it no longer shrinks the section slide or the last content slide.
- fix: In a Reveal.js deck, no focus ring shows around a whole slide after the arrow keys go through a tabset. Links, tabs and buttons keep their ring.
- fix: In HTML, a display equation no longer shows a vertical scroll bar. A wide equation still scrolls sideways.
- fix: In every format, the author label of the title block sits as close to its value as the date and DOI labels do. In a PDF, there is also more space between the authors and the dates.
- fix: In workshop mode, only the first `.objectives` block of a page shows the page duration by default. A later block shows a duration only when it sets its own `duration`.
- fix: A citation entry for the page now reads the document `date` and follows the document language.
- fix: A preset colour that cannot reach the contrast goal now takes the closest colour in either direction.
- fix: A logo given as a URL gives a warning in a PDF instead of stopping in a filter error.
- fix: In a Typst book, an appendix is numbered with a letter, as in HTML.
- fix: In a PDF, affiliation URLs are links, wide tables no longer print over each other, and a list nested under a task keeps its bullets.
- fix: The focus ring keeps its contrast on coloured surfaces, and highlighted code lines stay marked in forced colours.
- fix: A numbered equation no longer makes a narrow or zoomed page scroll sideways.
- fix: A long cross-reference wraps on a narrow screen, and printed pages keep wide tables, closed callouts and hidden tabs.
- fix: In a German, French or Spanish deck, the skip link and the Reveal.js controls are in the language of the document.
- fix: In a report, a footnote in the first sentence of a chapter no longer prints twice.
- fix: Two authors with the same initials get their own column in the CRediT table.
- fix: A terminal block that sets `startFrom` keeps its prompt, and a slot set to `false` stays empty.
- fix: A long line of code scrolls instead of wrapping (`code-overflow: scroll`), so a wrapped line of a numbered block no longer loses its start.
- fix: A collapsed callout closes around its title, and figure captions are centred.
- fix: Printed pages keep banners, legends, numbers, exercises and the appendix readable, also from a dark page.
- fix: A website keeps no fixed header in a very short window, and navigation and footer links are at least 24 px targets.
- fix: On a narrow website, long titles fit, "Back to top" leaves the footer links clear, and about page blocks are in a landmark.
- fix: In workshop mode, the focus ring of an answer toggle is whole, and forced colours show the current contents entry and the read pages.
- fix: A website icon is declared with the type of its file.
- fix: In a PDF, inline code with a brand colour has one box, a table with no header has a plain first row, and a callout title on two lines stays above its body.
- fix: In a PDF, headings are numbered with figures at every level, workshop blocks in a layout sit side by side, the footer logo is 12 pt high, and affiliations show their department, city and country.
- fix: In HTML and Reveal.js, affiliations show their department, city and country.
- fix: In a Typst book, figures, tables, equations, callouts and theorems are numbered by chapter.
- fix: In a Reveal.js deck, a callout has a text size close to the slide text, forced colours show the chalkboard buttons, and a PDF export keeps the footer row clear and shows the whole of a title slide with a long title.
- fix: A Reveal.js deck whose footer leaves out the slide number now gives a warning.
- fix: In forced colours, the nodes and labels of a Mermaid diagram stay readable. Atelier now embeds Quarto Kit 0.1.2.
- fix: A document can replace the label of the workshop objectives.
- docs: Say how to give a Mermaid diagram dark colours in a dark PDF.
- style: In workshop mode, the text above the progress bar of the sidebar is centred, and the bar is in the middle of the sidebar.
- build: Atelier needs Quarto 1.12.4 or later, which is a pre-release until Quarto 1.12 is out.
  Quarto now names new-tab links and side column toggles itself, so the `atelier-opens-in-new-tab`, `kit-toc-title` and `kit-navigation-toggle` language keys are gone.

## 0.19.0 (2026-12-18)

- fix: Leave the back-to-top button of Quarto 1.13 alone, as it has its own keyboard handling. The Quarto 1.12 link still gets a tab stop. (#236)
- fix: Give a wide table in a Bootstrap `table-responsive` box the tab stop and name of a scroll box, and name a scrolling table box with no caption "Scrollable table", with no number that could repeat a Quarto table number. The `kit-table-scroll` language key replaces `atelier-table-scroll`. (#236)
- fix: Keep focus on a search result that you take from the search overlay, so the next Tab goes on from the result. Focus goes back to the search button only when you close the overlay.
- refactor: The row above the title, with the logo and the colour scheme toggle, now has the `kit-title-tools` class in place of `atelier-title-tools`. Update any site CSS that targets the old class. (#238)
- fix: The focus ring of a breadcrumb link in the phone bar is no longer cut at its top and bottom edges when the bar shows the version pill.
- fix: On a wide screen, the title text and the code tools button of a page with a table of contents end with the body column, so the table of contents card no longer covers them.
- fix: A click on the listing category title shows every item again, as in Quarto. The title keeps its tag and reads as a level 2 heading, the category list landmark takes the name of its title, and listing item titles read as the level after the page title on every page of a paged listing.
- feat: Ship the `quarto-docs` skill as a Claude Code plugin, `atelier`, that scaffolds a documentation website with the atelier version it was released with.

## 0.18.0 (2026-12-13)

- fix: On a site with a navbar, the sidebar logo link now has an accessible name when the logo comes from the brand. It takes the same label as the navbar logo link. (#233)
- feat: The new `$atelier-sidebar: page` Sass variable gives the sidebar and the table of contents card the colours of the page, so they follow the colour scheme when `$atelier-chrome` pins the navbar. The sidebar logo then follows the colour scheme too. (#232)
- fix: A project copy of typst-render that runs after Code Window now makes the render warn, and the reference says how to give the copy an earlier stage.

## 0.17.1 (2026-12-13)

- fix: An outline primary button now takes the accent text colour of the page, so it keeps 4.5:1 in dark mode with the `quarto` preset.
- fix: A website page with `title-block-style: none` now has one title block header, where Quarto used to add a second one with the same id.
- fix: A page rule such as `header#title-block-header { display: none; }` hides the title block again on a page with no side columns.
- fix: A brand chrome colour given as a brand colour name, such as `$dark`, `$light` or `$brand-orange`, now sets the chrome in each colour scheme, where Atelier used to warn and ignore it.
- fix: A brand `atelier-chrome-accent`, and with the `default` preset a pinned `atelier-chrome` palette, now also sets the chrome accent of a deck, as it does for the HTML navbar.

## 0.17.0 (2026-12-12)

### Breaking Changes

- feat: The `quarto` and `terminal` presets now take the colours of the shared preset files, so their page, chrome, accent, code and callout colours change in every format. A project `theme:` file that sets the Atelier preset or chrome Sass variables no longer changes those colours, so set them through brand or the extension options. The `quarto` preset now tints the chrome accent highlights at 12% in both schemes, so they are fainter in dark.
- feat: The author, CRediT, funding, citation and closing labels now come from the shared `kit-*` language keys, in English, French, German and Spanish. Rename `atelier-credit-*`, `atelier-funding-*`, `atelier-closing-*`, `atelier-colophon*` and the `atelier-author-*` keys other than `atelier-author-orcid` to their `kit-*` names in your `language` settings.
- feat: The closing, funding and CRediT sections now have the `kit-closing`, `kit-funding` and `kit-credit` classes in place of their `atelier-*` classes. A deck shows the funding, the CRediT table and the citation each on a slide of its own, before the closing slide.
- feat: The accessible names of footnote back-links and of the side column toggles now come from the shared `kit-footnote-back`, `kit-toc-title` and `kit-navigation-toggle` language keys. Rename `atelier-footnote-back` in your `language` settings, and set `kit-toc-title` or `kit-navigation-toggle` in place of the Quarto keys `toc-title-website` and `toggle-navigation` for these toggles.
- feat: The Typst chapter, part and chapter contents labels now come from the shared `kit-chapter`, `kit-part` and `kit-in-this-chapter` language keys. Rename `atelier-chapter`, `atelier-part` and `atelier-in-this-chapter` in your `language` settings, and drop `atelier-author-orcid`, which Atelier no longer reads.
- feat: The HTML title block now has the shared look: a gilded rule under the title, the corner motif of the preset on every page, the date and DOI groups in one row, the abstract in a tinted frame and the keywords as chips under their label. Set `extensions.atelier.title-block.rule` to `plain` or `none` for another rule, and `title-block.kicker` for a short text above the title. Author marks now show as signs with a legend, and the title block markup uses `kit-*` classes in place of the `atelier-*` ones.
- feat: A title banner set to `true` takes the ground gradient of the preset. A `title-block-banner` colour or image still sets the background of the title block, and `title-block-banner-color` sets its text colour.
- feat: The contents card and the code windows now read the shared `kit-toc-reading-time`, `kit-toc-copy-link`, `kit-toc-link-copied` and `kit-code-window` language keys. Rename the `atelier-toc-reading-time`, `atelier-toc-copy-link`, `atelier-toc-link-copied` and `atelier-code-window` keys in your `language` settings. A highlighted code line now has the `kit-line-highlight` class, and the language label of a code window the `kit-code-language` class.
- feat: The Reveal.js title slide now has the shared layout: the title, the subtitle, the authors, the dates, the duration and the copyright and licence line sit at the bottom left, a long title shrinks, and the slide has no footer, no slide number and no progress bar. The title, the logo, the rule under the title, the duration and the author photos change size, and the marks and the email of an author now come before the affiliations. The footer keeps its look and now fills three slots: the title, your `footer` text, and the copyright and licence, the slide number and the logo. The deck markup uses `kit-*` classes and states, such as `kit-title-slide`, `kit-section`, `kit-motif`, `kit-footer` and `kit-dark`, in place of the `atelier-*` ones.
- feat: The workshop blocks and the terminal block now come from the shared workshop model, with the same look. Their labels come from the shared `kit-ws-*`, `kit-terminal` and `kit-duration-*` language keys: rename `atelier-objectives-title` to `kit-ws-objectives`, and set `kit-ws-exercise`, `kit-ws-prerequisites`, `kit-ws-checkpoint`, `kit-ws-answer`, `kit-ws-answers`, `kit-ws-answer-page`, `kit-ws-duration`, `kit-terminal` and `kit-duration-*` in place of the old `atelier-*` keys. The blocks use `kit-ws-*` classes, the terminal block `kit-terminal`, and an objective box `data-kit-objective`, in place of the `atelier-*` names.
- feat: In a Typst handout, an `extensions.atelier.answers` value other than `end`, `inline` or `hide` now stops the render, where it used to warn and use `end`.

### Other Changes

- feat: Add an `enabled` option to each embedded extension with a filter or a plugin, so `enabled: false` turns one off for a page. The deck plugins codefrag and tabset now read their options from `revealjs-codefrag` and `revealjs-tabset`, and an old `extensions.codefrag` block gets a warning.
- build: Update the bundled typst-extras to 0.4.0, which adds the `math-alt-fallback` option for Typst formulas, and the vendored Lua modules to 2.19.0.
- feat: Each format now gets the shared `--kit-*` colour tokens, which the Atelier page, text, link, code and chrome colours read. A brand colour that falls under 4.5:1 is lifted to reach it, and the render log names the colour, its background and the new colour.
- feat: Atelier now checks the options under `extensions.atelier` against its new `_schema.yml` at each render, and warns about an unknown key or a value of the wrong type.
- feat: An author photo with no `photo-alt` and a logo with no alt text now give a warning, and both stay decorative.
- fix: A wrong preset or chrome value now stops the render with an `[atelier]` message, where it used to log an error and go on.
- fix: A `closing` key that Atelier does not know now stops the render with the list of the keys it accepts.
- fix: A `logo` file that Atelier cannot open now stops the render with an `[atelier]` message that names the file, where the page used to show a broken image.
- feat: A figure or an image with no alt text now gives an `[atelier]` warning that names it.
- fix: A Typst task list now builds under PDF/UA-1. Each box is drawn with an alternative text that gives its state, in place of the ballot box glyph that the fonts lack.
- fix: A Typst formula with no alt text now takes its TeX source as alternative text, so a document with maths passes PDF/UA-1.
- fix: A Typst document with no title now stops before Typst runs, with a message that says to set `title`.
- feat: Set how deep the Typst chapter contents go with `extensions.atelier.chapter-toc-depth`, which counts levels under the chapter and is 2 by default.
- fix: The Typst running header now names the chapter that the page starts in, so a page where a chapter starts below the top still shows the chapter before it.
- fix: With `chapter-contents` on and `dividers` off, each Typst chapter starts on a new page again.
- feat: The Typst title block, cover, contents, dividers and closing page now come from the shared page parts, with the same look.
- fix: A Typst callout now finds its type through the shared callout marker, so tagged callouts keep their type.
- style: The `dots` motif of the `terminal` preset now uses the shared geometry, so its dots move slightly in Typst and in the HTML and deck masks.
- feat: The exercises of a page are now numbered, and each answer shows the number of its exercise, as in "Exercise 1 · Add a page" and "Answer 1 · Hint". When an exercise has more than one answer, each answer adds its position, as in "Answer 1.1" and "Answer 1.2".
- feat: A citation of an answer, such as `@ans-hint` or `@sol-hint`, now links to the answer in HTML, Reveal.js and Typst.
- fix: An `.answer` div with a `sol-` identifier now stays an answer, where Quarto used to turn it into a solution.
- feat: A block `duration` that is not a duration now shows as written, with a warning, where Atelier used to leave it out.
- fix: A page with `title-block-style: none` now gets the plain title block of Pandoc, as in Quarto, in place of the Atelier title block.
- feat: In a Quarto book with `chapter-contents` on, the title block of each HTML chapter and appendix page lists the sections of the page under "In this chapter", to `chapter-toc-depth`.
- fix: Body links now take the Atelier link colour, lifted for contrast, and a brand `typography.link.color` sets it in both schemes, so a brand primary that is too light or too dark for the page no longer leaves body links under 4.5:1.
- fix: The accent ink on its soft fill, as in the objectives label of a workshop and the home link of the 404 page, now keeps 4.6:1.
- fix: A workshop block body that starts with a heading no longer becomes a section in Reveal.js, so links to a slide no longer land on the wrong slide.
- fix: A level-1 heading inside a container, or in the closing text of a Typst report, now takes no chapter number and no contents entry, and the later chapters keep their numbers.
- build: Update the embedded revealjs-a11y to 0.4.1, so a vertical stack of slides and its first slide no longer share one landmark name.
- feat: Set the header and footer slots of a PDF, and the footer slots of a deck, with `extensions.atelier.header` and `footer`. A slot takes text, a field such as `title`, `page`, `speaker`, `event` or `session`, or a list of fields. The new `event` and `session` options also give the kicker of the title slide of a deck.
- fix: A Typst cell that `typst-render` turns into a figure is no longer wrapped in an empty code window, in HTML and in Typst.
- feat: Labels are now available in German and Spanish, in addition to English and French.
- feat: When no slot names `page` and the centre slot of the footer is empty, the Typst page number now goes in that slot, on the same line as the rest of the footer, and no longer on a line below it.
- fix: Dates on the later pages of a paginated listing, and in its search results, now show their ordinal suffix as a superscript, as on the first page. (#227)
- feat: Include the clip extension, so the `{{< clip >}}` shortcode adds a short, silent and accessible video clip, with its cover image in formats without video. (#228)

## 0.16.2 (2026-12-01)

- fix: A Reveal.js deck now shows each code annotation as a tooltip on its marker, in place of the list under the code, and highlight steps open their notes one by one. The code of earlier steps no longer shows through the current step. (#200)
- fix: Code and terminal window titles no longer move while a page loads. The page now preloads the monospace font of the preset, and a brand monospace font replaces that preload. (#201)
- fix: A Reveal.js deck now warns about a tabset attribute with a wrong value, such as a `tab-active` that is not a whole number.

## 0.16.1 (2026-11-30)

- fix: A Reveal.js deck in a subfolder of a website now shows the brand logo on its title slide and in its footer. (#194)
- fix: A hero image goes below the text only when it is at least 1.7 times as wide as it is high, so a 16:10 screenshot stays beside the text and fills its column. (#195)
- fix: A sidebar with a logo shows the site title and the version pill under the logo again. (#195)
- fix: The format, notebook and code links in the table of contents no longer have a vertical rule beside them. Other Links now gets the same spacing and hover colour as the other link lists. (#196)
- fix: A hovered table of contents entry, action or format link is now underlined and keeps its contrast in every preset, so it no longer disappears in the `quarto` preset in light mode. (#197)

## 0.16.0 (2026-11-30)

- feat: Run the embedded extensions in Typst and Reveal.js as well as HTML, so the `iconify` shortcode no longer fails in Typst. (#145)
- feat: Embed the cascade, codefrag, tabset, a11y, typst-render, typst-extras and portable-links extensions. (#145)
- fix: A `body-bg` brand default that is a Sass expression, such as `$gray-100`, no longer goes into the `theme-color` tags. (#146)
- feat: The answers of a Reveal.js deck go into the veil group `answers`, so the reader can hide or show them. (#147)
- fix: A floating sidebar now keeps the same gap as the table of contents card, under the header, under the title banner and above the footer, so its rounded corners stay visible. (#149)
- feat: Add the `atelier-typst` format, one PDF document type with the colours, fonts and highlighting of the site, tagged for PDF/UA-1. (#148)
- feat: Turn on a cover, a contents page, chapter dividers, chapter contents and a closing page with five Typst switches under `extensions.atelier`. (#148)
- feat: A Typst handout shows the workshop blocks and puts the answers at the end, inline, or nowhere, with `extensions.atelier.answers`. (#148)
- feat: Add the `atelier-revealjs` format, a 1280x720 deck with the colours, fonts and highlighting of the site, light or dark with `brand-mode: dark`. (#150)
- feat: A deck turns each level-1 heading into a section slide, gives slides with the `.dark` class the dark colours, and puts the title and the slide number in its footer. (#150)
- feat: A deck shows the workshop blocks, and its answers start hidden in the veil group `answers`, which Atelier declares. In workshop mode, it also shows the session duration. (#150)
- feat: Add the `.prerequisites` and `.checkpoint` workshop blocks, with a label, an icon and an optional duration, in HTML, Typst and Reveal.js. (#151)
- feat: `extensions.atelier.closing` ends the page, the handout or the deck with a thank-you, links and the licence, and a deck that cites sources gets a references slide before it. (#151)
- feat: A CRediT table shows the contribution roles of the authors, from the `roles` field of `author`, at the end of a handout or a deck and on the page that sets the closing. (#151)
- feat: The title block, the title slide and the section slides show the motif of the preset: steps, quadrants or dots. (#151)
- fix: The entries of a bibliography that Quarto marks as a list keep their list item role, so screen readers announce the list again. (#151)
- feat: The workshop and documentation templates offer the PDF and the slide deck on their home page, with the link change of the PDF and the deck off until you set `website.site-url`. (#152)
- docs: Add a page on the `atelier-typst` and `atelier-revealjs` formats, and document the prerequisites, checkpoint, author block, closing, CRediT table and motifs. (#152)
- feat: The title slide of a deck shows only your `footer` text at the bottom, and the title and section slides show no slide number. (#154)
- feat: A standalone HTML document shows its logo above the title, from the front matter or the brand. (#156)
- fix: Both images of a light and dark navbar or sidebar logo get the `logo-alt` text, and a chrome that keeps one tone shows the logo image of that tone. (#156)
- feat: Each PDF page shows a header with the title and the chapter, and a footer with the affiliation, the copyright and licence, the logo, and the page number. (#157)
- feat: The PDF takes its logo from the front matter or the brand, and uses the dark image on a dark page, and treats a logo with no alt text as decorative, so the PDF/UA-1 build does not stop on it. (#157)
- feat: A deck shows its logo above the title of the title slide and at the right end of the bottom row, with the dark image on dark slides. (#159)
- feat: The closing takes your own text or file, and shows the copyright and the licence of the document, each of which you can hide. (#161)
- feat: The workshop blocks, the author block, the closing and the CRediT table work in documentation mode too. Workshop mode now sets the workshop labels, the page duration and the course chrome. (#171)
- feat: The solution block is now `.answer`, with `extensions.atelier.answers` and the veil group `answers`. `.solution` is Quarto's own block again, in every mode. (#171)
- feat: The language keys `atelier-solution-summary`, `atelier-solution-title`, `atelier-solution-page` and `atelier-solutions-title` are now `atelier-answer-summary`, `atelier-answer-title`, `atelier-answer-page` and `atelier-answers-title`. Rename them where you override them. (#171)
- feat: The title block shows the same author details in HTML, the PDF and the deck: photo, degrees, ORCID, email, affiliations under each author, and visible text for corresponding, equal contribution and deceased. (#171)
- feat: Author photos use the native author keys `photo` and `photo-alt`. (#171)
- feat: The end matter has one order in HTML and the PDF: closing, funding, CRediT, references, licence and copyright, then citation. The deck keeps its closing slide last, with the references slide before it. (#171)
- feat: Atelier shows the native Quarto `funding` key in every format. On a website or in a book, the funding shows only on the page that sets the closing, as the CRediT table does. (#171, #172)
- feat: The PDF shows the citation of the document after the references when `citation` is set. (#171)
- feat: Text wraps around the shape of the motif in HTML and the deck, and the PDF title keeps clear of it. (#171)
- feat: The block icons, the block corners and the checkpoint bar are the same in HTML, the PDF and the deck. (#171)
- feat: The terminal block shows the prompt colour, the muted output and grey title dots in the PDF and the deck too. (#171)
- feat: The terminal preset decoration shows in the PDF and the deck too, and `atelier-terminal-decoration: false` turns it off everywhere. (#171)
- feat: The HTML title logo shows without JavaScript. (#171)
- feat: The deck bottom row shows the copyright and the licence, keeps the slide number in the row with a logo, and puts every item on one centre line. (#171)
- fix: The callout label sits on the centre of its icon. (#171)
- fix: Update the embedded offset-headings to 0.6.1 and code-window to 1.10.2, so a heading without `offset-headings-by` no longer leaks the offset attributes, and a Typst code block that shows annotation markers no longer breaks the compile.
- feat: A heading deeper than the sixth level shows as bold body text in HTML and the PDF, with no number and no entry in the table of contents. (#173)
- feat: A landing page card has an ink border, and shows an offset shadow in the accent colour and moves up and to the left on hover and on focus. The cards of a grid listing do the same. (#175)
- feat: Add the `.framed` modifier for `.atelier-hero-figure`, which draws a page screenshot in an ink frame with an offset shadow and a small tilt. (#175)
- refactor: Remove the `.gradient` modifier of the hero and its Sass variables, so a hero title is plain text. Remove the class from your pages. (#175)
- feat: The default preset sets Atkinson Hyperlegible Next for text and headings and Atkinson Hyperlegible Mono for code, in HTML, Reveal.js and Typst. (#176)
- feat: The quarto preset sets Atkinson Hyperlegible Next for text, Fraunces for headings and Atkinson Hyperlegible Mono for code, in HTML, Reveal.js and Typst. (#176)
- feat: A brand that sets `typography.base` and no `typography.headings` gives the headings the base font, in every preset and format. (#176)
- fix: On a page with no navbar, the colour scheme toggle now sits in a row above the title, so it no longer covers the corner motif on narrow screens. (#177)
- fix: Each HTML page preloads the text font of its preset, so the header and the page content no longer move when the font arrives. (#178)
- build: Update the embedded extensions to their latest releases and the vendored Lua modules to 2.14.0.
- fix: The `og:url` of a page uses `website.site-url` when `extensions.atelier.site-url` is not set, so the YAML anchor is no longer needed. (#185)
- fix: A brand with no dark mode now gives the dark scheme its colours as well as its defaults. (#185)
- fix: The focus ring on the footer, the floating sidebar and the title banner, and the links on a banner hero, a striped or hovered table row and a card header, now keep their contrast in every preset and chrome colour. (#186)
- fix: A page with a dark paper now prints in dark ink on white paper. (#186)
- fix: A navbar dropdown stays inside a 320 px viewport, a docked sidebar link changes colour on keyboard focus, and the announcement action gets its fill on keyboard focus. (#186)
- fix: The icon-only tools of the navbar get a tooltip, and the " (opens in a new tab)" text of an icon-only link follows the page language. (#186)
- fix: The gitlink menu in the tools row of a sidebar no longer has a shadow. (#189)
- fix: A terminal block on a light page prints in dark ink on white paper, as it does on a dark page. (#189)
- fix: The motif on the title and section pages of a deck exported to PDF no longer has a thin line along the edge of its box. (#189)
- fix: The skip link of a deck stays inside a narrow window when it has the focus. (#189)

## 0.15.3 (2026-11-23)

- fix: A page that has no navbar link of its own now marks the navbar menu that holds it, or else the navbar tab of its sidebar section, in place of the first tab of the navbar.
  On a site with one sidebar, a page in a section with no tab marks no tab.

## 0.15.2 (2026-11-23)

- fix: The page content no longer jumps down when the reading bar or the workshop bar appears.
  The bar frame shows from the first paint, and its text fades in. (#135)
- fix: On a phone, the reading bar and the workshop bar stay on one line, with the page title only and Previous and Next shown as arrows. (#135)
- fix: The course steps, the course summary and the table of contents keep their place while a page loads, and assistive technology gets their final state from the start. (#136)
- fix: The sidebar search box and the sidebar version pill no longer push the sidebar down after the page appears. (#136)
- fix: The table of contents card shows the reading time and the updated date on separate lines. (#136)
- fix: Update the embedded gitlink extension to 1.14.1, so the repository pill in a sidebar next to a navbar keeps the height of the tools row while it loads. (#136)
- fix: On a page with a title banner, the sidebar now starts at the bottom of the banner, with no empty strip between them. (#137)
- fix: On a phone, a site with a sidebar and no navbar shows the version pill in the top bar, so the version stays visible when the sidebar is closed. (#138)
- fix: On a phone, a site with a sidebar, no navbar and a version shortens the parent breadcrumbs in the top bar before the current page name, and each breadcrumb or page title there shows its full text as a tooltip. (#139)
- fix: A `.terminal` block with `filename=""` now keeps its title bar with no name, as it does in Quarto and Code Window, instead of showing "Terminal". (#141)

## 0.15.1 (2026-11-20)

- fix: The navbar now marks the tab of the page you're on, instead of "Home" on every page of a site with one sidebar. (#133)
- fix: The page content no longer jumps down after a page loads with a navbar, an announcement bar, or code blocks. (#133)
- fix: On a phone, the repository pill in the navbar shows only its icon, with the star and fork counts in its menu, so the navbar keeps its height while the page loads. (#133)

## 0.15.0 (2026-11-19)

- feat: Show every code block in a code window, with its language once in the title bar.
  Set `extensions.code-window.auto-filename: false` to frame only blocks with a `filename`. (#131)
- fix: A code window no longer shows `default` as the language of code that Quarto does not highlight. (#131)

## 0.14.0 (2026-11-19)

- feat: Show the version as a pill in the sidebar header of a site with no navbar, with the title, the version and the search field centred.
  Set `sidebar.alignment: right` to align them to the right. (#129)
- fix: The navbar no longer leaves an empty band above the page when it hides on scroll. (#128)

## 0.13.0 (2026-11-18)

- fix: The embedded filters of an extension no longer run when your project has its own copy of it and names that copy in `filters`, so only your copy runs. (#119)
- fix: A hero image that is at least 1.5 times as wide as it is high goes below the text, at the full width of the hero, so the text of a social card stays readable. (#120)
- fix: The `theme-color` tag of each colour scheme now matches the background that the page is painted with, including the `terminal` and `quarto` presets, a brand `body-bg` default, and the Atelier dark page. (#121)
- fix: Give every code block the same frame under the terminal preset.
  A Code Window, a plain `pre`, and the BibTeX block now use the control border like a highlighted block. (#122)
- fix: Keep the copy button inside the frame of an annotated code block of one line. (#122)
- fix: Remove the empty band below the code of a `filename` block in a titled callout. (#122)
- docs: Add a gallery page with screenshots and live demo sites of each layout and mode, and replace the example workshop pages with the workshop demo. (#123)
- docs: Open the screenshots of the documentation site in a lightbox, with the light and dark screenshot of each layout and preset in one group. (#124)
- fix: A render now warns when your project has its own copy of iconify that `filters` does not name, because the shortcode of your copy then runs with the embedded filter.
  Name your copy in `filters`. (#125)

## 0.12.0 (2026-11-16)

### Breaking Changes

- build: Atelier needs Quarto 1.12.1 or later, which is a pre-release until Quarto 1.12 is out.
  Older releases drop the project's `extensions` options on a page that sets its own, which breaks workshop mode, and draw the announcement dismiss control so that the keyboard cannot reach it. (#79, #108)
- feat: If your project has its own copy of div-reuse, highlight-text, offset-headings, preview-colour, prism or remember, remove it and its `filters` entry. Otherwise both copies run. (#101)
- feat: If your project has its own copy of veil, remove it and its `filters` entry. Otherwise both copies run. (#113)

### New Features

- feat: Derive the page surfaces, muted text, and accent inks from `_brand.yml` in each colour scheme, held to WCAG AA.
  Use `color.secondary` for muted text when the brand sets it. (#76)
- feat: Split the navbar into two rows, with the brand, the `extensions: atelier: version` pill, the search pill with its keyboard shortcut, and the tools on top, and the section tabs below.
  The current tab has a 3 px accent underline, and Quarto's `search-label` language key sets the search label. (#76)
- feat: Restyle the docked sidebar with the brand, search, and tools on top and filled section headers.
  The current page sits on a tinted band with a 3 px accent marker. (#76)
- feat: Show the table of contents as a card with the reading time, the modified date, and a tinted current entry.
  The repository actions gain a "Copy link" button, and the `atelier-toc-*` language keys set the labels. (#76)
- feat: Draw callouts as a tinted outline with the title set into the top border as an upper-case label.
  `appearance="minimal"` gives a dashed outline. (#76)
- feat: Lay out the title block with authors and affiliations in two columns and the dates and DOI in one strip.
  The abstract takes the callout frame, and categories and keywords are chips. (#76)
- feat: Show the language beside the file name of a code window and keep the copy button visible.
  Lines named in `code-window-lines` or `code-line-numbers` get a tinted band and an accent marker. (#76)
- feat: Restyle the announcement bar with a faint tint of its type that follows the colour scheme, an upper-case type label, and a rule below.
  The `atelier-announcement-*` language keys set the label text. (#76)
- feat: Restyle the default listing, its categories, its filter and sort controls, and its pagination from the brand. (#77)
- feat: Restyle grid listing cards with an accent border and a small lift on hover or keyboard focus, and give listing tables and tables in the text one style. (#77)
- feat: Put the title banner on the chrome surface with its breadcrumbs, and restyle figure captions, keyboard keys, margin notes, and shaded columns from the brand. (#77)
- feat: Restyle cross-reference and footnote popups, the code tools menu, and the search results on one surface from the brand. (#77)
- feat: Restyle the appendix as labelled groups with the BibTeX entry in a code block, lay the footer out in three aligned columns, and restyle notebook links and the reader toggle from the brand. (#77)
- feat: Restyle the floating sidebar, the narrow-screen sidebar toggle and backdrop, and the lightbox overlay from the brand, and fit SVG images to the screen in the lightbox. (#77)
- feat: Restyle the five about page templates from the brand, with link buttons held to 4.5:1. (#77)
- feat: Add the `extensions: atelier: mode: workshop` option, set once in `_quarto.yml`, the `extensions: atelier: duration` page option, and `extensions: atelier: sidebars`, which lists the workshop sidebars through a YAML alias.
  Workshop pages label the title block "Instructor", "Session", and "Materials updated", and the `atelier-workshop-*` language keys change that text. (#78)
- feat: Show a bar at the top of the content in the sidebar-only layout, with the section and page, previous and next links, and "Page n of m".
  In workshop mode, it shows "Module n of m" and a session timer that can be paused. (#78)
- feat: In workshop mode with a navbar, add a module row under the navbar with the breadcrumb, the timer, previous and next links, and the module progress. (#78)
- feat: In workshop mode, show the sidebar as numbered modules with their durations, the completed modules ticked, and a summary with the module position and the total time. (#78)
- feat: In workshop mode, show the table of contents with a dot for each section, filled once read, and a ring with the share of the module read. (#78)
- feat: In workshop mode, turn `.objectives` divs into a list of checkboxes that the browser remembers, `.exercise` divs into a block with a title and an optional `duration`, and `.solution` divs into a closed disclosure. (#78)
- feat: Draw a code block with the `.terminal` class as a dark terminal in both colour schemes, with a `$` prompt before each command that screen readers and the copy button skip. (#78)
- feat: Add two starter templates, one for documentation with a navbar and one for a workshop with the sidebar only.
  Install Atelier with `quarto add`, then run `quarto use template mcanouil/quarto-atelier/templates/<name>`. (#79)
- feat: Show an arrow on every popup and navbar tooltip, joined to the popup border. (#87)
- feat: Add the `default`, `quarto`, and `terminal` presets, chosen with `atelier-preset` in `_brand.yml`.
  Each preset has its own highlighting themes that hold every token to WCAG AA. (#96)
- feat: Show the table of contents in a bottom sheet on narrow screens. (#100)
- feat: Include the div-reuse, highlight-text, offset-headings, preview-colour, prism and remember extensions, styled from the page theme.
  remember offers to resume in a banner below the page title, and not on the home page or the 404 page. (#101)
- feat: Ship the interface text in English and in French, in `_language.yml` and `_language-fr.yml`, so a site with `lang: fr` is in French with no extra setup.
  The scripts now take their text from `language` keys too, and Atelier uses Quarto's own key wherever Quarto has one. (#109)
- feat: Include the veil extension, so readers can show or hide content by group from a button on the page.
  It needs no options, and its panel is in English or French to match the page. (#113)

### Bug Fixes

- fix: Mark the announcement bar as a landmark, and move the focus to the next control when you dismiss the bar. (#76)
- fix: Map the `color.palette` names `blue`, `green`, `red`, `orange`, and `yellow` to the Bootstrap colours for every brand, not only for a brand with `defaults.bootstrap`.
  The callouts and the theme colours that Bootstrap derives from them follow the palette. (#76)
- fix: Keep the "Back to home" link of the 404 page readable when the primary colour is very pale or very deep. (#76)
- fix: Hold content and breadcrumb links to 4.5:1 on the page, so that a pale or deep primary colour stays readable. (#77)
- fix: Report an unreadable search options block in the console instead of hiding it. (#77)
- fix: Paint heading rules, form controls, and the remaining Bootstrap greys from the brand. (#77)
- fix: Give the listing filter and sort controls visible labels, and mark the current page and the active category for screen readers. (#77)
- fix: Paint the listing filter icon from the brand, so that it stays readable in dark mode.
  A site with a listing keeps the brand border colour instead of a Bootstrap grey. (#77)
- fix: Let the keyboard reach the sort headers of a table listing, and announce the sorted column. (#77)
- fix: Mark the current page in the breadcrumbs for screen readers. (#77)
- fix: Hide the empty metadata strip of a title block, and leave it out of the page landmarks. (#77)
- fix: Draw code annotation markers on the accent with readable text, in place of Quarto's fixed grey. (#77)
- fix: Keep code blocks inside lists on the code surface in dark mode, so their text stays readable. (#79)
- fix: Give the colour scheme toggle its themed tooltip again, in the navbar, in the sidebar, and floating at the top right. (#81)
- fix: Show the floating colour scheme toggle below the announcement bar on a page with no navbar or sidebar. (#82)
- fix: Check text contrast on the colours the browser paints, so that muted text and the derived inks keep 4.5:1 once their channels are rounded. (#84)
- fix: Keep the listing filter and sort icon boxes in place, with their rounded corners, beside their visible labels. (#87)
- fix: Paint form fields, check boxes, cards, and menus in the page text from the brand, so that a disabled field stays readable in dark mode. (#87)
- fix: Keep the fill of Bootstrap table and row variant classes, such as `.table-primary`, with readable text in both colour schemes. (#87)
- fix: Give a page with no brand, or with a light-only brand, a dark page in the dark scheme.
  Its code no longer shows the pale dark-scheme highlighting on a light page. (#92)
- fix: Draw the copy button icon in the accent colour of the button, and in the terminal text colour on a terminal block.
  The icon no longer shows a dark grey on the dark terminal in the light scheme, and sits in the middle of its frame. (#95)
- fix: Keep pages within the width of a phone screen, so long links, words, code names, and media with a `width` attribute wrap or shrink to fit.
  Wide tables and display maths scroll in their own box, and the `atelier-table-scroll` language key names a table box that has no caption. (#99)
- fix: Draw outline secondary buttons in the page text colour with a control border, so the label holds 4.5:1 and the border 3:1 with any brand secondary colour. (#101)
- fix: Show the close, colour scheme, reader, code tools, and listing sort icons in forced colours, in the system text colour.
  Browsers without the unprefixed CSS `mask` keep Quarto's own icons. (#102)
- fix: Follow the reader's colour scheme on the preview page of an embedded notebook, as on every other page. (#104)
- fix: Keep the terminal frame on the copy button of an annotated terminal block, at rest and on hover. (#105)
- fix: Remove the `.glow` hero modifier and its `$atelier-hero-glow-color` variable.
  The glow stopped in a hard line above and below the figure when the figure column was wider than the image was tall. (#107)
- fix: Fill the gitlink count badge from the page surface token, so the badge follows the theme. (#114)
- fix: Colour the veil button, popover and toast from the theme tokens, so they follow the theme in both colour schemes. (#115)
- fix: Count only the content that shows in the reading time of the table of contents card, and update it when veil hides or shows a group. (#117)

### Documentation

- docs: Document workshop mode, the starter templates, the language keys, and how each `_brand.yml` key reaches the chrome.
  Add an example workshop to the website. (#79)
- docs: Tell French sites to put their own `language` keys under `fr`, because Quarto otherwise lets the French text of Atelier win (quarto-dev/quarto-cli#15349). (#112)

## 0.11.0 (2026-10-29)

### Breaking Changes

- Atelier needs Quarto 1.9.38 or later, the highest version its embedded extensions need. (#63)
- If your project has its own copy of iconify, gitlink, code-window, toc-depth or collapse-output, remove it and its `filters` entry. Otherwise both copies run. (#63)

### New Features

- feat: Style blockquotes with an inset bar, a decorative opening quote that screen readers skip, and a quieter attribution for `footer`, `cite` and `.attribution`. (#61)
- feat: Set section numbers smaller, in tabular numerals and in the primary colour. Listing and appendix headings keep the default look. (#61)
- feat: Include the iconify, gitlink, code-window, toc-depth and collapse-output extensions, so installing Atelier is enough for a documentation website. gitlink shows only its repository widget, and Code Window frames only blocks with a `filename`. (#63)
- feat: Draw a Code Window with the border, corner radius and spacing of a plain code block, in both colour schemes. (#63)
- feat: Add opt-in classes for a landing page: a hero, feature rows with an optional numbered legend, and a card grid whose cards are links. Modifiers change the layout, and add a title gradient and a figure glow from the primary colour. (#65)

### Bug Fixes

- fix: Keep `aria-expanded` off the click area of the narrow-screen bar and the backdrop of the open sidebar, which have no role to carry it. (#74)
- fix: Derive the small and large corner radii from `$border-radius`, so a brand that sets only the base radius keeps the three in proportion. (#73)
- fix: Remove the copy button of a `.visually-hidden` code block, which covered the text below when it had focus. (#73)
- fix: Leave Ctrl, Alt and Meta shortcuts alone on a listing category, and filter once when Enter or Space is held down. (#72)
- fix: Give a link in a callout title the colour of the title and an underline, so it keeps a 4.5:1 contrast ratio on the tinted title band. (#71)
- fix: Make the skip link the first Tab stop on Quarto before 1.11.2, ahead of the navbar, the sidebar and the floating colour scheme toggle. (#70)
- fix: Update the embedded gitlink to 1.12.0, so a site with no repository no longer gets a gitlink warning on every page. (#68)
- fix: Print a filled button, such as `.btn-primary`, with a readable label and a border, because browsers print without background colours. (#65)
- fix: Show one focus ring on every control, including form fields, search, sidebar toggles, navigation tools, the copy button, the colour scheme toggle and pagination, and use the system highlight colour in forced colours mode. (#62)
- fix: Keep a focused control clear of the fixed navbar, including the secondary bar on narrow screens. (#62)
- fix: Cut every animation and transition to a blink, and stop smooth scrolling, when the reader prefers reduced motion. (#62)
- fix: Put the back-to-top button in the Tab order and show it while it has focus, so keyboard users can reach it and press it with Enter or Space. (#58)
- fix: Announce navbar menus as buttons rather than links, and drop the invalid `menu` role from the collapsed navbar button. (#58)
- fix: Hide navigation icons that sit beside text from screen readers, and name icon-only tools from their icon. (#58)
- fix: Make the search overlay a modal dialog. Tab stays inside it, the result count is announced, the highlighted result follows focus, and closing it puts focus back on the search button. (#58)
- fix: Size the colour scheme toggle in the sidebar tools like the icons beside it. (#58)
- fix: Move the floating colour scheme toggle to the start of the focus order, next to where it is drawn. (#58)
- fix: Show one skip link with Quarto 1.11.2 or later, which adds its own. (#58)
- fix: Underline links in table listings again. Quarto removes the underline, so colour alone marked links in running text. (#52)
- fix: Make listing categories reachable with Tab and usable with Enter or Space. Quarto renders them as plain `div` elements. (#52)
- fix: Give the author email link in the title block an accessible name, taken from the address. (#53)
- fix: Keep the text of title block category badges at full strength, so it passes the contrast check. (#53)
- fix: Fade h3 to h6 headings by their colour rather than their opacity, so links inside them keep their contrast. (#53)
- fix: Hide the title block metadata container when the page has no metadata. (#53)
- fix: Name each footnote back-link for screen readers and give it a 24 pixel target. The name is in English, because Quarto offers no translated string for it. (#54)
- fix: Draw the appendix at full opacity, so its back-links and licence link keep a 4.5:1 contrast ratio. (#54)
- fix: Apply the theme corner radius in website projects, where Quarto reset it to 0.25rem. A project theme that sets `$border-radius` or `$border-radius-sm` still wins. (#55)
- fix: Remove the lightbox link of an image made for the other colour scheme from the tab order. (#55)
- fix: Make the header of a collapsible callout a button that exposes whether it is open, and keep a link in the title working. (#55)
- fix: Separate the callout type from the title for screen readers, so "Note Title" no longer reads as one word. (#55)
- fix: Paint Mermaid subgraphs from the page surface, so they are no longer dark grey on a light page and white on a dark one. (#55)
- fix: Default to the `arrow-light` and `arrow-dark` highlighting themes, with every token colour at 4.5:1 or more on the default code surface. Many `github-light` tokens failed that ratio. (#56)
- fix: Put highlighted inline code on the code block surface, so its token colours stay readable in dark mode and in a link. (#56)
- fix: Keep a `.visually-hidden` code block hidden. It no longer shows a thin frame or a copy button, or leaves a scrollable box that the keyboard cannot reach. (#56)
- fix: Keep the highlight of a selected code annotation inside the code block, level with the gutter highlight. (#56)
- fix: Mark the current page in the sidebar for screen readers, as the navbar already does. (#57)
- fix: Show the current page by more than its colour. It is bold in every sidebar style, and underlined in the navbar of a page without a sidebar. (#57)
- fix: Make sidebar section toggles 24 by 24 px, and space the sidebar links so that each one meets the 24 px target size. (#57)
- fix: Let keyboard users open the "On this page" and sidebar toggles that replace a side column when wide content overlaps it. The toggles now say whether they are open, and their hidden links leave the tab order. (#57)
- fix: Stop announcing the bar above the page on narrow screens as a navigation landmark, because its links are in the breadcrumbs. (#57)
- fix: Name the sidebar and page navigation landmarks, so that each landmark has its own name on Quarto 1.11.3 and earlier. (#57)
- fix: Let keyboard users open and close sidebar sections on Quarto 1.11.1 and earlier. (#57)
- fix: Start the names of the previous and next page links with "Previous" or "Next", so that screen readers say which way each link goes. (#57)
- fix: Start the page outline with the page title, rather than with the "On this page" heading of a side table of contents. (#57)

## 0.10.7 (2026-10-15)

- fix: Keep the current item of a navbar or sidebar dropdown readable. It now takes the hover colours, rather than mixing Bootstrap's active fill with the menu text colour. (#49)
- fix: Give the search field its localised "Search" name for screen readers in every search layout. Quarto names it "Submit" in a text box and gives it no name in the overlay. (#48)

## 0.10.6 (2026-10-11)

- fix: Theme Code Window through its `--code-window-bg` and `--code-window-title-bg` variables, so its title bar stays distinct in dark mode and a collapsible window's filename stays readable. This needs Code Window 1.6.0 or later. (#43)
- fix: Always inset code inside its frame so it stands apart from prose, and show code blocks as outlines when `code-block-bg` is `false`. A filename title bar no longer picks up that frame. (#44)
- fix: Blend the code annotation gutter into the code surface, so annotated code no longer shows a light strip down its edge. (#44)
- fix: Keep the copy button clear of the annotation markers on annotated code. (#44)
- fix: Space code at the start or end of a callout like text, and keep its copy button inside the frame. (#45)
- fix: Hold inline code, the navbar and sidebar accent, and footer text to a 4.5:1 contrast ratio on the surface each one sits on. (#46)
- fix: Fade callout titles by colour rather than opacity, so code in a title keeps its contrast, and give a callout with no type a light title band. (#46)
- fix: Derive muted text, such as the previous and next page links, from the page colours at a 4.5:1 contrast ratio or more. Set `$atelier-text-muted` to change it. (#46)

## 0.10.5 (2026-09-23)

### Documentation

- docs: Serve the extension's social card as the Open Graph image, so a shared link shows the card rather than the first image on the page. (#38)

### Refactoring

- build: Update the vendored Lua modules to 2.5.0. The three modules this project type uses changed only by dropping the version line from their headers, so their checksums moved and their behaviour did not. (#39, #40)

## 0.10.4 (2026-09-06)

### Refactoring

- build: Declare the vendored Lua modules in `_extensions/atelier/_dependencies.yml` and move them to `_extensions/atelier/_vendor/`. Each module names the release it came from, so it can be checked against that release. (#33)

## 0.10.3 (2026-08-26)

- fix: Paint the close button of a modal, an offcanvas, a toast, and a dismissible alert from the text colour around it, so it stays readable in both colour schemes. (#31)

## 0.10.2 (2026-08-01)

- fix: keep the [gitlink](https://github.com/mcanouil/quarto-gitlink) widget's menu inside the sidebar, so a docked sidebar carrying it no longer has a permanent horizontal scrollbar. Quarto gives the column `overflow-y: auto` and leaves `overflow-x` at `visible`, which computes to `auto`, so anything wider scrolls it sideways rather than being clipped; the menu is anchored to its trigger's left edge and sized to its content, and the theme centres the tools row, so it ran past the right edge. It raised the scrollbar even while shut, because it is hidden with `visibility` and so still takes part in layout. It is now anchored to the tools row, which spans the column.

### Documentation

- docs: Move the website into `docs/`, matching the layout every other extension in the family now uses, so the release workflow detects it and the Pages workflow deploys it from the release tag.
- docs: Generate a changelog page from `CHANGELOG.md`, through the shared pre-render and post-render scripts.
- docs: Build the site from the copy of the extension synced from the repository root, so it is rendered by the version being released.
- docs: Trim `README.md` to a landing page pointing at the website.
- docs: Add the Pages workflow and the Quarto Extensions Updates workflow.
- docs: Serve the site in the book-like layout the rest of the family uses: no navbar, with the docked sidebar carrying the navigation, the search, and the repository widget, and a three-part footer. `--profile navbar` renders the same pages with the navbar the project type ships by default.
- docs: Rename `example.qmd` to `examples.qmd` and `reference/index.qmd` to `reference.qmd`, so the pages are named as they are everywhere else.
- docs: Pin the installs the site offers to the release tag it is built from, and offer them from the editor through Quarto Wizard.

## 0.10.1 (2026-08-01)

- fix: frame an `.embed-art` card at the dimensions of what it holds rather than at a fixed shape. An `<img>` is framed at its own dimensions and an `<embed>` at the `width` and `height` given on the image, so the padding stays the same on all four sides; anything that did not match the old fixed 1.5 was letterboxed inside it, which read as a band of padding down one axis and none on the other. `--atelier-embed-art-width` and `--atelier-embed-art-ratio` now apply only to an `<embed>` given no size of its own, which is the one case with nothing to follow.

## 0.10.0 (2026-08-01)

### New Features

- feat: `.embed-art`, a utility class that frames an embedded document or an image as a tilted, centred card. The class goes on the image itself, so no wrapper div is needed. `--atelier-embed-art-width`, `--atelier-embed-art-ratio`, and `--atelier-embed-art-tilt` resize or straighten it, and the card holds its resting angle under `prefers-reduced-motion: reduce`.

- fix: cancel the tabset link colour transition under `prefers-reduced-motion: reduce`. It was the one motion the theme introduced that the guard did not cover.

## 0.9.0 (2026-07-31)

### Breaking Changes

- The navbar, the page footer, and the sidebar now follow the colour scheme by default rather than staying dark in both. Set `$atelier-chrome: dark;` in the defaults block of a project stylesheet to keep the previous appearance.
- `website.navbar.background`, `website.navbar.foreground`, `website.page-footer.background`, and `website.page-footer.foreground` no longer have any effect: the chrome palette sets `$navbar-bg`, `$navbar-fg`, `$footer-bg`, and `$footer-fg` from a layer Quarto evaluates first. The project type no longer sets them either.

### New Features

- feat: `$atelier-chrome`, taking `auto`, `light`, or `dark`, which decides whether the chrome follows the colour scheme or is pinned to one palette in both. The three bars are drawn from one triple, `$atelier-chrome-bg`, `$atelier-chrome-fg`, and `$atelier-chrome-accent`, each of which can be set on its own; the two pinned palettes are `$atelier-chrome-dark-*` and `$atelier-chrome-light-*`. An unknown value fails the render with a named error rather than compiling to something arbitrary.
- feat: hand the resolved palette to Quarto's own `$navbar-*`, `$sidebar-*`, and `$footer-*` variables from a defaults layer evaluated after `_brand.yml`. This is what puts the colours Quarto bakes into its own markup, which CSS cannot reach afterwards, on the same palette as everything else, and it retires most of the `!important` repainting the theme carried.
- feat: `--atelier-navbar-control-border` and `--atelier-sidebar-control-border`, the boundary of a boxed control, at 55% of the chrome foreground. The existing border tokens stay the hairline between two surfaces, which is what the sidebar edge, the section dividers, and the navbar and footer edges want.
- feat: `--atelier-navbar-control-size`, `--atelier-navbar-control-icon-size`, `--atelier-navbar-search-icon-size`, and `--atelier-navbar-control-gap`, the one box the navbar-right controls are drawn in. The defaults are the numbers the [gitlink](https://github.com/mcanouil/quarto-gitlink) widget uses, so the bar reads the same whether or not that extension is installed.
- feat: fall back per scheme to the brand background for `extensions.atelier.theme-color`, so a site with a `_brand.yml` gets both `<meta name="theme-color">` tags without restating colours it has already declared. The value is the one Quarto compiles into `$body-bg` for that bundle, which is the colour the page is painted with; an explicit `theme-color` still wins, scheme by scheme, and a site with neither still emits nothing.

- fix: ink the reader-mode toggle from the chrome foreground. Quarto bakes `$sidebar-fg` into the glyph's SVG markup, which on the sidebar was the page ink and could match the column it sat on.
- fix: run the chrome foreground and accent through Quarto's `theme-contrast()` at the AA level, which lifts either only when it falls under 4.5:1 against the bar. A brand primary picked against the page can fall under the ratio on a tint of that page.
- fix: draw the sidebar search field and the gitlink widget pill from the new control-border tokens. Both took the hairline token, which against the bars is around 1.5:1 and reads as no border at all, where [WCAG 1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) asks 3:1 of a user-interface component; 55% clears it on a light bar as well as a dark one.
- fix: size the navbar search button, the colour-scheme toggle, and the navbar tools from one control box, so the bar carries one set of controls rather than three. Quarto draws the search as a 40px button with a 26px glyph, leaves the toggle an inline link with no height of its own, and gives a tool icon the link font size. The search's `margin-left: auto` is replaced by the control gap at every width, which also retires the collapsed-navbar rule that did the same for small screens alone. The magnifier itself sat in a block wrapper whose height was a line box rather than the icon, which left uneven space above and below it and dropped the glyph off the button's centre, and it draws in 20 units of a 24-unit viewBox, so at the shared icon size it painted a sixth shorter than the colour-scheme glyph beside it.
- fix: give the sidebar tools their own line, below the title and above the search field, following `sidebar.align`. Quarto renders them inside the sidebar title whenever a titled sidebar has no navbar, as an inline row pulled up six pixels, which left the colour-scheme toggle trailing the title text. The rule forces nothing the gitlink extension sets, so a sidebar tool widget keeps its column layout and its ordering between the icon tools and the search.

### Documentation

- docs: document the chrome as one palette across the three bars: the `$atelier-chrome` modes, the pinned palettes, the resolved triple, and when to reach for the Sass variables rather than the custom properties.
- docs: add a `sidebar` Quarto profile to the demo site, rendering it with `navbar: false` and a pinned, docked sidebar carrying the navigation and a `location: sidebar`, `type: textbox` search, which is the book-like layout the README describes. Run it with `quarto preview --profile sidebar`.

## 0.8.0 (2026-07-31)

### New Features

- feat: dark-pinned docked sidebar, so a book-like `website.sidebar` with `style: docked` joins the navbar and the footer as one chrome in both colour schemes. Quarto derives that surface from the page instead, which alongside a navbar leaves the column following the body, and without one falls back to Bootstrap's `$light`, painting a near-white column beside a dark page.
- feat: `--atelier-sidebar-*` custom properties, each defaulting to its `--atelier-navbar-*` counterpart, driving the whole column: item ink, active item pill, section dividers, collapse chevrons, group labels, header and logo link, sidebar tools and their dropdown menus, sidebar search, the mobile bar carrying the sidebar toggle and the breadcrumbs, the sidebar edge, the sidebar scrollbar, and the focus ring. A `style: floating` sidebar keeps Quarto's page-coloured treatment, since it has no surface of its own.

- fix: colour sidebar links, hover, and the active item from the sidebar accent instead of `$primary`, which with the default tokens was 3.2:1 against the dark column in the light scheme. The focus ring inside the sidebar takes the accent for the same reason.
- fix: ink the sidebar search field, caret, placeholder, and magnifier, and the overlay search button beside them. Quarto colours the field from `$body-color` and the button only inside `.sidebar-tools-*`, either of which can match the surface it sits on.
- fix: paint the mobile secondary navigation bar, which Quarto paints with the sidebar surface this theme replaces.
- fix: draw the sidebar's right edge and the footer's top edge from the border tokens, so all three bars carry the same hairline. Quarto draws both from its baked `#dee2e6`, the sidebar with `!important` since `sidebar.border` defaults to true when docked, and the footer through a `body`-prefixed rule that outranked the previous selector.

### Documentation

- docs: document the sidebar tokens, the book-like sidebar configuration, that `website.sidebar.background` and `foreground` have no effect on a docked sidebar, and that a project setting `navbar: false` renders no search until the sidebar asks for it.

## 0.7.1 (2026-07-27)

- fix: keep a small gap between the colour-scheme toggle and the search button once they are grouped at the right edge of the collapsed navbar. Cancelling Quarto's automatic margin also removed every space between the two controls.

## 0.7.0 (2026-07-27)

- fix: group the colour-scheme toggle with the search button at the right edge of the collapsed navbar and centre the brand. Quarto hands all the free space to the search button alone, which left the toggle stranded beside the brand and the search on its own at the far right.

## 0.6.0 (2026-07-26)

- fix: build `og:url` from the page's output file rather than from its input name, so a page setting `output-file` no longer advertises a URL that does not exist and that disagrees with its own canonical link.
- fix: emit the canonical link through Quarto's own `canonical-url`, now on by default, instead of from the bundled filter. `canonical-url` is a render key and never reaches a Lua filter, so a project that set it shipped two `<link rel="canonical">` tags. Quarto builds the same directory URL for a directory index, so the tag itself is unchanged; set `canonical-url: false` on a page served from more than one URL, as the bundled 404 front matter now does.

### Documentation

- docs: add a reference page listing the website, format, and `extensions.atelier` options the project type contributes, which is also the demo site's first page below the site root.
- docs: correct the icon path note. Since 0.5.0 the filter writes each path exactly as configured and Quarto's resource resolver applies the page offset.
- docs: note that `sitemap.xml` lists a directory index as `index.html` while the canonical link uses the directory URL, that both serve the same page, and that the canonical is the stronger signal.

## 0.5.0 (2026-07-26)

- fix: write the icon, Apple touch icon, and manifest `href` exactly as configured. Quarto's website resource resolver already prefixes each page's offset to the project root onto every `link[href]` it finds, so adding one in the filter doubled it and broke every icon on pages below the site root.
- fix: point `og:url` and `<link rel="canonical">` of a directory index at its directory rather than at `index.html`, since that is the URL the site serves and the one a scraper de-duplicates against.

## 0.4.0 (2026-07-26)

### New Features

- feat: bundled `social-metadata` filter emitting the head tags Quarto's website machinery has no configuration for: `og:type`, a per-page `og:url` and `<link rel="canonical">`, and `<meta name="description">` from the page's `description` or `subtitle` (Quarto never populates the pandoc `description-meta` variable its own HTML template reads).
- feat: `extensions.atelier` options for `icon`, `apple-touch-icon`, `manifest`, and a light and dark `theme-color`, each emitted only when set, with paths rewritten per page so they resolve under `quarto preview` and under a project-path prefix alike.
- feat: `og:locale` set to `en_GB` to match the format's `lang: en-GB`, and the Twitter card switched on as `summary_large_image`, which Quarto otherwise leaves off entirely.

### Documentation

- docs: document the social metadata and icon options, including the YAML anchor needed to reach `website.site-url` from a Lua filter, and the `project.resources` entries that get the icon and manifest files copied to the output directory.

## 0.3.0 (2026-07-26)

### Documentation

- docs: document that format options go under `atelier-html`, since declaring `html` replaces the format and silently drops the bundled scripts, `lang`, and the theme.
- docs: document how to add a project stylesheet, including the `body-mix()` function and the `$brand-*` variables generated from `_brand.yml`.
- docs: document which controls receive a tooltip, and that a navbar item with visible text is given an `aria-label` instead.

## 0.2.0 (2026-07-26)

- fix: give icon-only navbar links a themed tooltip and an accessible name when the glyph is not an `iconify-icon`, such as an inline SVG or a CSS `mask-image` mark; the link previously kept the browser's unstyled tooltip and gained no label.

## 0.1.0 (2026-07-24)

### New Features

- feat: `atelier` project type providing a portable, accessible documentation-website foundation (dark-pinned navbar with search, page footer, repo actions, Open Graph, page navigation, back-to-top, and `llms-txt`).
- feat: dark-mode-correct code surfaces, tabset panels, and scrollbars derived from the brand palette through `body-mix()`, working around Quarto's baked light greys and the never-set `data-bs-theme` selector (Quarto marks the scheme with `body.quarto-dark` and swaps the stylesheet bundle).
- feat: accessibility scaffolding (keyboard-reachable skip link, visible focus outline, navbar tooltips, external-link treatment) and ordinal-date rendering via bundled scripts.
- feat: dark-pinned navbar tokens exposed as `--atelier-navbar-*` custom properties so a project can override the neutral-slate defaults to match its palette.
- feat: bridge the `--atelier-navbar-*` tokens onto the gitlink widget's `--gitlink-widget-*` custom properties so the navbar widget matches the dark-pinned navbar out of the box (inert without the extension).
- feat: sidebar, table-of-contents, and back-to-top styling; active links and the TOC border take the palette accent, and the back-to-top pill gains a `body-mix()` hairline.
- feat: palette-accent code-copy button, legible on the tinted code surface in both schemes.
- feat: heading letter-spacing exposed as `--atelier-heading-letter-spacing`.
- feat: dark-pinned footer repainted from the navbar tokens, including link colours.
- feat: scheme-stable announcement-banner colours pinned per alert type via `--atelier-announcement-*` custom properties.
- feat: styled 404 page pattern; `.atelier-404` ghost-numeral hero derived from `body-mix()`, demonstrated by the site's own `404.qmd` and documented in the README.
