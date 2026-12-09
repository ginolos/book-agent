# KDP LaTeX template

One manuscript, two KDP files:

| Command | Output | Upload to KDP as |
|---|---|---|
| `./build.sh paperback` | `paperback.pdf` | paperback manuscript |
| `./build.sh ebook` | `ebook.epub` | Kindle eBook manuscript |
| `./build.sh` | both | |
| `./build.sh clean` | removes outputs and working files | |

Needs TeX Live (lualatex, latexmk, tex4ebook) and poppler (`pdfinfo`, `pdffonts`).

## Starting a new book

1. Copy this folder and rename it.
2. In `book.tex`, set the title, subtitle, author, year and dedication, and list the chapter files.
3. Put each chapter in `chapters/` (see the samples).
4. In `paperback.tex` and `ebook.tex`, set `nonfiction` or `fiction`; in `paperback.tex` also set the trim size and font.
5. Run `./build.sh`.

## Files

- `book.tex`: the book itself (metadata, front matter, chapter list). Shared by both editions.
- `chapters/*.tex`: the text.
- `paperback.tex`, `ebook.tex`: three-line wrappers that pick the edition and its options.
- `kdpbook.sty`: all the formatting. You should rarely need to touch it.
- `ebook.cfg`: the ebook's CSS.

## Writing chapters

```latex
\chapter{The Moment You Become a Manager}   % numbered: "1." above the title
\unnumberedchapter{Introduction}            % no number, still in the contents
\section{The Identity Shift}                % "1.1 The Identity Shift"
\subsection{Why Promotion Changes Everything}

Paragraphs are separated by a blank line.

\begin{itemize} \item Bullet \end{itemize}
\begin{enumerate} \item Numbered \end{enumerate}

\textit{italic}  \textbf{bold}
\scenebreak                                 % fiction: * * *
\paperbackonly{...}  \ebookonly{...}        % text for one edition only
```

Escape these characters in body text: `\&  \%  \$  \#  \_`. Curly quotes and dashes can be pasted as they are.

A table example is at the end of `chapters/01-…tex`.

## Options

`paperback.tex`:

- `trim=6x9` (default), `5.5x8.5`, `5.25x8`, `5x8`
- `nonfiction` (gap between paragraphs, no indent) or `fiction` (indent, no gap, no indent on the first paragraph)
- `font=times` or `font=garamond`
- `inner=`, `outer=`, `top=`, `bottom=` to override margins

`ebook.tex`: `nonfiction` or `fiction`.

## What the template does

Paperback (from your guide and the First-Time Manager files):

- 12pt Times New Roman or Garamond, justified, 1.3 line spacing, 8pt after paragraphs.
- Mirrored margins: top and bottom 1in, inside 1.12in (1in + 0.12in gutter), outside 0.6in.
- 11pt centred running heads: author on left pages, title on right pages. 11pt centred page numbers.
- Headings in regular weight at 20/16/14pt; chapter title centred with the number on its own line.
- Contents lists chapters only, with dot leaders and page numbers.
- Title page is page 1 and the copyright page is page 2.

Ebook:

- Reflowable EPUB 3, justified, with a linked contents page (chapters only, no page numbers).
- Kindle navigation menu with the same chapter list.
- Each chapter and each front-matter page starts on a new screen.
- No headers, footers, page numbers or embedded fonts; the reader's device controls font and line spacing.

## Where it follows KDP rather than the old Word files

- Half title, title, dedication, contents, the first chapter and the first back-matter chapter each start on a right-hand page, so a blank left page is inserted where needed. The Word version ran these on consecutive pages.
- Front-matter pages carry no header or page number, and chapter-opening pages carry a page number but no header. The Word version had headers and numbers on all of them.
- The title is set at 36pt rather than 48pt so long titles break sensibly.
- Lines are hyphenated occasionally to avoid large gaps between words. Word never hyphenated.

## Checks `build.sh` runs on the paperback

- All fonts embedded.
- Page count within KDP's 24 to 828.
- KDP's minimum inside margin for that page count (0.375in to 0.875in; the default 1.12in clears all of them).
- Characters missing from the font. These would silently not print, which happens with some symbols pasted from Word.
- Lines that run past the margin.
- Full cover size and spine width for white and cream paper, for the cover calculator and Canva.

## Not covered

- Covers: still made in Canva. The ebook cover is a separate 1600 x 2560 px JPEG and is not placed inside the EPUB.
- Bleed: the template is for text interiors without bleed.
- The EPUB has been checked for well-formed files and correct navigation, but not with `epubcheck` or on a device. Open it in Kindle Previewer before the first upload.

## From Markdown

If the manuscript is Markdown, `pandoc chapter.md -o chapters/chapter.tex --top-level-division=chapter` produces a chapter file this template accepts (pandoc is not installed here: `brew install pandoc`). Remove any manual "Table of Contents" list and the "Chapter 1:" prefix from headings first, since the template adds both.
