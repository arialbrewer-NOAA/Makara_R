#Checking templates in R before Makara upload


## install.package
# remotes::install_github("jeffwalkernoaa/makaraValidatr")

#load libraries
library(makaraValidatr)



#validate all in folder
validate_submission("C:/Users/arial.brewer/Desktop/Salish Sea data/Final CSVs")


#Only check some templates
validate_submission("C:/Users/arial.brewer/Desktop/Coastal data/Final CSVs/", tables = c("detections"))
