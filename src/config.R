# Introduction: settings of the pipeline scripts and of the Ubuntu orchestration layer
# - pipeline scripts: set NAME, then source("src/config.R") from the folder R starts in (the clone
#   root; ~/r_aamne_wwz on Ubuntu). It sets the project root as working directory, the inputs, the
#   data source, and the pipeline folders of NAME (created if missing).
# - orchestration layer: `Rscript src/config.R` prints the settings as shell assignments.

# ##@## Variables: environment, then .Renviron of the start folder (values already set take precedence)
if (file.exists(".Renviron")) {
  env_set <- Sys.getenv()
  env_set <- as.list(env_set[startsWith(names(env_set), "AAMNE_")])
  readRenviron(".Renviron")
  if (length(env_set) > 0) do.call(Sys.setenv, env_set)
}
PROJECT <- Sys.getenv("AAMNE_PROJECT", "")
PROJECT_DIR <- Sys.getenv("AAMNE_PROJECT_DIR", ".")
RAW_DATA <- Sys.getenv("AAMNE_RAW_DATA", "0_data/")
# source of the yearly CSVs: FALSE = downloaded from the URL lists into RAW_DATA; TRUE = read in place from DATA_SOURCES
DATA_FROM_SOURCES <- as.logical(Sys.getenv("AAMNE_DATA_FROM_SOURCES", "FALSE"))
DATA_SOURCES <- Sys.getenv("AAMNE_DATA_SOURCES", "")
# destination of the pipeline folder (intermediate and final outputs); relative paths start at the project root
PIPELINE_DIR <- Sys.getenv("AAMNE_PIPELINE_DIR", "2_pipeline")
# version: "aamne24", "aamne26" (aAMNE) or "icio2026" (ICIO, no ownership split)
aamne_version <- Sys.getenv("AAMNE_VERSION", "aamne24")
# price basis of the icio2026 tables: "CurrentPrices" or "PYP" (previous-year prices)
ICIO_PRICES <- Sys.getenv("AAMNE_ICIO_PRICES", "CurrentPrices")
# ##$##

# ##@## Project root: absolute path, so repeated setwd() calls (scripts chained via source()) stay stable
PROJECT_DIR <- normalizePath(file.path(PROJECT_DIR, PROJECT), mustWork = FALSE)
PROJECT <- ""
WD_ORIG <- getwd() # original working directory, restored at the end of the sequential and parallel A, B, C scripts
setwd(PROJECT_DIR)
# ##$##

# ##@## Inputs
# folder of the yearly CSVs: flat under RAW_DATA; DATA_SOURCES keeps the layout of the OECD downloads
# (gmrio/; ICIO: gmrio/CurrentPrices/ or gmrio/PYP/)
path_data_aamne <- paste0(
  ifelse(aamne_version == "icio2026", "oecd_icio/", "oecd_aamne/"),
  aamne_version,
  "/"
)
path_data_aamne <- if (DATA_FROM_SOURCES) {
  paste0(
    DATA_SOURCES,
    path_data_aamne,
    "gmrio/",
    ifelse(aamne_version == "icio2026", paste0(ICIO_PRICES, "/"), "")
  )
} else {
  paste0(RAW_DATA, path_data_aamne)
}
# sector classification CSV of the version, read from RAW_DATA (copy it there from data_urls/)
file_codes_sector <- paste0(
  "codes_sector_oecd_",
  switch(
    aamne_version,
    aamne24 = "aamneV24",
    aamne26 = "aamneV26",
    icio2026 = "icioV26"
  ),
  "_classification.csv"
)
# yearly CSVs (%s = year): AAMNE_ICIO<YYYY>.csv (aAMNE), <YYYY>_SML.csv and <YYYY>_PROJECTED.csv (ICIO
# current prices), ICIO_PYP_<YYYY>.csv (ICIO previous-year prices)
pattern_data <- "^(AAMNE_ICIO|ICIO_PYP_)?%s(_SML|_PROJECTED)?\\.csv$"
files_data <- list.files(
  path = path_data_aamne,
  pattern = sprintf(pattern_data, "[0-9]{4}")
)
vctr_datayears <- sort(unique(sub("^\\D*([0-9]{4}).*$", "\\1", files_data)))
# ##$##

# ##@## Data source (AAMNE or ICIO) from the yearly file names: ICIO_PYP_<YYYY>.csv is ICIO; <YYYY>_SML.csv and
# <YYYY>_PROJECTED.csv are ICIO with version icio2026; AAMNE_ICIO<YYYY>.csv is AAMNE; without these files, the version
data_source <- if (
  any(grepl("^ICIO_PYP_", files_data)) ||
    (aamne_version == "icio2026" &&
      any(grepl("_(SML|PROJECTED)\\.csv$", files_data)))
) {
  "ICIO"
} else if (
  any(grepl("^AAMNE_ICIO", files_data)) || aamne_version != "icio2026"
) {
  "AAMNE"
} else {
  "ICIO"
}
# GB of RAM per parallel worker (prll scripts) and per batch year (dispatcher)
gb_per_worker <- c(AAMNE = 10, ICIO = 5)[[data_source]]
# workers: (RAM GB - 2) / GB per worker, at least 1; RAM from /proc/meminfo (Linux), CIM (Windows) or sysctl (macOS)
func_n_workers <- function(gb_per_worker) {
  ram_bytes <- if (file.exists("/proc/meminfo")) {
    1024 *
      as.numeric(gsub(
        "\\D",
        "",
        grep("MemTotal", readLines("/proc/meminfo"), value = TRUE)
      ))
  } else if (.Platform$OS.type == "windows") {
    as.numeric(system2(
      "powershell",
      c(
        "-NoProfile",
        "-Command",
        "(Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory"
      ),
      stdout = TRUE
    ))
  } else {
    as.numeric(system("sysctl -n hw.memsize", intern = TRUE))
  }
  max(1, floor((ceiling(ram_bytes / 1024^3) - 2) / gb_per_worker))
}
# ##$##

# ##@## Pipeline folders: <PIPELINE_DIR>/<NAME>/{out,store,tmp}, created if missing
path_prepdata <- file.path(PIPELINE_DIR, "R_aamne_decompr", "tmp") # component A's output, read by B and C
if (exists("NAME")) {
  pipeline <- file.path(PIPELINE_DIR, NAME)
  path_out <- file.path(pipeline, "out") # outputs (B, C: consolidated; D: per year)
  path_store <- file.path(pipeline, "store") # intermediate (B, C: per-year estimates)
  path_tmp <- file.path(pipeline, "tmp") # intermediate (A: decompr inputs)
  if (!dir.exists(pipeline)) {
    for (folder in c(path_out, path_store, path_tmp)) {
      dir.create(folder, recursive = TRUE)
    }
  }
  message(
    "[",
    NAME,
    "] project root: ",
    PROJECT_DIR,
    "; ",
    data_source,
    " data: ",
    path_data_aamne
  )
}
# ##$##

# ##@## Orchestration layer: `Rscript src/config.R` prints the settings as shell assignments
if (sys.nframe() == 0L) {
  cat(
    sprintf(
      "%s='%s'\n",
      c(
        "years",
        "gb_per_worker",
        "raw_data",
        "file_codes_sector",
        "pipeline_dir"
      ),
      c(
        paste(vctr_datayears, collapse = " "),
        gb_per_worker,
        normalizePath(RAW_DATA, mustWork = FALSE),
        file_codes_sector,
        normalizePath(PIPELINE_DIR, mustWork = FALSE)
      )
    ),
    sep = ""
  )
}
# ##$##
