# Workbook formulas

Every formula of the workbook and what each part does. Lines that start with -- are explanations, not part of the formula.

<br>

## Search

### B11

```
=LET(
    Matches,ISNUMBER(SEARCH(SearchTerm,tblProducts[search_name])),
    -- checks if the text in SearchTerm is in the column search_name: TRUE (1) if it is, FALSE (0) if not.
    sorted,SORTBY(FILTER(tblProducts,Matches),FILTER(tblProducts[nutrition_check],Matches),-1,FILTER(ISNUMBER(SEARCH("nutrition",tblProducts[data_quality_errors_tags])), Matches),1,FILTER(tblProducts[unique_scans_n],Matches),-1),
    -- takes the matching products, with all their columns, and sorts them: nutrition_check first ("OK" before "Check"), then the ones without a nutrition error, then unique_scans_n from most to fewest.
    page,TAKE(DROP(sorted,(PageNumber-1)*ResultLimit),ResultLimit),
    -- sets the rows of each page. It drops (page − 1) × rows per page from sorted and keeps the next ones: page 3 with 50 rows is (3 − 1) × 50 = 100, so DROP removes the first 100 and TAKE keeps 50.
    carbs,CHOOSECOLS(page,15),
    -- column 15 of page, the carbs per 100g.
    photo,IFERROR(IMAGE(CHOOSECOLS(page,4)),"–"),
    -- shows the image of column 4 of page, or "–" if it gives an error.
    data,IFS(CHOOSECOLS(page,30)="Check","⚠ Check label",ISNUMBER(SEARCH("nutrition",CHOOSECOLS(page,27))),"Minor issue",TRUE,"✓"),
    -- two conditions: if column 30 of page says "Check", Check label. If column 27 contains "nutrition", Minor issue. If neither, ✓.
    table,HSTACK(CHOOSECOLS(page,1,2,3,11),carbs,carbs/10,CHOOSECOLS(page,17,13,16,12),data),
    -- sets the final order of the columns: picks them and puts carbs/10, the portions, after the carbs.
    IF(SearchTerm="","",IF(OR(Matches),IFERROR(HSTACK(photo,IF(table="","–",table)),"No more pages"),"No results"))
    -- if the search is empty, nothing. If there are matches, the results, starting with the photo and with "–" in empty cells. If the page doesn't exist, "No more pages". If nothing matches, "No results".
)
```

### N7 (SearchTotal)

```
=COUNTIF(tblProducts[search_name], "*" & SearchTerm & "*")
-- counts the products whose search_name contains SearchTerm, the same check as Matches.
```

### K7

```
=IF(OR(SearchTerm = "", SearchTotal = 0), "", "of " & ROUNDUP(SearchTotal / ResultLimit, 0))
-- searchTotal divided by the rows per page, rounded up. Empty if there is no search or no match.
```

### C8

```
=IF(OR(SearchTerm = "", SearchTotal = 0), "", "Showing " & (PageNumber - 1) * ResultLimit + 1 & "–" & MIN(PageNumber * ResultLimit, SearchTotal) & " of " & TEXT(SearchTotal, "#,##0"))
-- the first row is the rows dropped plus 1, and the last one is page × rows per page, never more than the total.
```

### N11 to N110

```
=IF(C11 = "", "", HYPERLINK("https://es.openfoodfacts.org/product/" & C11, "View"))
-- link to the product page, built from the barcode of the same row. Empty if the row has no product. It is one formula per row because links inside B11's results can't be clicked.
```

<br>

## Calculator

### E14 to E23 (Product)

```
=IF([@Barcode] = "", "", LET(n, XLOOKUP([@Barcode], tblProducts[code], tblProducts[product_name], "Not found"), IF(LEN(n) > 36, LEFT(n, 35) & "…", n)))
-- if Barcode is empty, nothing. n is the name of the product: XLOOKUP looks for the barcode of this row in tblProducts[code] and returns its product_name, or "Not found". If n has more than 36 characters, it shows the first 35 and "…", otherwise n.
```

### F14 to F23 (Carbs)

```
=IF(OR([@Barcode] = "", [@[Amount (g or ml)]] = ""), "", LET(c, XLOOKUP([@Barcode], tblProducts[code], tblProducts[carbohydrates_100g], ""), IF(c = "", "", ROUND(c * [@[Amount (g or ml)]] / 100, 1))))
-- if Barcode or Amount is empty, nothing. c is the carbs per 100g of the product, found the same way as n. Then c × Amount ÷ 100, rounded to 1 decimal: 50 × 60 ÷ 100 = 30.
```

### G14 to G23 (Portions)

```
=IF([@[Carbs (g)]] = "", "", ROUND([@[Carbs (g)]] / 10, 1))
-- if Carbs is empty, nothing. Otherwise the carbs divided by 10, rounded to 1 decimal.
```

### D9 (total carbs)

```
=TEXT(SUM(tblMeal[Carbs (g)]),"0.0")&"g"
-- the sum of the Carbs column as text with 1 decimal, and "g" at the end. The screen of the calculator shows this cell.
```

### D10 (total portions)

```
=TEXT(SUM(tblMeal[Carbs (g)])/10,"0.0")
-- the sum of the Carbs column divided by 10, with 1 decimal. It doesn't add up the Portions column, because those are already rounded and the errors would add up: it rounds only once, at the end.
```

<br>

## Quality

### AI7 to AI10

```
=ROWS(tblProducts)
-- number of rows in tblProducts: the products in the file.
=COUNTIF(tblProducts[nutrition_check],"OK")
-- counts the rows of nutrition_check that say "OK": the validated products.
=COUNTIF(tblProducts[nutrition_check],"Check")
-- the same, but "Check": the flagged products.
=COUNTIFS(tblProducts[nutrition_check],"OK",tblProducts[data_quality_errors_tags],"*nutrition*")
-- counts the products that say "OK" and whose Open Food Facts errors contain "nutrition", both at once: the minor issues.
```

### AJ7 to AJ10 and AK8

```
=TEXT(AI7,"#,##0")
-- the number of the same row in AI with a thousands separator. The cards show these cells.
=TEXT(AI8/AI7,"0.0%")&" of the file"
-- validated products divided by the products in the file, as a %.
```

### AI13 to AI17

```
=SUM(IF(tblProducts[sugars_100g] > tblProducts[carbohydrates_100g], 1, 0))
-- 1 if sugars is bigger than carbs, 0 if not, row by row, and then the sum: how many products have more sugar than carbs.
=SUM(IF((tblProducts[fat_100g] <> "") * (tblProducts[saturated-fat_100g] > tblProducts[fat_100g]), 1, 0))
-- 1 if fat is not empty and saturated fat is bigger than fat, both in the same row. An empty fat would count as 0 and flag products that only lack the data.
=SUM(IF(tblProducts[fat_100g] + tblProducts[carbohydrates_100g] + tblProducts[proteins_100g] > 105, 1, 0))
-- 1 if fat, carbs and protein add up to more than 105g. 100g of product can't hold more than 100g of nutrients, and the 5 extra are for rounding.
=COUNTIF(tblProducts[energy-kcal_100g],">900")
-- counts the products with more than 900 kcal per 100g. Pure fat has about 900.
=LET(
    kcal,     tblProducts[energy-kcal_100g],
    carbs,    tblProducts[carbohydrates_100g],
    protein,  tblProducts[proteins_100g],
    fat,      tblProducts[fat_100g],
    polyols,  tblProducts[polyols_100g],
    fiber,    tblProducts[fiber_100g],
    -- the first six take a column of tblProducts each.
    expected, 4 * (carbs - polyols) + 2.4 * polyols + 4 * protein + 9 * fat + 2 * fiber,
    -- the kcal the product should have, with the EU factors: each number is the kcal of 1g of that nutrient.
    gap,      ABS(kcal - expected),
    -- the kcal of the label minus the expected ones, without the sign.
    SUM(IF((kcal <> "") * (protein <> "") * (fat <> "") * (gap > 50) * (gap > 0.5 * expected), 1, 0))
    -- 1 if kcal, protein and fat are not empty, the gap is more than 50 kcal and more than half of expected. Then the sum.
)
```

### AK13

```
=SORTBY(AH13:AI17,AI13:AI17,1)
-- the five rules sorted from fewest to most products. The chart reads this list, so the longest bar ends up on top.
```

### AI21 to AI26

```
=COUNTBLANK(tblProducts[sugars_100g])/ROWS(tblProducts)
-- counts the empty cells of sugars_100g and divides them by the rows of tblProducts: the share without the data.
=COUNTBLANK(tblProducts[fiber_100g])/ROWS(tblProducts)
-- the same with fiber_100g.
=COUNTBLANK(tblProducts[serving_quantity])/ROWS(tblProducts)
-- the same with serving_quantity.
=COUNTBLANK(tblProducts[brands_en])/ROWS(tblProducts)
-- the same with brands_en.
=COUNTBLANK(tblProducts[main_category_en])/ROWS(tblProducts)
-- the same with main_category_en.
=1-SUM(COUNTIF(tblProducts[nutriscore_grade],{"a","b","c","d","e"}))/ROWS(tblProducts)
-- COUNTIF counts the products with each grade from a to e, SUM adds them up and 1 minus that share is the share without a grade. Not COUNTBLANK, because "not-applicable" is not empty but isn't a grade either.
```

### AK21

```
=SORTBY(AH21:AI26,AI21:AI26,1)
-- the same as AK13, for the missing data chart.
```

<br>

## Settings

### C3, C5 and C17

```
=HYPERLINK("https://world.openfoodfacts.org/data", "Open Food Facts")
=HYPERLINK("https://opendatacommons.org/licenses/odbl/1-0/", "Open Database License (ODbL)")
=HYPERLINK("https://github.com/Hvezi/T1D-CarbPortions", "github.com/Hvezi/T1D-CarbPortions")
-- a link with the text that shows in the cell: the data source, its license and this repository.
```

### C9

```
=ROWS(tblProducts)
-- number of rows in tblProducts: the products in the workbook.
```

The rest of the cells are typed by hand.

<br>

## Data model (DAX)

### Columns

Calculated row by row inside the data model, so they don't exist in the Data sheet.

### carb_band

```
= VAR b = MIN(FLOOR([carbohydrates_100g], 10), 90)
  RETURN b & "-" & b + 10 & "g"
-- the 10g interval of the product. FLOOR rounds the carbs down to the 10 below: 24.5 becomes 20, so "20-30g". MIN puts products with exactly 100g in the last interval, "90-100g".
```

### sugar_free, whole_grain and gluten_free

```
= IF(SEARCH("sin azucar", [search_name], 1, 0) + SEARCH("sugar free", [search_name], 1, 0) + SEARCH("0% azucar", [search_name], 1, 0) + SEARCH("zero", [search_name], 1, 0) > 0, "Yes", "No")
-- "Yes" if the name says it. SEARCH gives 0 when it doesn't find the text, so if any of the words is there, the sum is above 0.
-- whole_grain looks for "integral", "whole grain", "wholegrain" and "whole wheat", and gluten_free for "sin gluten", "gluten free" and "glutenfree".
```

### brand_type

```
= VAR b = [search_brand]
  VAR matches = COUNTROWS(FILTER(tblPrivateLabels, b = tblPrivateLabels[brand] || LEFT(b, LEN(tblPrivateLabels[brand]) + 1) = tblPrivateLabels[brand] & " "))
  RETURN IF(b = "", "Unknown brand", IF(matches > 0, "Private labels", "Other brands"))
-- matches counts the supermarket brands that are the brand of the product, or that it starts with followed by a space ("carrefour bio" starts with "carrefour ").
-- no brand gives "Unknown brand", at least one match gives "Private labels", and the rest are "Other brands".
```

### main_brand

```
= VAR b = [search_brand]
  VAR p = SEARCH(",", b, 1, 0)
  RETURN IF(p = 0, b, TRIM(LEFT(b, p - 1)))
-- the first brand of the product. p is where the first comma is: if there is none, the whole brand, and if there is one, the text before it. "hacendado, mercadona" gives "hacendado".
```

### name_and_brand

```
= [product_name] & IF(ISBLANK([brands_en]), "", " · " & [brands_en])
-- the name and the brand together, for the most scanned list, so two products with the same name and a different brand don't merge into one row.
```

### Measures

```
Products := CALCULATE(COUNTROWS(tblProducts), tblProducts[nutrition_check] = "OK")
Products % := DIVIDE([Products], CALCULATE([Products], ALLSELECTED(tblProducts)))
Sugar % := VAR s = CALCULATE(SUM(tblProducts[sugars_100g]), tblProducts[nutrition_check] = "OK", NOT ISBLANK(tblProducts[sugars_100g])) VAR c = CALCULATE(SUM(tblProducts[carbohydrates_100g]), tblProducts[nutrition_check] = "OK", NOT ISBLANK(tblProducts[sugars_100g])) RETURN DIVIDE(s, c)
Avg carbs := CALCULATE(AVERAGE(tblProducts[carbohydrates_100g]), tblProducts[nutrition_check] = "OK")
Avg sugars := CALCULATE(AVERAGE(tblProducts[sugars_100g]), tblProducts[nutrition_check] = "OK")
Carbs with label := VAR c = IF(HASONEVALUE(tblLabels[Label says]), VALUES(tblLabels[Label says])) RETURN CALCULATE([Avg carbs], FILTER(tblProducts, SWITCH(c, "Sugar free", tblProducts[sugar_free], "Whole grain", tblProducts[whole_grain], "Gluten free", tblProducts[gluten_free]) = "Yes"))
Carbs without label := VAR c = IF(HASONEVALUE(tblLabels[Label says]), VALUES(tblLabels[Label says])) RETURN CALCULATE([Avg carbs], FILTER(tblProducts, SWITCH(c, "Sugar free", tblProducts[sugar_free], "Whole grain", tblProducts[whole_grain], "Gluten free", tblProducts[gluten_free]) = "No"))
Portions per 100 g := CALCULATE(AVERAGE(tblProducts[carbohydrates_100g]), tblProducts[nutrition_check] = "OK") / 10
Scans ES := CALCULATE(SUM(tblProducts[unique_scans_n]), tblProducts[nutrition_check] = "OK", tblProducts[countries_tags] = "en:spain")
Also sold in := VAR t = IF(HASONEVALUE(tblCountries[tag]), VALUES(tblCountries[tag])) RETURN CALCULATE([Products], FILTER(tblProducts, SEARCH(t, tblProducts[countries_tags], 1, 0) > 0))
Also sold in % := DIVIDE([Also sold in], [Products])
Median carbs := CALCULATE(MEDIAN(tblProducts[carbohydrates_100g]), tblProducts[nutrition_check] = "OK")
Carb-free % := DIVIDE(CALCULATE([Products], tblProducts[carbohydrates_100g] <= 0.5), [Products])
Sugar-free % := DIVIDE(CALCULATE([Products], tblProducts[sugars_100g] <= 0.5, NOT ISBLANK(tblProducts[sugars_100g])), CALCULATE([Products], NOT ISBLANK(tblProducts[sugars_100g])))
Brands := CALCULATE(DISTINCTCOUNT(tblProducts[main_brand]), tblProducts[nutrition_check] = "OK", tblProducts[main_brand] <> "")
```

- **CALCULATE** runs a calculation with extra filters. Almost every measure adds `nutrition_check = "OK"`, so only validated products count.
- **Products %:** the products of a row divided by all the products. ALLSELECTED ignores the row (an interval, a brand type) but keeps the filters the user picked.
- **Sugar %:** all the sugar divided by all the carbs of the group, counting only products that have sugar data.
- **Carbs with label / without label:** HASONEVALUE and VALUES read which label the row is about ("Sugar free"). SWITCH picks the column of that label, and FILTER keeps the products with "Yes", or with "No".
- **Scans ES:** scans of the products sold only in Spain.
- **Also sold in:** reads the tag of the country ("en:france") and counts the products whose list of countries contains it. *Also sold in %* divides that by all the products.
- **Carb-free % and Sugar-free %:** products with 0.5g or less per 100g, divided by all products. For sugar, only products with sugar data count, on both sides of the division.
- **Brands:** DISTINCTCOUNT counts each brand once. `<> ""` leaves out products without a brand, which would count as one more brand.

<br>

## AnalysisData

CUBEVALUE asks the data model for one number: a measure, with some filters. The filters of the dashboard go in by name (*Slicer_carb_band*, *Slicer_brand_type*…), so these cells change when the user filters, like a pivot table.

### F3 to F12 (carb chart)

```
=CUBEVALUE("ThisWorkbookDataModel", Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Products]", "[tblProducts].[carb_band].&[" & E3 & "]") / CUBEVALUE("ThisWorkbookDataModel", Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Products]")
-- the products of the interval in column E divided by all the products: the share of each interval.
-- the carb interval filter is left out on purpose, because this chart is already split by interval.
-- the intervals in E3:E12 are typed as text ('0-10g), so Excel doesn't turn them into dates.
```

### F18 to F27 (sugar chart)

```
=CUBEVALUE("ThisWorkbookDataModel", Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Sugar %]", "[tblProducts].[carb_band].&[" & E18 & "]")
-- the share of the carbs that is sugar, for the interval in column E. The intervals in E18:E27 are typed as text too.
```

### G18 to J27 (colours of the sugar chart)

```
=IF(F18>=0.5, F18, NA())
-- G: copies the value only if it is 50% or more.
=IF(AND(F18>=0.4, F18<0.5), F18, NA())
-- H: only from 40% to 50%.
=IF(AND(F18>=0.3, F18<0.4), F18, NA())
-- I: only from 30% to 40%.
=IF(F18<0.3, F18, NA())
-- J: only below 30%.
-- each column is one colour of the chart, and charts don't draw #N/A, so each interval shows one point in the colour of its range. When a filter changes the value, the point changes colour.
```

### D122 to D138 (map)

```
=CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Also sold in %]", "[tblCountries].[Country].&[" & B122 & "]")
-- the share of the products that are also sold in the country of that row. Filled maps can't read pivot tables, so the map reads this column.
```

### B140 to B142 (map card)

```
=XLOOKUP(MAX(tblCountries[Also sold in %]), tblCountries[Also sold in %], tblCountries[Country])
-- the country with the highest share: MAX finds the share and XLOOKUP returns its country.
=TEXT(MAX(tblCountries[Also sold in %]), "0.00%")
-- that share as a % with 2 decimals.
=TEXT(CUBEVALUE("ThisWorkbookDataModel", "[Measures].[Also sold in]", "[tblCountries].[Country].&[" & B140 & "]", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free), "#,##0") & " products"
-- the number of products also sold in that country.
```

### B147, B150, B153, B156 and B159 (key numbers)

```
=TEXT(CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Products]"), "#,##0")
-- products.
=TEXT(CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Median carbs]"), "0.0") & "g"
-- median carbs.
=TEXT(CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Carb-free %]"), "0.0%")
-- carb-free products.
=TEXT(CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Sugar-free %]"), "0.0%")
-- sugar-free products.
=TEXT(CUBEVALUE("ThisWorkbookDataModel", Slicer_carb_band, Slicer_brand_type, Slicer_sugar_free, Slicer_whole_grain, Slicer_gluten_free, "[Measures].[Brands]"), "#,##0")
-- brands.
-- the same formula in each card, with another measure and format. TEXT gives the number its format, because CUBEVALUE overwrites the format of the cell.
```
