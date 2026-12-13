#--------INFO-------------------------------------------------------------------
# This file includes the function for mapping transitions between two 
# Koppen-Geiger classifications, over time and between scenarios
#
# kgc_transitions - calculates and maps class transitions between two 
#                   classification rasters, and saves .tif, .png, _codes.csv 
#                   (transition code to a label that follows a "from | to" 
#                   structure), and _counts.csv (count of pixels per type of 
#                   transition)
#-------------------------------------------------------------------------------
# PACKAGES =====================================================================
library(terra)
library(tmap)

source("KoppenGeigerClassifications/R/00_keys.R")

# TRANSITIONS ==================================================================
# Calculates and maps class transitions between two classification rasters. 
# Each transition is encoded as (from code * 100) + (to code). For example, 
# Cfb (15) to Cfa (14) = 1514. Cells with no change are 0. 
#
# Inputs: 
#   t1, t2 - classification rasters (t1 = "from", t2 = "to")
#   file_name - output path without extension
#   title - map title
#   subtitle - map subtitle
#   key - all_key (3-letter classes) or major_key (5 major classes)


kgc_transitions <- function(t1, t2, file_name, title, subtitle, key) {
  compareGeom(t1, t2)
  
  a <- t1; b <- t2
  levels(a) <- NULL; levels(b) <- NULL
  
  transition <- ifel(a == b, 0, a * 100 + b)
  
  transition <- as.int(transition)
  
  values <- sort(unique(values(transition, na.rm=TRUE)))
  
  from <- key$class_name[match(values %/% 100, key$class_code)]
  to   <- key$class_name[match(values %% 100,  key$class_code)]
  
  levels(transition) <- data.frame(
    value = values,
    transition = ifelse(values ==0, "No Transition", paste(from,  " | ", to)))
  
  map <- tm_shape(transition) +
    tm_graticules(n.x = 5, n.y = 5, alpha = 0.6) +
    tm_raster(col.scale = tm_scale_categorical(
      values = c("grey85", hcl.colors(length(values) - 1, "Dark 3")),
      n.max = 100),
      col.legend = tm_legend(title = "Transition")) +
    tm_title(title, 
             size = 1.5, position = tm_pos_out("center", "top")) +
    tm_title(subtitle, 
             size = 0.8, position = tm_pos_out("center", "top"))
  
  print(map)
  
  tmap_save(map, paste0(file_name, ".png"))
  
  writeRaster(transition, paste0(file_name, ".tif"), overwrite = TRUE)
  write.csv(cats(transition)[[1]], paste0(file_name, "_codes.csv"), row.names = FALSE)
  write.csv(freq(transition), paste0(file_name, "_counts.csv"), row.names = FALSE)
      
  transition
}


