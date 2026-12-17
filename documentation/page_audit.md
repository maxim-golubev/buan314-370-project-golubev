# Audit of the interactive report (Prompts 11.3 to 11.5)

_Checked 2026-12-17 by Claude Code at my request (prompt log, entry 14). The page was opened in a headless Chromium browser with the network switched off, after being copied alone into an empty folder. The values in section 6 were read off the page by the browser and compared with values that `scripts/11_page_data.R` computes from the processed data (`output/tables/11_page_expected_values.csv`), not from the data inside the page. Still to do by me: open the page myself, on a phone as well, and repeat three of the checks by hand._

## 1. Every figure of the static report has a counterpart drawn by the page

| Static report | Page | Form | In the page |
|---|---|---|---|
| Figure 1, distribution of the arrival delay | Figure 1 | Histogram | Hover for counts |
| Figure 2, reported cause by time of day | Figure 2 | Stacked bars | Hover for minutes and shares |
| Figure 3, late share by hour | Figure 3 | Line | **Interactive:** choice of measure |
| Figure 4, late share by airline | Figure 4 | Bars | Hover |
| Figure 5, each day by month | Figure 5 | Box plot with one dot per day | **Interactive:** highlight a day of the week; hover names the date |
| Figure 6, 15 busiest destinations | Figure 6 | Bars | Hover |
| Figure 7, last month against this month | Figure 7 | Scatter | **Interactive:** airlines on and off, correlation updates |
| Figure 8, hour within each airline | Figure 8 | Small multiples | The same hour marked in all panels (slider or pointer) |
| Figure 9, month by hour | Figure 9 | Heat map | **Interactive:** hover a cell for its value, row and column outlined |
| Figure 10, correlation matrix | Figure 10 | Heat map | Hover for the full variable names |
| Figure 11, Model 1 predicted against actual | Figure 11 | Scatter | Static; a sample of 4,045 of the 65,812 flights, and its caption says so |
| Figure 12, Model 2 predicted probability | Figure 12 | Two histograms | Hover for counts |
| (the three cases, Table 6) | Calculator | Controls and two results | **Interactive** |
| (none) | Explorer | Line chart and four summary numbers | **Interactive:** two controls |

Image-like elements in the page (`img`, `canvas`, `picture`, `object`, `embed`, `iframe`): **0**. Every chart is SVG built by the page's own JavaScript.

## 2. Numbers in the page's text
The page quotes 108 numbers in its text. Each is written as a key and filled in from the same register the static report uses (`output/tables/10_report_numbers.csv`), so a number cannot differ between the two reports. `scripts/11_page_data.R` stops if the page uses a key that is not in the register. **Mismatched numbers: none.**

## 3. One file, nothing loaded from elsewhere
File size: 253,109 bytes. Requests made by the page other than the file itself: **none**. Elements with a `src` or a stylesheet link: **none**. The three links in the page (the repository, the PDF report, the prompt log) are ordinary links that load nothing until clicked.

## 4. Copied alone to an empty folder, network off
The page opened and every chart drew. JavaScript errors: **none**, at desktop width (1,100 px) and at phone width (390 px).

## 5. Phone width, touch and keyboard
At 390 px wide: horizontal overflow 0 px; charts wider than the screen 0; buttons or menus less than 28 px tall 0.

| By touch | What appeared |
|---|---|
| figure 3, tap the 7 PM column | 7 PM (4,805 flights)36.4% arrived 15+ min lateMedian delay 1 min, mean 16.9 min |
| figure 9, tap the Aug 2026, 7 PM cell | Aug 2026, 7 PM54.2% of 465 flights arrived late |
| figure 1, tap a bar | 0 to 4 minutes7,442 flights (7.4%) |
| figure 7, tap the Southwest chip | Showing 2,095 flight-months from 8 airlines. Correlation 0.5 |
| explorer, choose Delta | 1,689 flights, 17.8% |

| By keyboard | Result |
|---|---|
| explorer airline select, ArrowDown | JetBlue -> 0 flights |
| figure 8 hour slider, ArrowRight | 13 -> 14 (2 PM) |
| figure 3 measure button, Enter | true |
| figure 7 airline chip, Space | pressed=false; Showing 2,095 flight-months from 8 airli |
| calculator slider, ArrowRight | 26% -> 0.26 |

Controls that cannot be reached with the Tab key: 0.

## 6. Values read off the page against the processed data

24 of 24 values match.

| View | Setting | Expected (from the processed data) | Read off the page | Result |
|---|---|---|---|---|
| Figure 3 | measure = Share late, 7 PM | 36.4% | 7 PM (4,805 flights)36.4% arrived 15+ min lateMedian delay 1 min, mean 16.9 min | match |
| Figure 3 | measure = Median delay, 6 AM | −10 min | −10 min / 1 min / 1 min / −10 min | match |
| Figure 3 | measure = Mean delay, 1 PM | 14.0 min | −4.0 min / 14.0 min / 16.9 min / 3.7 min | match |
| Figure 5 | highlight = Friday | 52 | 52 | match |
| Figure 5 | highlight = Tuesday | 52 | 52 | match |
| Figure 5 | dot for 2025-11-09 | 68.7% of 252 | Sunday, November 9, 202568.7% of 252 flights arrived late | match |
| Figure 7 | only Southwest | 874 flight-months; correlation 0.75 | 874 flight-months; correlation 0.75: a flight 10 points worse last month was about 7.0 points worse this month. | match |
| Figure 7 | only Delta | 319 flight-months; correlation 0.33 | 319 flight-months; correlation 0.33: a flight 10 points worse last month was about 3.4 points worse this month. | match |
| Figure 7 | only Alaska | 463 flight-months; correlation 0.42 | 463 flight-months; correlation 0.42: a flight 10 points worse last month was about 4.1 points worse this month. | match |
| Figure 8 | hour = 7 PM, Southwest | 7 PM: 42.1% of 2,555 | 7 PM: 42.1% of 2,555 | match |
| Figure 8 | hour = 6 AM, Delta | 6 AM: 8.4% of 1,448 | 6 AM: 8.4% of 1,448 | match |
| Figure 8 | hour = 1 PM, United | 1 PM: 29.0% of 734 | 1 PM: 29.0% of 734 | match |
| Figure 9 | cell Aug 2026, 7 PM | 54.2% of 465 | Aug 2026, 7 PM54.2% of 465 flights arrived late | match |
| Figure 9 | cell Feb 2026, 6 AM | 6.2% of 613 | Feb 2026, 6 AM 6.2% of 613 flights arrived late | match |
| Figure 9 | cell Nov 2025, 12 PM | 26.9% of 591 | Nov 2025, 12 PM 26.9% of 591 flights arrived late | match |
| Explorer | All airlines + All day | 100,627 flights; 24.7% late; median −5 min; same | 100,627 flights; 24.7% late; median −5 min; same | match |
| Explorer | Southwest + Afternoon (2-5 PM) | 8,931 flights; 42.7% late; median 9 min; +18.0 pts | 8,931 flights; 42.7% late; median 9 min; +18.0 pts | match |
| Explorer | Delta + Morning (6-9 AM) | 2,935 flights; 10.0% late; median −9 min; −14.7 pts | 2,935 flights; 10.0% late; median −9 min; −14.7 pts | match |
| Explorer | JetBlue + Night (9-10 PM) | 277 flights; 9.7% late; median −19 min; −14.9 pts | 277 flights; 9.7% late; median −19 min; −14.9 pts | match |
| Explorer | Frontier + Evening (6-8 PM) | 316 flights; 57.0% late; median 22.5 min; +32.3 pts | 316 flights; 57.0% late; median 22.5 min; +32.3 pts | match |
| Explorer | JetBlue + Morning (6-9 AM) | a message, not an empty chart | No flights match this choice: JetBlue had no arrived flights from San Diego at this time of day. Choose another airline or time of day. | match |
| Calculator | case A | 13.9 min early; −0.01 | 13.9 min early; −0.01 | match |
| Calculator | case B | 30.2 min late; 0.54 | 30.2 min late; 0.54 | match |
| Calculator | case C | 11.5 min late; 0.26 | 11.5 min late; 0.26 | match |

## 7. What the audit found and what was changed
- **A median shown differently in the page and in R.** For Frontier evening flights the median delay is 22.5 minutes (316 flights, so the median is the average of the two middle values). The page rounded it to 23 and R to 22. The page now shows a median that ends in .5 with one decimal, and the expected values follow the same rule. No other number was affected: every median quoted in the two reports is a whole number.
- **Charts wider than their panels** in the first build (the small panels of Figure 8, at every width). Fixed before this audit; the overflow counts above are after the fix.
- **Labels running into other marks**: value labels crossing the dashed "all flights" line in Figures 4 and 6, and the "mean predicted" label over the panel title of Figure 12 at phone width. Fixed.
- Figure 11 shows a sample, not all 65,812 flights. Its caption says so, and the wrangling log records how the sample was drawn.

## The published page (Prompt 11.6), checked 2026-12-17
Address: https://maxim-golubev.github.io/buan314-370-project-golubev/ (GitHub Pages, main branch, `docs` folder).

- Same version: the published file and `docs/index.html` in the repository are byte for byte the same (253,542 bytes, same SHA-256 checksum; rechecked after the last change to the page), so the checks above apply to the published page as they stand.
- Links on the page, 3 of 3 working:

| Link | Result |
|---|---|
| https://github.com/maxim-golubev/buan314-370-project-golubev | working |
| https://github.com/maxim-golubev/buan314-370-project-golubev/blob/main/documentation/prompt_log.md | working |
| https://github.com/maxim-golubev/buan314-370-project-golubev/blob/main/report/static_report.pdf | working |

This section is written by hand after publishing; it is not produced by a script. Check it again if `docs/index.html` changes.
