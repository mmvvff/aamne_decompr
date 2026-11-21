# Introduction: Estimate VA content based on Wang et al.
# clear the console
cat("\f")
# ##@## PREAMBLE: Environment ####

#.rs.restartR()
# clear the environment
rm(list = ls())

# clear cache
gc(full=TRUE)
Sys.sleep(1)

# Imports: All the library imports go here

library(readr)
library(tidyr)
library(dplyr)
library(stringr)
library(decompr)
# library(foreach)
# library(doParallel)
library(conflicted)
# ##$##

# ##@## PREAMBLE: 2 Settings ####
NAME <- "R_aamne_decompr_cou"
# settings, project root (working directory), inputs and pipeline folders: src/config.R,
# sourced from the folder R starts in (the clone root; ~/r_aamne_wwz on Ubuntu)
source("src/config.R")
# ##$##

##### join and export

# ##@## collect estimates: decomp_aamne_wwz
setwd(path_store)
decomp_aamne_wwz_data2load=list.files(pattern=paste0("decomp_aamne_[0-9]{4}_wwz.rds"))
decomp_aamne_wwz_list=lapply(decomp_aamne_wwz_data2load,readRDS)

# reset initial setup
setwd(file.path(PROJECT_DIR, PROJECT))

# combine df rowwise
decomp_aamne_wwz<-decomp_aamne_wwz_list%>%
  Reduce(f=bind_rows) %>%
  tibble::add_column(sctr_s_i=c("total"),.before="sctr_c_j")
glimpse(decomp_aamne_wwz)

saveRDS(decomp_aamne_wwz%>%
  ungroup() %>% tibble::add_column(updated=Sys.Date()),
  file=file.path(path_out,"decomp_aamne_wwz_cou.rds"))

# ##$##
