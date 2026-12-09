#!/bin/bash
# Build the KDP files.   ./build.sh [paperback|ebook|all|clean]
set -euo pipefail
cd "$(dirname "$0")"
target="${1:-all}"

paperback() {
  latexmk -lualatex -interaction=nonstopmode -halt-on-error -quiet paperback.tex
  pages=$(pdfinfo paperback.pdf | awk '/^Pages:/{print $2}')
  size=$(pdfinfo paperback.pdf | sed -n 's/^Page size: *//p')
  echo
  echo "paperback.pdf  $pages pages, $size"
  # --- checks against the KDP paperback rules
  if pdffonts paperback.pdf | awk 'NR>2 && $(NF-4)!="yes"{bad=1} END{exit !bad}'; then
    echo "  PROBLEM: a font is not embedded (KDP requires all fonts embedded)"
  else
    echo "  ok: all fonts embedded"
  fi
  [ "$pages" -lt 24 ] && echo "  PROBLEM: KDP needs at least 24 pages (this has $pages)"
  [ "$pages" -gt 828 ] && echo "  PROBLEM: KDP allows at most 828 pages"
  if   [ "$pages" -le 150 ]; then min=0.375
  elif [ "$pages" -le 300 ]; then min=0.5
  elif [ "$pages" -le 500 ]; then min=0.625
  elif [ "$pages" -le 700 ]; then min=0.75
  else min=0.875; fi
  echo "  KDP minimum inside margin at this length: ${min}in (template default is 1.12in)"
  if grep -q "^Missing character" paperback.log; then
    echo "  PROBLEM: characters missing from the font (they will not print):"
    grep "^Missing character" paperback.log | sed 's/ in font.*//' | sort | uniq -c | sed 's/^/    /'
  fi
  grep -q "^Overfull" paperback.log && echo "  note: $(grep -c '^Overfull' paperback.log) line(s) run past the margin; search paperback.log for 'Overfull'"
  # --- cover size for the KDP cover calculator / Canva (no-bleed interior, paperback)
  awk -v p="$pages" -v s="$size" 'BEGIN{
    split(s,a," "); w=a[1]/72; h=a[3]/72; if (p%2) p++;
    printf "  cover (white paper): %.3f x %.3fin, spine %.3fin\n", 2*w+p*0.002252+0.25, h+0.25, p*0.002252;
    printf "  cover (cream paper): %.3f x %.3fin, spine %.3fin\n", 2*w+p*0.0025+0.25,   h+0.25, p*0.0025 }'
}

ebook() {
  tex4ebook -c ebook.cfg -f epub3 ebook.tex > ebook-build.log 2>&1 || { tail -30 ebook-build.log; exit 1; }
  if grep -q "\[ERROR\]" ebook-build.log; then
    echo "ebook: errors during conversion:"; grep "\[ERROR\]" ebook-build.log | sed 's/^/  /'; exit 1
  fi
  ebook_tidy
  echo
  echo "ebook.epub     $(du -h ebook.epub | cut -f1 | tr -d ' ')  (check it in Kindle Previewer before uploading)"
}

ebook_tidy() {   # remove tex4ebook's working files, keep ebook.epub
  rm -rf ebook-epub3
  rm -f ebook*.html ebook*.xhtml ebook.css ebook.4ct ebook.4tc ebook.aux ebook.dvi ebook.idv \
        ebook.lg ebook.log ebook.tmp ebook.xref ebook.ncx ebook.opf ebook.toc content.opf
}

clean() {
  latexmk -C paperback.tex >/dev/null 2>&1 || true
  ebook_tidy; rm -f ebook-build.log ebook.epub
}

case "$target" in
  paperback) paperback ;;
  ebook)     ebook ;;
  all)       paperback; ebook ;;
  clean)     clean ;;
  *) echo "usage: ./build.sh [paperback|ebook|all|clean]"; exit 1 ;;
esac
