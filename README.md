# Vancouver Low-cost Food Programs Dashboard

An interactive Shiny dashboard for exploring food programs across Vancouver neighbourhoods. Users can filter by meal cost, local area, and program features, then click any map location to view program details and contact information.

## Post Cloud Deployment Link

https://019ce58d-6a61-c081-3931-f165c2089279.share.connect.posit.cloud/

---

## Package Installation

Open R or RStudio and run:

```r
install.packages(c(
  "shiny",
  "plotly",
  "dplyr",
  "readr",
  "stringr",
  "janitor",
  "here",
  "bslib",
  "DT"
))
```

---

## How to Run

1. Clone or download this repository and open the project in RStudio
2. Make sure the data file is located at `data/food_program_data.csv` relative to the project root
3. Open `app.R` and click **Run App**, or run from the console:

```r
shiny::runApp()
```
