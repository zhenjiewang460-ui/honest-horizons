#!/bin/bash
# docs/NAME.md -> docs/NAME.pdf, NAME = REPORT (default) or REPORT_V2 (needs pandoc and Chrome or Chromium).
N=${1:-REPORT}
cd "$(dirname "$0")/../docs" || exit 1
CH=${CHROME:-$(command -v google-chrome || command -v chromium || command -v chrome)}
cat > /tmp/hh_report.css <<'C'
@page{size:A4;margin:20mm 20mm 18mm}body{font:10.5pt/1.5 Inter,"DejaVu Sans",sans-serif;color:#191919;max-width:none;margin:0}
h1{font-size:22pt;margin:0}h1.title+p.subtitle{font-size:13pt;color:#5c5c5c;margin:4pt 0 14pt}h2{font-size:14pt;margin:18pt 0 6pt}h3{font-size:11.5pt;margin:14pt 0 4pt}
h2,h3{break-after:avoid}img{max-width:100%;max-height:88mm;display:block;margin:6pt auto}figure{margin:8pt 0;break-inside:avoid}figcaption{font-size:9pt;color:#5c5c5c;text-align:center}
table{border-collapse:collapse;width:100%;font-size:9.5pt;margin:8pt 0;break-inside:avoid}th,td{padding:3.5pt 6pt;border-bottom:.5pt solid #ccc;text-align:left}th{border-bottom:1pt solid #191919}col{width:auto!important}td:first-child,th:first-child{white-space:nowrap}code{font:9pt "DejaVu Sans Mono",monospace;background:#f3f5f8;padding:0 2pt}a{color:#1c5fb0}
C
[ "$N" = REPORT_V2 ] && echo 'td:first-child,th:first-child{white-space:normal}' >> /tmp/hh_report.css
pandoc "$N.md" -s --embed-resources --css /tmp/hh_report.css -t html5 -o /tmp/hh_report.html
"$CH" --headless --no-sandbox --disable-gpu --no-pdf-header-footer --print-to-pdf="$PWD/$N.pdf" /tmp/hh_report.html 2>/dev/null
rm -f /tmp/hh_report.css /tmp/hh_report.html
