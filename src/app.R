library(shiny)
library(plotly)     
library(dplyr)        
library(readr) 
library(jsonlite)

raw <- fromJSON(url)
data <- raw$results

meal_cost_choices <- c("All", "Free", "Low-cost")
area_choices <- sort(unique(na.omit(as.character(df$local_areas))))

area_choices




