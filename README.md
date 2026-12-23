# kaobook for Texifier

A version of the [kaobook](https://github.com/fmarotta/kaobook) LaTeX class 
that typesets live in [Texifier](https://www.texifier.com), with faster 
builds and fixes for TeX Live 2026.

kaobook is for books and reports with a wide margin, which holds notes, 
citations, captions, small figures and a table of contents for each chapter. 
This repository is based on version 1 of Federico Marotta's class and is 
developed separately from it. The [manual](example_and_documentation.pdf) 
is the original one and applies here too.

Support for [TeXCast](https://github.com/TonyXTYan/TeXCast), which turns 
LaTeX source into animations, slides and web pages, is planned. It is not 
here yet.

## Getting started

Use the `main` branch. (`master` is an unchanged copy of the original.)

**Copy the files.** Put `kaobook.cls`, `kaohandt.cls`, the `.sty` files and 
`latexmkrc` next to your main `.tex` file. To update, copy them again.

**Or add the repository as a submodule** of your own:
```
git submodule add -b main https://github.com/TonyXTYan/kaobook
```
and tell latexmk where it is, in a file `.latexmkrc` next to your main 
`.tex` file:
```perl
ensure_path('TEXINPUTS', './kaobook');
do './kaobook/latexmkrc';
```
To update:
```
git submodule update --remote kaobook
```

A first document looks like this. It cites the entry `knuth1984` from your 
`main.bib`. The class for reports is `kaohandt`.
```latex
\documentclass{kaobook}
\usepackage[english]{babel}
\usepackage{kaobiblio}
\addbibresource{main.bib}
\usepackage{kaotheorems}
\usepackage{kaorefs}

\endofdump

\begin{document}
\mainmatter
\setchapterstyle{kao}
\setchapterpreamble[u]{\margintoc}
\chapter{First chapter}
\section{First section}
Some text\sidenote{A note in the margin.} and a citation.\sidecite{knuth1984}

\backmatter
\printbibliography
\end{document}
```

There are longer ones in [examples](examples), and other ways to install the 
class in [instructions](instructions).

## Live typesetting in Texifier

Add the `texifier` option, and keep the class files next to your main file:
```latex
\documentclass[texifier]{kaobook}
```
The page then follows while you type, with Texifier's own typesetter, 
TexpadTeX. This was tested in Texifier 1.9.33, with Auto-Sense on.

The option leaves out what TexpadTeX does not support:

* microtype, so line and page breaks can differ from a normal run
* biber: the bibliography is made with BibTeX
* xindy: the glossary is sorted with makeindex
* a few rarely used parts of tcolorbox (`external`, `magazine`, `poster` and 
  `vignette`)

If Texifier changes your document to MacTeX, something in your preamble is 
the reason. [FORK.md](FORK.md#texifier) lists what does that. The document 
still compiles then if MacTeX is installed, but not live.

Known limits:

* The line from a `\todo` note to its place in the text can be missing.
* A `\marginnote` with an offset is in the wrong place inside a formula or 
  an indented minipage.
* The last line of `\margintoc` can touch the first note of the chapter. This 
  is so with every engine, and in the original class.

## Fast builds with latexmk

```
latexmk -pdf main.tex
```
Use `-pdflua` for LuaLaTeX and `-pdfxe` for XeLaTeX. The `latexmkrc` of this 
repository also makes the glossary and the nomenclature.

With pdfLaTeX, everything above the line `\endofdump` is stored, so that the 
packages are not loaded again in every run. In the manual, a run after 
changing one word takes 3 s and not 6. The PDF is the same with and without 
the line. Put it after the `\usepackage` commands and before `\makeindex`, 
`\makeglossaries` and `\makenomenclature`.

To compile the manual without copying any files:
```
cd examples/documentation
TEXINPUTS=../..: latexmk -r ../../latexmkrc -pdf main.tex
```

## Differences from the original

* The `texifier` option
* Faster runs, most of all with pdfLaTeX
* It compiles with TeX Live 2026, where the original stops or gives errors
* XeLaTeX finds the Libertinus fonts of TeX Live
* Margin notes are not lost in boxes, and are next to their line in lists, 
  boxes and minipages
* A few `\sidecite` variants that did not work

Otherwise the pages are the same as with the original. 
[FORK.md](FORK.md) has the details, the measurements and what was compared.

## Problems and contributions

Problems with this version belong here and not with the original project, 
whose author does not support it. Pull requests go to the `main` branch.

## The original kaobook

kaobook is the work of [Federico Marotta](https://github.com/fmarotta), and 
nearly all of the code here is still from that project. The original is at 
[fmarotta/kaobook](https://github.com/fmarotta/kaobook), with a 
[showcase](https://github.com/fmarotta/kaobook#showcase) of books made with 
it. Version 2, a rewrite that breaks existing books, is being written there 
on the [`ctan` branch](https://github.com/fmarotta/kaobook/tree/ctan). 
Nothing of version 2 is in here.

Its acknowledgements:

> This class is based on the work of [Ken Arroyo 
> Ohori](https://3d.bk.tudelft.nl/ken/en/) for his doctoral thesis. The main 
> ideas behind the layout can be found in this [blog 
> post](https://3d.bk.tudelft.nl/ken/en/2016/04/17/a-1.5-column-layout-in-latex.html). 
> The [Tufte-LaTeX class](https://github.com/Tufte-LaTeX/tufte-latex) has 
> also been a source of ideas about the layout.
>
> My gratitude goes also to [Vel](https://www.vel.nz/), for his patience and 
> his invaluable suggestions about the design, and to all the people who have 
> contributed either on 
> [GitHub](https://github.com/fmarotta/kaobook/graphs/contributors) or by 
> sending e-mails.

The original is also published at [LaTeX 
Templates](https://www.latextemplates.com/template/kaobook). Its author 
accepts [donations](https://paypal.me/marofede).

## License

The class (the `.cls` and `.sty` files) is under the [LaTeX Project Public 
License](https://www.latex-project.org/lppl/), version 1.3 or later. This is 
a modified version, and every changed file says so. The examples are in the 
public domain (CC0). [MANIFEST.md](MANIFEST.md) lists which file belongs to 
which. You do not need to do anything about the license to write a book with 
the class.
