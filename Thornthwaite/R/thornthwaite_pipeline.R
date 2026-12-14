#-------------------INFO--------------------------------------------------------
#This is the pipeline for the Thornthwaite classififications
#1 loads necessary packages and 
#2 Use the reticulate package to run the python code to classify thornthwaite 
#classes for hawaii 
#3 Use the reticulate package to run the python code to calculate the 
#thornthwaite change 
#3 Calculates area statistics for the state, each island, climate divisions, 
#and elevation bands for the contemporary data 
#4 The same area statistics are calculated for the future scenarios 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)
library(reticulate)
py_require("rasterio")
py_require("pandas")

#FOLDER SETUP ==================================================================
#create thornthwaire results folder if it does not exist
if (!dir.exists("Thornthwaite/results")){
  dir.create("Thornthwaite/results")}

#THORNTHWAITE PIPELINE =========================================================
source_python("Thornthwaite/Python/thornthwaite_classification.py")
source_python("Thornthwaite/Python/class_transition.py")
source("Thornthwaite/R/02_area_calculation.R")
source("Thornthwaite/R/03_future_area_calculations.R")