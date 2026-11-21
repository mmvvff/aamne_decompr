# Introduction: Estimate VA content based on Wang et al.
# ##@## PREAMBLE: Environment ####

# clear the environment
rm(list = ls())

# clear cache
gc(full = TRUE)

# clear the console
cat("\f")

# Imports: All the library imports go here

library(readr)
library(tidyr)
library(dplyr)
library(stringr)
library(decompr)
library(foreach)
library(doParallel)
library(conflicted)
# ##$##

# ##@## PREAMBLE: 2 Settings ####
NAME <- "R_aamne_decompr"
# settings, project root (working directory), inputs and pipeline folders: src/config.R,
# sourced from the folder R starts in (the clone root; ~/r_aamne_wwz on Ubuntu)
source("src/config.R")
# ##$##

#setup parallel backend: one worker per gb_per_worker GB of RAM (src/config.R: 10 aAMNE, 5 ICIO), after reserving 2 GB (at least 1)
cl <- makeCluster(func_n_workers(gb_per_worker), outfile = "")
registerDoParallel(cl)

###### INITIATE LOOP
# years of the yearly CSVs in path_data_aamne (vctr_datayears, src/config.R)
vctr_allyears <- vctr_datayears

foreach(
  i = vctr_allyears,
  .packages = c("readr", "tidyr", "dplyr")
) %dopar%
  {
    # START of loop

    #i<-c("2010")

    # ##@## check data availability
    data_avlblty_i <- list.files(
      path = path_prepdata,
      pattern = paste0("^.*", i, "\\.rds$"),
      full.names = TRUE
    )
    #
    if (length(data_avlblty_i) == 0) {
      print(paste0(
        "Data unavailable for year ",
        i,
        ": no data-prep output in ",
        file.path(path_prepdata, "")
      ))
      return(NULL)
    }
    # ##$##

    # ##@## Load data
    countries_aamne <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_countries_",
      i,
      ".rds"
    ))
    #
    industries_aamne <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_industries_",
      i,
      ".rds"
    ))
    #
    aamne_z_i_matrix <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_z_",
      i,
      "_matrix.rds"
    ))
    #
    aamne_f_i_matrix <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_f_",
      i,
      "_matrix.rds"
    ))
    #
    aamne_go_i_vector <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_go_",
      i,
      "_vector.rds"
    ))
    #
    aamne_va_i_vector <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_va_",
      i,
      "_vector.rds"
    ))
    #
    aamne_gva_i_vector <- readRDS(paste0(
      file.path(path_prepdata, ""),
      "data_aamne_gva_",
      i,
      "_vector.rds"
    ))

    # ##$##

    # ##@## implement decompr

    # ##@## we generate vectors
    decomp_aamne_i <- decompr::load_tables_vectors(
      #iot,
      x = aamne_z_i_matrix, # intermediate demand table
      y = aamne_f_i_matrix, # final demand table
      k = countries_aamne,
      i = industries_aamne,
      # Error: o supplied is different from rowSums(x) + rowSums(y).
      # Mean relative difference: 2.296809e-06
      # Interpretation: the go vector from aamne is not identical to
      # calculation based on provided matrices
      # Solution: we estimate GO based on provided matrices
      # o = aamne_go_i_vector,
      # Error: v supplied is different from o - colSums(x).
      # Mean relative difference: 2.436384e-08
      # Interpretation: the gva vector from aamne is not identical to
      # GO less intermediate consumption [colSums(x)] based on provided matrices
      # Solution: we estimate gva based on provided matrices
      #v = aamne_gva_i_vector,
      null_inventory = FALSE
    )
    # ##$##

    #### Unit of analysis: COUNTRY-lEVEL
    #### estimates where the source of VA is the entire economy;
    #### useful for aggregate analysis

    # ##@### VA-trade decomposition based on: decomp_aamne_i
    decomp_aamne_i_wwz <- tibble::tibble(
      decompr::wwz(decomp_aamne_i, verbose = TRUE)
    ) %>%
      tibble::add_column(year = factor(i)) %>%
      dplyr::relocate(year, .after = 3) %>%
      dplyr::rename(
        cntry_c = Exporting_Country,
        sctr_c_j = Exporting_Industry,
        cntry_p = Importing_Country
      )
    #glimpse(decomp_aamne_i_wwz)

    saveRDS(
      decomp_aamne_i_wwz,
      file = paste0(
        file.path(path_store, ""),
        "decomp_aamne_",
        i,
        "_wwz_cou.rds"
      )
    )

    # ##$##

    # ##$##
  }

#stop cluster
stopCluster(cl)

##### join and export

# ##@## collect estimates: decomp_aamne_wwz
setwd(path_store)
decomp_aamne_wwz_data2load <- list.files(
  pattern = paste0("decomp_aamne_[0-9]{4}_wwz_cou.rds")
)
decomp_aamne_wwz_list <- lapply(decomp_aamne_wwz_data2load, readRDS)

# reset initial setup
setwd(file.path(PROJECT_DIR, PROJECT))

# combine df rowwise
decomp_aamne_wwz <- decomp_aamne_wwz_list %>%
  Reduce(f = bind_rows) %>%
  tibble::add_column(sctr_s_i = c("total"), .before = "sctr_c_j")
glimpse(decomp_aamne_wwz)

saveRDS(
  decomp_aamne_wwz %>%
    ungroup() %>%
    tibble::add_column(updated = Sys.Date()),
  file = file.path(path_out, "decomp_aamne_wwz_cou.rds")
)

# ##$##

# restore the original working directory (changed in PREAMBLE: 2 Settings)
setwd(WD_ORIG)
