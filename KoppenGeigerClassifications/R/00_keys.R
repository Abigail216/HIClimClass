#--------INFO-------------------------------------------------------------------
# This file includes lookup tables and map colors for the Koppen-Geiger 
# classification workflow. 
#
# all_key      - codes 1-30 returned by macroBiome::cliKoppenGrid() and their 
#                class names (Af, Am, etc..) to label classified rasters, 
#                transition maps, etc.
# major_key    - codes 1-5 and their class names (major classes: A-E) to label 
#                classified rasters, transition maps, etc.
# kgc_colors   - one color per three letter class (used only for quick plots in 
#                R Studio)
# major_colors - one color per major class(used only for quick plots in 
#                R Studio)
#-------------------------------------------------------------------------------
# PACKAGES =====================================================================
library(macroBiome)

# 3-LETTER CLASSES  ============================================================
# codes 1-30 as output by cliKoppenGrid
all_key <- data.frame(
  class_code = 1:30,
  class_name = vegClsNumCodes$Code.KGC[!is.na(vegClsNumCodes$Code.KGC)]
)

# MAJOR KOPPEN GEIGER CLASS CODES ==============================================
major_key <- data.frame(
  class_code = 1:5,
  class_name = c("A", "B", "C", "D", "E")
)


# COLORS FOR 3-LETTER CLASSES ==================================================
kgc_colors <- c("#9ECAE1",  # Af  - tropical: blues
                "#4292C6",  # Am
                "#08519C",  # Aw
                "#8C6D1F",  # BWh - arid: browns/yellows
                "#D9B44A",  # BWk
                "#E8C872",  # BSh
                "#F6E8A6",  # BSk
                "#FCC5C0",  # Csa - temperate: pinks/plum
                "#FA9FB5",  # Csb
                "#F768A1",  # Csc
                "#DD3497",  # Cwa
                "#C51B8A",  # Cwb
                "#AE017E",  # Cwc
                "#7A0177",  # Cfa
                "#5C0069",  # Cfb
                "#49006A",  # Cfc
                "#E5F5E0",  # Dsa - continental: greens
                "#C7E9C0",  # Dsb
                "#A1D99B",  # Dsc
                "#74C476",  # Dsd
                "#5DB862",  # Dwa
                "#41AB5D",  # Dwb
                "#2E9A4E",  # Dwc
                "#238B45",  # Dwd
                "#13773A",  # Dfa
                "#006D2C",  # Dfb
                "#005A24",  # Dfc
                "#00441B",  # Dfd
                "#BDBDBD",  # ET  - polar: greys
                "#636363")  # EF


# COLORS FOR MAJOR CLASSES =====================================================
major_colors <- c("#4292C6",  # A - tropical: blue
                  "#D9B44A",  # B - arid: brown/yellow
                  "#C51B8A",  # C - temperate: pink/plum
                  "#41AB5D",  # D - continental: green
                  "#BDBDBD")  # E - polar: grey