# Ubuntu Setup and Script Execution Guide

This guide provides instructions on how to set up R in Ubuntu and run scripts from the aamne_decompr project. It focuses on employing WWZ VA-trade measurement framework to the aAMNE database.

## Prerequisites

- Ubuntu operating system: Ubuntu 20.04.6 LTS (GNU/Linux 5.15.0-1062-gcp x86_64)
- Internet connection
- Bash shell

## Setup

### 1. Setting up R in Ubuntu

To set up R in Ubuntu, you can run the following script directly (use `sudo` if necessary):

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/0_ubuntu_setup_rserver.bash | bash
```

This script will install R and necessary dependencies. It also downloads the data of the version set in `AAMNE_VERSION`: aAMNE 2026 (`aamne26`) or the ICIO 2026 tables (`icio2026`). The default, aAMNE 2023 updated May 2024 (`aamne24`), has no URL list: place its yearly CSVs in `~/r_aamne_wwz/0_data/oecd_aamne/aamne24/` or read them in place (below). Set `AAMNE_VERSION` in your shell before this command and keep it set for every command below; the wrappers pass it on to R:

```bash
export AAMNE_VERSION="aamne26"   # or "icio2026"
```

More settings work the same way (export them once, before the first command). With `AAMNE_DATA_FROM_SOURCES="TRUE"` nothing is downloaded: the yearly CSVs are read in place from `AAMNE_DATA_SOURCES`, which keeps the layout of the OECD downloads (`<oecd_aamne|oecd_icio>/<version>/gmrio/`, plus `CurrentPrices/` for `icio2026`, or `PYP/` with `AAMNE_ICIO_PRICES="PYP"`). `AAMNE_PIPELINE_DIR` moves the pipeline folder (default `~/r_aamne_wwz/2_pipeline`):

```bash
export AAMNE_DATA_FROM_SOURCES="TRUE"
export AAMNE_DATA_SOURCES="/mnt/oecd_datasets/"   # with trailing slash
export AAMNE_PIPELINE_DIR="/mnt/aamne_pipeline"
export AAMNE_ICIO_PRICES="PYP"                 # icio2026 only; default "CurrentPrices"
```

### 2. Preparing the data

Both methods below read the decompr inputs written by `src/1_prepdata_sngl.R`. Run it once (use `sudo` if necessary); the cou and cousec walkthroughs share its output:

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/1_ubuntu_eg_prepdata.bash | bash
```

After confirming via `~/0_scripts/1_prepdata_sngl_output.log` that it has finished, run one of the methods below.

## Running Scripts

There are two methods to run the scripts:

### Method 1: Parallel Execution using R

This method uses R's `parallel` package to run scripts in parallel. Note that this might yield issues depending on your server configuration. The cluster runs one worker (one year) per 10 GB of RAM for aAMNE data or 5 GB for ICIO data (the data source follows the yearly file names), after reserving 2 GB, at least 1, over the years found in the raw CSV files.

To run scripts in parallel (use `sudo` if necessary):

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/cousec/1_ubuntu_eg_decompr_cousec_prll.bash | bash
```

### Method 2: Single Core Processing with Bash

This method runs one single-core script per batch of years, in parallel, using bash. It's done in two steps:

#### Step 1: Run Individual Scripts

Execute the following command (use `sudo` if necessary):

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/cousec/1_ubuntu_eg_decompr_cousec_sngl_1.bash | bash
```

These scripts will run in the background. You can check their individual execution as follows:
E.g.:
```
cd ~/0_scripts
nano 2_decompr_cousec_sngl_btch_2000-2002_output.log
```

Batches are sized on the server: the years come from the raw CSV files, `(RAM GB - 2) / 10` batches for aAMNE data (`/ 5` for ICIO data) run at a time (at least 1), and each batch covers the years divided evenly over those slots, capped at 3. Remaining batches are queued. Each log is named after the first and last year of its batch.

These scripts take ~120 minutes per year, so plan accordingly.

#### Step 2: Consolidate Findings

After confirming via log reports that the above scripts have finished, run the consolidation script:

```bash
sudo wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/cousec/1_ubuntu_eg_decompr_cousec_sngl_2.bash | bash
```

## Downloading results

Once finished, you can download the entire project as a zip file while taking advantage of multi-core processing. The following code accomplishes this, saving the compressed file in a created ~/zipped folder:

```bash
sudo wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/3_eg_cousec_zipped.bash | bash
```

## Important Notes

- Always verify the contents of scripts before running them, especially when using `wget` to download and execute in one command.
- Monitor the execution of background processes using log reports.
- Choose the execution method based on your server capabilities and project requirements.
- Wrappers start R from `~/r_aamne_wwz`, so the scripts' default project root (`AAMNE_PROJECT_DIR="."`) is the server project folder. The wrappers that start R, and the batch dispatcher, also download `src/config.R` into `~/r_aamne_wwz/src/`; every R script sources it for its settings, inputs and pipeline folders.
- Every wrapper and dispatcher runs R with `sudo`, so files under `~/r_aamne_wwz` are root-owned. Setup gives `~/0_scripts` to your user so your shell can write the logs; on a server set up earlier, run `sudo chown "$USER":"$USER" ~/0_scripts` once.
