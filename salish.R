#A.Brewer
#R code to summarize Salish Sea detection sheets for Makara


#load packages
library(tidyverse)
library(readxl)

#setwd
setwd("C:/Users/arial.brewer/Desktop/Salish Sea data/")

#load data
data <- read_excel("Datasheet_TTP 2024_UTC_jst.xlsx") %>% 
  mutate(Date = as_date(Date))


#set Makara species codes
species_codes <- c(
  "Oo"   = "KIWH",
  "Er"     = "GRWH",
  "Mn" = "HUWH",
  "Pm"    = "SPWH",
  "Unid_Dol"  = "UNDO")   

#long format: one row per recorder/date/species detection
daily_detections_long <- data %>%
  pivot_longer(all_of(names(species_codes)), names_to = "species", values_to = "present") %>%
  filter(present == 1) %>%                      #keep detections only
  group_by(Date, species) %>%  #one row per day per species
  summarise(
    Oo_pod   = paste(unique(na.omit(`Oo_pod`)),  collapse = "; "),
    .groups  = "drop") %>%
  mutate(
    start = as.POSIXct(Date, tz = "UTC"),       #start and end of the UTC day
    end   = start + hours(23) + minutes(59),
    detection_start_datetime = format(start, "%Y-%m-%dT%H:%M:%SZ"),
    detection_end_datetime   = format(end,   "%Y-%m-%dT%H:%M:%SZ"),
    detection_sound_source_code = unname(species_codes[species]),
    detection_comments = str_squish(paste(
      if_else(species == "Oo", paste0(" pod: ", Oo_pod), "")))) %>%        
  select(-start, -end, -Oo_pod) %>%
  relocate(detection_start_datetime, detection_end_datetime, .after = Date)

#save new csv
write_csv(daily_detections_long, "daily_detections_long.csv")

