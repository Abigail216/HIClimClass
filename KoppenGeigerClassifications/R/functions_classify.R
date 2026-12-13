#--------INFO-------------------------------------------------------------------
# This file includes functions for the Koppen-Geiger classification workflow: 
# loading 12 monthly climate rasters, classifying into 3-letter classes,
# converting into major classes, and saving .tif and .png results. 
#
# month_labels     - month labels in the format used in file names
# load_source      - load 12 monthly rasters into a 12-layer raster
# classify_kgc     - classifies temperature and precipitation into 3-letter 
#                    classification and saves a .tif
# map_kgc          - maps a 3-letter classification and saves a .png
# run_kgc          - runs the full 3-letter classification workflow
# to_major         - converts a 3-letter Koppen Geiger map (codes 1-30) to 
#                    major classes (1-5)
# map_major        - maps major classification and saves a .png
# run_major        - runs the full major classification workflow
#-------------------------------------------------------------------------------
# PACKAGES =====================================================================
library(terra)
library(tmap)
library(macroBiome)

source("KoppenGeigerClassifications/R/00_keys.R")

# DATA LOADING =================================================================
# Creates month labels in the format used in file names
#
# Inputs: 
#   month_format - "lower" (january), "title" (January), "abb_lower" (jan),
#                  "abb" (Jan), "num2" (01), or "num" (1)

month_labels <- function(month_format) {
  switch(month_format,
         lower     = tolower(month.name),     # january
         title     = month.name,              # January
         abb_lower = tolower(month.abb),      # jan
         abb       = month.abb,               # Jan
         num2      = sprintf("%02d", 1:12),   # 01
         num       = as.character(1:12),      # 1
         stop("Unknown month_format: ", month_format)
  )
}

# Loads 12 monthly rasters into a 12-layer raster
#
# Inputs: 
#   data_dir - Folder with the monthly data files for climate variable of 
#              interest
#   pattern - file naming pattern with one %s where the month goes
#   month_format - month format used in file names (see month_labels)
#   prefix - layer name prefix ("P" for precipitation, "T" for temperature)

load_source <- function(data_dir, pattern, month_format, prefix) {
  files <- file.path(data_dir, sprintf(pattern, month_labels(month_format)))
  r <- terra::rast(files)
  names(r) <- paste0(prefix,"_",month.abb)
  r
}


# 3-LETTER CLASSES =============================================================
# Classifies monthly temperature and precipitation into 3-letter Koppen-Geiger 
# classes (codes 1-30) and saves the .tif
#
# Inputs:
#   temp - 12-layer monthly temperature raster (degrees C)
#   prcp - 12-layer monthly precipitation raster (mm/month)
#   file_name - output path without extension

classify_kgc <- function (temp, prcp, file_name) {
  result <- cliKoppenGrid(temp, prcp, verbose = FALSE)
  levels(result) <- all_key
  writeRaster(result, paste0(file_name, ".tif"), overwrite = TRUE)
  result
}

# Maps a 3-letter classification and saves png
#
# Inputs: 
#   result - 3-letter classification raster (ouput of classify_kgc)
#   file_name - ouput path without extension
#   map_subtitle - map subtitle

map_kgc <- function (result, file_name, map_subtitle){
  map <- tm_shape(result)+
            tm_graticules(n.x = 5, n.y = 5, alpha = 0.6)+
            tm_raster(
              col.scale = tm_scale_categorical(
                values = kgc_colors,
                levels = all_key$class_name,
                levels.drop = TRUE
              ), 
              col.legend = tm_legend(title = "Legend"))+
            tm_title("Koppen-Geiger Climate Classifications of Hawaii", 
                     size = 1.5, position = tm_pos_out("center", "top")) +
            tm_title(map_subtitle, 
                     size = 0.8, position = tm_pos_out("center", "top")) +
            tm_compass(position = tm_pos_in("LEFT", 
                                            "BOTTOM"))
  tmap_save(map, paste0(file_name, ".png"))
  print(map)
}

# Runs the full 3-letter workflow: classifies, saves .tif map, saves .png map
#
# Inputs: 
#   temp - 12-layer monthly temperature raster, or path to a 12-layer file
#   prcp - 12-layer monthly precipitation raster, or path to a 12-layer file
#   file_name - output path without extension
#   map_subtitle - map subtitle (based on input data)

run_kgc <- 
  function (temp, prcp, file_name, map_subtitle) {
    if(is.character(temp)) temp <- rast(temp)
    if(is.character(prcp)) prcp <- rast(prcp)
    #converts 0-360 longitudes(used by the future data) to -180-180
    if(xmin(temp) > 180) temp <- shift(temp, dx = -360)
    if(xmin(prcp) > 180) prcp <- shift(prcp, dx = -360)
    result <- classify_kgc(temp, prcp, file_name)
    map_kgc(result, file_name, map_subtitle)
    result
  }


# MAJOR CLASSES ===============================================================
# Converts a 3-letter classification (codes 1-30) to major classes (codes 1-5)
# using the first letter of each class name, and saves the .tif
#
# Inputs: 
#   x - 3-letter classification raster (codes from all_key)
#   file_name - output path without extension

to_major <- function(x, file_name) {
  first_letter <- substr(all_key$class_name, 1, 1)
  major_code <- match(first_letter, major_key$class_name)
  reclass_scheme <- cbind(all_key$class_code, major_code)
  
  levels(x) <- NULL
  result <- classify(x, reclass_scheme)
  levels(result) <- major_key
  writeRaster(result, paste0(file_name, ".tif"), overwrite = TRUE)
  result
}

# Maps a major-class classification and saves the .png
#
# Inputs: 
#   x - major class raster (output of to_major)
#   file_name - output path without extension
#   map_subtitle - map subtitle

map_major <- function(x, file_name, map_subtitle) {
  map <- tm_shape(x)+
    tm_graticules(n.x = 5, n.y = 5, alpha = 0.6)+
    tm_raster(
      col.scale = tm_scale_categorical(
        values = major_colors,
        levels = major_key$class_name,
        levels.drop = TRUE
      ), 
      col.legend = tm_legend(title = "Legend"))+
    tm_title("Major Koppen-Geiger Climate Classes of Hawaii", 
             size = 1.5, position = tm_pos_out("center", "top")) +
    tm_title(map_subtitle, 
             size = 0.8, position = tm_pos_out("center", "top")) +
    tm_compass(position = tm_pos_in("LEFT", 
                                    "BOTTOM"))
  tmap_save(map, paste0(file_name, ".png"))
  print(map)
}
  
# Runs the full major-class workflow: convert, save .tif, save .png
#
# Inputs: 
#   x - 3-letter classification raster
#   file_name - output path without extension
#   map_subtitle - map subtitle
  
run_major <- function(x, file_name, map_subtitle){
  result <- to_major(x, file_name)
  map_major(result, file_name, map_subtitle)
  result
}




