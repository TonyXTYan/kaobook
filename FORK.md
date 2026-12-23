# Changes in this fork

This is a modified version of the kaobook class by Federico Marotta. The 
original is at <https://github.com/fmarotta/kaobook>. This version is 
distributed under the same licence (LPPL 1.3 or later, see 
[MANIFEST.md](MANIFEST.md)). The author of the original does not support 
it, so please report problems here.

* The `main` branch is this version, and the one to use.
* The `master` branch is an unchanged copy of the original, at commit 
  `f8e2410` (20 December 2026), on which this version is based. It is not 
  updated on a schedule.

This is version 1 of kaobook. The author of the original is rewriting it as 
version 2, which breaks existing books, on the [`ctan` 
branch](https://github.com/fmarotta/kaobook/tree/ctan) of the original. 
Nothing of version 2 is in here.

## What changed and why

### Speed

| Change | File | Reason |
|---|---|---|
| Stored preamble with `\endofdump` | `latexmkrc`, `kao.sty` | Half of each pdfLaTeX run went into loading the same packages. pdfLaTeX only. |
| cleveref's language definitions are queued once | `kaorefs.sty` | LaTeX's hook code goes through them token by token: over a second per LuaLaTeX run with polyglossia. |
| `\DeclareCiteCommand` runs once and not at every `\sidecite` | `kaobiblio.sty` | It takes around 20 ms, several times more than the citation itself. |
| `\RedeclareSectionCommand` runs once per pair of values | `kaobook.cls` | It takes around 20 ms, and every chapter style calls it. |
| morewrites is loaded only near the limit of 16 output files | `kao.sty` | It handles every write itself (around 5% of a run) and cannot be stored in a format. |

### Fixes

| Problem | File |
|---|---|
| TeX Live 2026: `Command \c@lemma already defined` for theorems that share a counter (thmtools 0.76 with the new `\newcounteralias`) | `kaotheorems.sty` |
| TeX Live 2026: LuaLaTeX stops with `TeX capacity exceeded` (varioref 1.6i loaded before polyglossia) | `kao.sty` |
| XeLaTeX cannot find the Libertinus fonts unless they are installed as system fonts: they are now loaded by file name | `kao.sty` |
| Liberation Mono is not in TeX Live: Libertinus Mono is used where it is missing | `kao.sty` |
| `\sidesupercite` and `\sidetextcite` with an empty postnote called commands that do not exist; `\sideparencite*` without a postnote printed the previous citation again | `kaobiblio.sty` |
| A `\marginnote` or `\sidenote` without an offset inside a kaobox was lost (`Float(s) lost`), and notes after it could end up on the wrong page. The same for every box made with `\newtcolorbox`. | `kao.sty` |
| Margin notes in lists, boxes and minipages were 6 pt lower than their line, because the marginnote package moves a note by the current `\parskip` | `kao.sty` |

`tests/margin-notes.tex` has the 24 kinds of margin note that these two fixes 
are about; before them, 17 were lost or not next to their line.

### Texifier

Texifier typesets live only with its own typesetter, TexpadTeX. In Texifier 
1.9.33 it reports itself as a LaTeX of April 2017, without `\expanded`, 
`\pdfsavepos` and `\pdflastxpos`. Commit `79b4a09` was tested 
there on 23 December 2026, with Auto-Sense on:

* The small example and the manual stay on TexpadTeX and compile without 
  errors. The manual has 47 pages there, and 44 with pdfLaTeX.
* Margin notes in normal text and in theorems are within 1 pt of where 
  pdfLaTeX puts them.

With commit `8df8a6e`, which has the fixes for margin notes above, the page of 
the small example follows while you type. The manual has not been built in 
Texifier again since then.

The `texifier` class option does the following:

| Change | Reason |
|---|---|
| No options package | TexpadTeX stops at it. kaobook does not use it; a document that does has to load it. |
| tcolorbox with `many,listingsutf8` in place of `most` | TexpadTeX stops at the vignette library. `external`, `magazine` and `poster` are not loaded either. |
| No microtype, biber (BibTeX instead) or xindy (makeindex instead) | Not supported, according to the [documentation of Texifier](https://www.texifier.com/docs/tutorials/tex/typesetters/texpadtex/package-coverage) |
| No morewrites | It handles every write itself |
| Without `\pdfsavepos`, margin notes are placed from the left end of the line | marginnote needs the position in the line, and puts the notes too far to the right without it |
| Without `\pdfsavepos`, `remember picture` has no effect if the driver of pgf needs it | It stops with an error otherwise. The line from a `\todo` note to its place in the text is then missing. |

Margin notes with an offset are then in the same place as with 
`\pdfsavepos`, also from inside lists, kaoboxes, theorems and minipages at 
the left end of the line. They are in the wrong place from inside a formula 
or a minipage that is further to the right.

Texifier's Auto-Sense looks through the source and changes the document to 
MacTeX if it finds something that TexpadTeX does not support, even if it is 
not used. These were found to do it:

* microtype
* minted
* unicode-math
* tcolorbox with the option `most`
* biblatex without `backend=bibtex` in the same command

So kaobook loads packages that are not for TexpadTeX with `\kao@load`, 
which is the same as `\RequirePackage` under another name. The same goes for 
your own document: one of these in its preamble changes it to MacTeX.

Two more changes are for old versions of LaTeX and KOMA-Script in general: 
`\marginskip` works before LaTeX 2018-12, and the styles of the table of 
contents before KOMA-Script 2019.

The manual and the small example also compile without errors on a pdfTeX 
that has the same LaTeX (2017-04-15), the packages of TeX Live 2017 and none 
of the three commands above. That is a stand-in for checking the layout, and 
does not show what TexpadTeX itself does. `examples/texifier` has the test 
files for that.

## Measurements

The manual in `examples/documentation` (44 to 46 pages), on a 4-core 
cloud machine that was not doing anything else. Single runs are medians 
of 3 or 5; repeated measurements vary by 10 to 20%.

| | Upstream | This version |
|---|---|---|
| pdfLaTeX, one run (TeX Live 2026) | 6.2 s | 3.0 s stored, 5.9 s not stored |
| pdfLaTeX, one run (TeX Live 2023) | 6.2 s | 3.0 s stored, 5.2 s not stored |
| LuaLaTeX, one run (TeX Live 2023) | 13.4 s | 11.6 s |
| LuaLaTeX, one run (TeX Live 2026) | stops with an error | 10.5 s |
| latexmk from scratch, pdfLaTeX (TeX Live 2026) | 19 s | 12.5 s |
| latexmk after editing one word, pdfLaTeX (TeX Live 2026) | 6 s | 3 s |
| 200 `\sidecite` commands, pdfLaTeX, one run (TeX Live 2023) | 13.8 s | 8.3 s |

"From scratch" includes biber, makeindex, makeglossaries and making the 
format file, with the same `latexmkrc` rules for both versions.

## Is the output the same?

Every page was drawn at 100 dpi and compared pixel by pixel with 
upstream, together with the extracted text and the number of links. No 
page differs, except for page 2 of the manual (the introduction), where two 
notes in a list are now next to their lines:

* TeX Live 2023, pdfLaTeX: the manual and the minimal book, one-sided 
  and two-sided, the minimal report and the machine learning project
* TeX Live 2023, LuaLaTeX: the manual (`fontmethod=modern`) and the 
  machine learning project
* TeX Live 2026, pdfLaTeX, with the stored preamble: the manual, the 
  minimal book, the minimal report and the machine learning project

XeLaTeX with `fontmethod=modern` and LuaLaTeX on TeX Live 2026 have 
nothing to compare with, because upstream does not finish there.
