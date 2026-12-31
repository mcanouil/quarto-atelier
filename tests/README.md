# Tests

The test suite uses [quarto-extension-test](https://github.com/mcanouil/quarto-extension-test).
A render case is a `.qmd` file in an area directory, for example `typst-parts/slots.qmd`.
A directory with its own `_quarto.yml`, such as `website-icon/`, is a project case.

## Commands

Run these commands from the root of the repository.

Run the full suite:

```bash
quarto pandoc lua tests/_extensions/mcanouil/extension-test/run.lua --root "$PWD"
```

Run only the render layer:

```bash
quarto pandoc lua tests/_extensions/mcanouil/extension-test/run.lua --root "$PWD" --layer render
```

Run only the render cases of some documents while you work on a change:

```bash
quarto pandoc lua tests/_extensions/mcanouil/extension-test/run.lua --root "$PWD" --filter 'typst-parts/slots*'
```

The `--filter` option takes a glob, which the runner compares with the path of each document from `tests/`.
In the glob, `*` matches any run of characters and `?` matches one character.
The path of a project case is the path of its directory.
If no document matches, the command stops with an error.
Put quotes around the glob, so that the shell does not expand it.

Run only the unit tests of the Lua modules:

```bash
quarto pandoc lua tests/_extensions/mcanouil/extension-test/run.lua --root "$PWD" --layer unit
```

The unit layer runs each `tests/unit/*_test.lua` file in a process of its own, from the root of the repository.
Each file returns a table of named cases.

## Requirements

- Quarto 1.12.4 or later, which the extension requires.
- veraPDF, for the PDF/UA-1 checks: `quarto install verapdf`.
- Poppler (`pdftotext`), for the PDF checks.
- Python 3, for the PDF alternative texts and the deck checks.
- Node.js 22 or later and a Chromium-based browser, for the HTML and deck checks.
  The check hooks look at `CHROME_PATH`, then `QUARTO_CHROMIUM`, then the installed browsers.

## Stale Typst files

Many cases set `keep-typ: true`, so a render by hand leaves a `.typ` file next to the case.
A Typst pattern check fails when the `.typ` file is there before the render.
Before you run the tests, list these files:

```bash
find tests -name '*.typ' -not -path '*/_extensions/*' -not -path '*/.quarto/*' -not -path 'tests/_output/*' -print
```

Read the list, then run the same command with `-delete` in place of `-print`.
Git ignores these files, so `git status` does not show them.

## Check hooks

The check hooks are the scripts in `_checks/`.
Each hook prints TAP (Test Anything Protocol) lines.
Shared helpers are in `_extensions/mcanouil/extension-test/checks/lib.sh`.
Accepted axe findings are in `_axe-baseline.json`.
