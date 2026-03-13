# Auto-install any missing packages
packages <- c("shiny", "plotly", "dplyr", "readr", 
              "stringr", "janitor", "here", "bslib", "DT")

missing <- packages[!packages %in% installed.packages()[, "Package"]]
if (length(missing) > 0) install.packages(missing)

library(shiny)
library(plotly)     
library(dplyr)        
library(readr) 
library(stringr)
library(janitor)
library(here)
library(bslib)
library(DT)

food_df <- read_delim(here("data", "food_program_data.csv"), delim = ";") |>
  clean_names() |>
  filter(!is.na(local_areas), !is.na(meal_cost))# only drop rows missing key columns

meal_cost_choices <- c("All", "Free", "Low_cost")   # "Low cost" becomes "Low_cost" after str_replace_all
area_choices <- sort(unique(food_df$local_areas))

app_ui <- page_fillable(
tags$h1("Vancouver Low-Cost Food Programs", style = "padding: 16px 0 8px 16px; font-weight: 700;"),
  layout_sidebar(
    
    sidebar = sidebar(
      tags$h4("Vancouver Food Programs", style = "color: white; font-weight: 900;"),
      tags$hr(),
      padding = 1,
      selectInput("meal_cost", "Meal Cost",
                  choices = meal_cost_choices, selected = "All"),
      tags$hr(),
      selectizeInput("area", "Local Area",
                     choices = area_choices, multiple = TRUE),
      tags$hr(),
      checkboxGroupInput(
        "features", "Features",
        choices = c(
          "Delivery Available",
          "Provides Hampers",
          "Takeout Available",
          "Wheelchair Accessible"
        )
      )
    ),
    
    layout_columns(
      col_widths = 12,
      
      # --- Map ---
      card(
        card_header("Food Program Locations"),
        plotlyOutput("map", height = "450px"),
        full_screen = TRUE
      ),
      
      # --- Info Panel (shown after click) ---
      card(
        card_header("Program Details"),
        uiOutput("click_info")
      )
    )
  )
)

server <- function(input, output, session) {
  
  filtered_df <- reactive({
    dff <- food_df |> filter(!is.na(latitude), !is.na(longitude))
    
    if (input$meal_cost == "Free") {
      dff <- dff |> filter(tolower(meal_cost) == "free")
    } else if (input$meal_cost == "Low_cost") {
      dff <- dff |> filter(grepl("low", tolower(meal_cost)))
    }
    
    if (length(input$area) > 0)
      dff <- dff |> filter(local_areas %in% input$area)
    
    if ("Delivery Available"   %in% input$features)
      dff <- dff |> filter(tolower(delivery_available) == "yes")
    if ("Provides Hampers"     %in% input$features)
      dff <- dff |> filter(tolower(provides_hampers) == "true")
    if ("Takeout Available"    %in% input$features)
      dff <- dff |> filter(tolower(takeout_available) == "yes")
    if ("Wheelchair Accessible" %in% input$features)
      dff <- dff |> filter(tolower(wheelchair_accessible) == "yes")
    
    dff
  })
  
  output$map <- renderPlotly({
    dff <- filtered_df() |>
      mutate(row_idx = row_number())   # ✅ create it as a real column first
    
    plot_ly(
      data = dff,
      type = "scattermapbox",
      lat  = ~latitude,
      lon  = ~longitude,
      mode = "markers",
      marker = list(size = 10, color = "steelblue"),
      text = ~program_name,
      customdata = ~row_idx,           # ✅ now this works
      hovertemplate = "%{text}<extra></extra>"
    ) |>
      layout(
        mapbox = list(
          style  = "open-street-map",
          zoom   = 11,
          center = list(lat = 49.25, lon = -123.12)
        ),
        margin = list(l = 0, r = 0, t = 0, b = 0)
      )
  })
  
  # Capture the clicked point
  clicked_row <- reactive({
    click <- event_data("plotly_click")
    if (is.null(click)) return(NULL)
    
    row_idx <- click$customdata   # the row number we stored earlier
    filtered_df()[row_idx, ]
  })
  
  # Render the info panel
  output$click_info <- renderUI({
    row <- clicked_row()
    
    if (is.null(row))
      return(p(em("Click a point on the map to see program details.")))
    
    email <- ifelse(is.na(row$signup_email),        "Not available", row$signup_email)
    phone <- ifelse(is.na(row$signup_phone_number), "Not available", row$signup_phone_number)
    
    div(
      h4(row$program_name),
      p(row$description),
      tags$hr(),
      layout_columns(
        col_widths = c(6, 6),
        div(
          p(strong("Organization: "),  row$organization_name),
          p(strong("Address: "),       row$location_address),
          p(strong("Area: "),          row$local_areas),
          p(strong("Meal Cost: "),     row$meal_cost),
          p(strong("Status: "),        row$program_status)
        ),
        div(
          p(strong("Email: "),      email),
          p(strong("Phone: "),      phone),
          p(strong("Delivery: "),   row$delivery_available),
          p(strong("Takeout: "),    row$takeout_available),
          p(strong("Wheelchair: "), row$wheelchair_accessible)
        )
      )
    )
  })
  
}

shinyApp(app_ui, server)





