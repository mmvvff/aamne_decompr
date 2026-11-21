# Ubuntu Setup and Script Execution Guide

This guide offers instructions for setting up R in Ubuntu and executing scripts from the aamne_decompr project. It focuses on the process of transforming matrices into indexed dataframes to facilitate calculations of international trade in gross terms. The guide covers this transformation for the intermediate transactions and final demand matrices, as well as the aggregate production vectors of the Global Multi-region Input-Output table aAMNE. By following these instructions, users can effectively prepare their data for further analysis of international trade patterns and economic relationships within the aAMNE framework.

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

## Running Scripts

There are two methods to run the scripts:

### Method 1: Parallel Execution using R

This approach employs R's `parallel` package to run scripts simultaneously. The cluster runs one worker (one year) per 20 GB of RAM after reserving 2 GB, at least 1, over the years found in the raw CSV files. However, be aware that this method might face challenges based on your specific server setup. Each year processed requires a minimum of 20GB of RAM. On macOS systems, if physical available RAM is insufficient, the operating system typically compensates by using hard disk space as virtual RAM. Given these memory requirements, parallel execution is  not advised for most users. The high RAM demand can lead to performance issues or system instability.

To run scripts in parallel (use `sudo` if necessary):

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/2_ubuntu_eg_indexed_prll.bash | bash
```

### Method 2: Single Core Batch Processing with Bash

This method runs one single-core script per batch of years, in parallel, using bash. Execute the following command (use `sudo` if necessary):

```bash
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/2_ubuntu_eg_indexed_sngl_btch.bash | bash
```

These scripts will run in the background. You can check their individual execution as follows:
E.g.:
```
cd ~/0_scripts
nano 0_trnsfrm_indexed_sngl_btch_2000-2002_output.log
```

Batches are sized on the server: the years come from the raw CSV files, `(RAM GB - 2) / 20` batches run at a time (at least 1), and each batch covers the years divided evenly over those slots, capped at 3. Remaining batches are queued. Each log is named after the first and last year of its batch.

These scripts take ~60 minutes per year, so plan accordingly.


## Downloading results

Once finished, you can download the entire project as a zip file. To zip the folder while taking advantage of multi-core processing do the following:

```
wget -O - https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/0_ubuntu_example_run/3_eg_indexed_zipped.bash | bash
```


## Important Notes

- Always verify the contents of scripts before running them, especially when using `wget` to download and execute in one command.
- Monitor the execution of background processes using log reports.
- Choose the execution method based on your server capabilities and project requirements.
- Wrappers start R from `~/r_aamne_wwz`, so the scripts' default project root (`AAMNE_PROJECT_DIR="."`) is the server project folder. The wrappers that start R, and the batch dispatcher, also download `src/config.R` into `~/r_aamne_wwz/src/`; every R script sources it for its settings, inputs and pipeline folders.
- Every wrapper and dispatcher runs R with `sudo`, so files under `~/r_aamne_wwz` are root-owned. Setup gives `~/0_scripts` to your user so your shell can write the logs; on a server set up earlier, run `sudo chown "$USER":"$USER" ~/0_scripts` once.
