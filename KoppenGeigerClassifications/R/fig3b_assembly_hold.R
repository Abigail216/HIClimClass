# INFO ==============================================================================
# purpose: create supplemental figures that show percent area of each climate class  
# usable for holdridge and thornthwaite. 
# run before fig3_assembly

# load required packages ==============================================================
library(sf)
library(tidyverse)
library(ggplot2)
library(terra)
library(dplyr)
library(patchwork)

# SETUP patchwork# SETUP ===========================================================================
# read in 
elev_bands <- st_read("HI_KGC layers/elev_contours/elev_bands.shp")
st_transform(elev_bands, "EPSG:4326")

class_key <- read.csv("future climatology/HOLDRIDGE/holdridge_lookup.csv") # CHANGE TO UR LOOKUP KEY PATH, THORN/HOLD

contemporary <- rast("contemporary_climatology/holdridge_contemporary.tif") # CHANGE TO UR LOOKUP KEY PATH, THORN/HOLD
project(contemporary, "EPSG:4326")

# CALCULATE STATS =================================================================
# create function 
calc_class_areas <- function(class) { 
  areas <- terra::expanse(class, unit = "km", byValue = TRUE)
  
  key <- class_key
  
  out <- data.frame(
    class_code = areas$value, 
    class_name = key$label[match(areas$value, key$ID)], # CHANGE 'class_label' TO ID COLUMN NAME AND 'color_id' TO CODE COLUMN NAME
    area_km_2 = round(areas$area)
  )
  
  
  out$percent <- round(100 * out$area_km_2 / sum(out$area_km_2), 2)
  
  out
  
}

calc_class_areas_by_poly <- function(shp, ID_column, ID_of_interest, raster){
  poly <- shp %>% 
    dplyr::filter(!!rlang::sym(ID_column) == ID_of_interest)  
  mask <- terra::mask(raster, poly)
  areas <- calc_class_areas(mask)
  out <- areas %>%
    select(class_name, percent)
  
  out 
}


# calculate area of each kg class by elevation band 
elev_0_300 <- calc_class_areas_by_poly(shp = elev_bands, 
                                       ID_column = "band", 
                                       ID_of_interest = "0-300", 
                                       raster = contemporary)  
elev_300_1000 <- calc_class_areas_by_poly(shp = elev_bands, 
                                          ID_column = "band", 
                                          ID_of_interest = "300-1000", 
                                          raster = contemporary)
elev_1000_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                           ID_column = "band", 
                                           ID_of_interest = "1000-2200", 
                                           raster = contemporary)
elev_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                      ID_column = "band", 
                                      ID_of_interest = "2200", 
                                      raster = contemporary)

# structure df 
fig_table <- class_key%>% 
  select(label) %>% # CHANGE TO THE NAME OF ID COLUMN IN KEY 
  left_join(elev_0_300 %>% rename(elev_0_300 = percent), by = join_by(label == class_name)) %>%
  left_join(elev_300_1000 %>% rename(elev_300_1000 = percent), by = join_by(label == class_name)) %>%
  left_join(elev_1000_2200 %>% rename (elev_1000_2200 = percent), by = join_by(label == class_name)) %>%
  left_join(elev_2200 %>% rename(elev_2200 = percent), by = join_by(label == class_name)) %>%
  filter(if_any(c(elev_0_300, elev_300_1000, elev_1000_2200, elev_2200), ~ !is.na(.)))

# create bar chart 
fig_table_long <- fig_table %>%
  pivot_longer(cols = -label, # cHANGE TO NAME OF ID COLUMN IN KEY 
               names_to = "elevation", 
               values_to = "percent", 
               names_transform = list(elevation = fct_inorder)) 

# plot
fig <- ggplot(fig_table_long, aes(elevation, percent)) + 
  geom_bar(aes(fill = label), # CHANGE 'label' TO NAME OF ID COLUMN
           stat = "identity", 
           width = 0.95
           ) + # CHANGE 'label' TO NAME OF ID COLUMN
  guides(fill = guide_legend(ncol = 2))+ # Sets legend to 2 columns
  scale_x_discrete(labels = c(
    "elev_0_300" = "0 - 300", 
    "elev_300_1000" = "300 - 1000", 
    "elev_1000_2200" = "1000 - 2200", 
    "elev_2200" = "2200 - 4200"
  )) +
  labs(
    title = "(b)",
    x = "Elevation (m)",
    fill = "Holdridge Class") +
  scale_fill_manual(
    breaks = c(               "Tropical wet forest",
                              "Tropical moist forest",
                              "Tropical dry forest",
                              "Tropical very dry forest",
                              "Tropical thorn woodland",
                              "Tropical desert scrub",
                              "Subtropical rain forest",
                              "Subtropical wet forest",
                              "Subtropical moist forest",
                              "Subtropical dry forest",
                              "Subtropical thorn woodland",
                              "Subtropical desert scrub",
                              "Warm temperate rain forest",
                              "Warm temperate wet forest",
                              "Warm temperate moist forest",
                              "Warm temperate dry forest",
                              "Warm temperate thorn steppe",
                              "Cool temperate rain forest",
                              "Cool temperate wet forest",
                              "Cool temperate moist forest",
                              "Cool temperate steppe",
                              "Cool temperate desert scrub",
                              "Boreal dry scrub",
                              "Bare soil and no vegetation"
    ),
    values = c("Tropical wet forest" =	"#C844AE",
               "Tropical moist forest" =	"#D86CC2",
               "Tropical dry forest" = "#E697D3",
               "Tropical very dry forest"	= "#F0BCE3",
               "Tropical thorn woodland" =	"#F8DDF0",
               "Tropical desert scrub" =	"#FFF4FC",
               "Subtropical rain forest" =	"#43C96B",
               "Subtropical wet forest"	= "#76D88E",
              "Subtropical moist forest"	= "#A2E4B0",
             "Subtropical dry forest" =	"#C4EFCB",
               "Subtropical thorn woodland" =	"#DDF8E2",
               "Subtropical desert scrub"	= "#F3FFF4",
               "Warm temperate rain forest"	= "#FF792D",
               "Warm temperate wet forest" =	"#FF9D5B",
               "Warm temperate moist forest"	= "#FFC28E",
               "Warm temperate dry forest" =	"#FFE1C3",
               "Warm temperate thorn steppe"=	"#FFF5EA",
               "Cool temperate rain forest"= "#4C99FF",
               "Cool temperate wet forest" =	"#83B9FF",
               "Cool temperate moist forest" =	"#B6D5FF",
               "Cool temperate steppe"=	"#DCEBFF",
               "Cool temperate desert scrub" = "#F4F8FF",
               "Boreal dry scrub"=	"#E8F5F2",
               "Bare soil and no vegetation"=	"#D6D6D6"
               
    ))+
  theme_classic() +
  theme( legend.position = "bottom", 
         legend.key.size    = unit(4, "mm"),
         # legend.key.size = unit(0.5, "cm"),
         # legend.title = element_text(size = 11),
         # legend.text = element_text(size = 10),
         # legend.spacing.y = unit(0.1, "cm"),
         # legend.title.position = "top",
         aspect.ratio = .75,
         plot.title = element_text(size = 20),
         axis.title.x = element_text(size = 18),
         axis.text = element_text(size = 16),
         axis.line = element_blank(),
         panel.border = element_rect(color = "black", fill = NA, linewidth = .4),
  )

fig


# EXPORT ============================================================================= 
ggsave(filename = "results/fig3b_hold.png",
       plot = fig, width = 6, height = 5, units = "in", dpi = 300)
