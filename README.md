<p align="center">
  <img src="screenshots/banner.gif" alt="T1D Carb Portions" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Excel-365-217346?style=for-the-badge" alt="Excel 365">
  <img src="https://img.shields.io/badge/Power%20Query-217346?style=for-the-badge" alt="Power Query">
  <img src="https://img.shields.io/badge/Power%20Pivot-DAX-217346?style=for-the-badge" alt="Power Pivot DAX">
  <img src="https://img.shields.io/badge/Data-Open%20Food%20Facts-ff8714?style=for-the-badge" alt="Open Food Facts">
  <a href="https://github.com/Hvezi/T1D-CarbPortions/releases/latest"><img src="https://img.shields.io/github/v/release/Hvezi/T1D-CarbPortions?style=for-the-badge" alt="Release"></a>
  <img src="https://img.shields.io/github/license/Hvezi/T1D-CarbPortions?style=for-the-badge" alt="License">
</p>

An Excel workbook to count carbs in food sold in Spain, built on the Open Food Facts database.


People with type 1 diabetes count the carbs of everything they eat. In Spain they count in portions: one portion is 10g of carbs. Labels give carbs per 100g, so there is always some maths to do, and many products are hard to find.

I built this workbook to make that easier: find any product, add up a meal, and see what the Spanish market looks like in terms of carbs. It is also my first full data project, so I cleaned, checked and documented everything as if someone else had to maintain it.

<br>

## What's inside

### Search

Type a product name and you get every match with its photo, nutrients per 100g, portions and a link to its page on Open Food Facts.

Behind the search box there are 246,846 products. Names are stored a second time in lowercase and without accents, so "maria" finds "Galletas María". Results are sorted so the useful ones come first: products with reliable data, then the most scanned ones. They come in pages of 20, 50 or 100, because every photo is downloaded from the internet and showing thousands at once took minutes.

Every product also says how much you can trust its numbers: ✓ when they look right, *Minor issue* when Open Food Facts has small doubts, and &#9888;&#xFE0E; *Check label* when they don't add up. Flagged products are not hidden, they go at the end, because someone looking for their own product should still find it.

![Search](screenshots/search.png)

### Calculator

Paste the barcode of each food in a meal and type how much you eat. The screen on top shows the total carbs and portions as you type, and each row shows the product name, so you can check it's the right one.

It looks up each barcode in the product table, takes its carbs per 100g and works out the carbs of the amount you eat. Portions are calculated from the total carbs of the meal, not by adding up rounded numbers. The beige cells are the ones you fill in and the white ones are filled by Excel. **C** clears the meal.

It stops at portions on purpose: insulin doses depend on each person and are not something a spreadsheet should guess.

![Calculator](screenshots/calculator.png)

### Analysis

A dashboard of the Spanish market, built only on the 235,834 products whose numbers add up.

Five key numbers on top: products, median carbs, products with almost no carbs, products with almost no sugar, and brands. Below them, six charts: how products spread across carb intervals, how much of those carbs is sugar, whether package labels mean fewer carbs, who makes the products, where else they are sold, and the ten most scanned products sold only in Spain.

The filters at the bottom change everything at once, with one exception: a filter doesn't change the chart that is already split by it. If you pick private labels, the brands chart keeps showing the whole market. Small touches like that are explained in [docs/decisions.md](docs/decisions.md).

![Analysis](screenshots/analysis.png)

### Quality

How far the data can be trusted. It shows how many products were flagged and which rule each one broke, what information is missing most often (serving size is missing in 88% of products), and the limits to keep in mind when reading the dashboard.

![Quality](screenshots/quality.png)

<br>

## What surprised me

**Half of the products have almost no carbs.** 49% have less than 10g per 100g. The median product has 10.5g, but the average is 24.2g, because a few products with almost 100g pull it up.

**"Sugar free" doesn't mean sugar free.** Only 46% of the products that say it on the package have 0.5g of sugar or less. Most of them mean "no added sugar".

**"Whole grain" products have more carbs, not less.** 58g per 100g on average, against 24g for products that don't say it. Same with "gluten free", 49g against 24g. A healthy label is NOT a low carb label.

**Not all carbs are sugar.** Carbs are mostly sugar and starch, and the mix changes a lot. In products with few carbs, like dairy, more than half of the carbs is sugar. In bread, pasta and rice (70 to 80g of carbs) only 29% is sugar, the rest is starch. In sweets (90 to 100g) sugar is back up to 65%.

**4.5% of the products are flagged.** Flagged means their numbers don't add up, like more than 900 kcal per 100g or more sugar than carbs. The most common reason is energy written in kJ instead of kcal, about four times too high.

**The data has an accent.** Open Food Facts started in France and has over a million French products, so France looks like the country that shares the most products with Spain.

<br>

## Using the workbook

Built and tested in Excel for Microsoft 365, version 2611, on Windows. Download `CarbPortions_full.xlsm` from [Releases](https://github.com/Hvezi/T1D-CarbPortions/releases). Windows blocks the macros of files downloaded from the internet, so before opening it, right click the file > Properties, tick Unblock and press OK. Then open it and start from **Home**: each card takes you to a sheet. All the data is already inside, so there is nothing to set up.

<br>

Data from [Open Food Facts](https://world.openfoodfacts.org), available under the [Open Database License](https://opendatacommons.org/licenses/odbl/1-0/).

> [!WARNING]
> This workbook counts carbs and portions only. It doesn't calculate insulin doses, which depend on each person and should be agreed with a doctor.