#A.Brewer
#R code to summarize Coastal WavFileSpecies doc from Coastal database for Makara


#load packages
library(tidyverse)

#setwd
setwd("C:/Users/arial.brewer/Desktop/Coastal data/")

#load data
data <- read.csv("WavFileSpecies.csv") %>% 
  mutate(Date = as_date(Date))

#set Makara species codes
species_codes <- c(
  "Killer.whale"   = "KIWH",
  "Gray.whale"     = "GRWH",
  "Humpback.whale" = "HUWH",
  "Sperm.whale"    = "SPWH",
  "Unid.dolphins"  = "UNDO")   

#long format: one row per recorder/date/species detection
coastal_daily_detections_long <- data %>%
  pivot_longer(all_of(names(species_codes)), names_to = "species", values_to = "present") %>%
  filter(present == 1) %>%                      #keep detections only
  group_by(`Recorder.Name`, Date, species) %>%  #one row per day per species
  summarise(
    comments = paste(unique(na.omit(Comments)), collapse = "; "),
    kw_type  = paste(unique(na.omit(`Killer.whale.type`)), collapse = "; "),
    kw_pod   = paste(unique(na.omit(`Killer.whale.pod`)),  collapse = "; "),
    .groups  = "drop") %>%
  mutate(
    start = as.POSIXct(Date, tz = "UTC"),       #start and end of the UTC day
    end   = start + hours(23) + minutes(59),
    detection_start_datetime = format(start, "%Y-%m-%dT%H:%M:%SZ"),
    detection_end_datetime   = format(end,   "%Y-%m-%dT%H:%M:%SZ"),
    detection_sound_source_code = unname(species_codes[species]),
    #killer whale type/pod go only on killer whale rows
    detection_comments = str_squish(paste(
      if_else(species == "Killer.whale", paste0("type: ", kw_type, " pod: ", kw_pod), ""), comments))) %>%        
  select(-start, -end, -kw_type, -kw_pod, -comments) %>%
  relocate(detection_start_datetime, detection_end_datetime, .after = Date)

#save new csv
write_csv(coastal_daily_detections_long, "coastal_daily_detections_long.csv")

