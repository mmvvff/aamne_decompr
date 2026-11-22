# WWZ Value-Added Decomposition of the OECD's Analytical AMNE

This repository implements the value-added trade accounting framework of Wang et al. (2013) using data from the OECD's [Analytical AMNE](https://doi.org/10.1787/d9de288d-en) (Activities of Multinational Enterprises) database. The decomposition is performed using the `decompr` R package, and strategies are outlined to estimate value-added trade within sector-to-sector relationships.

## Overview

The main objectives of this project are to:

1. Prepare data from the OECD's Analytical AMNE [database](https://www.oecd.org/en/data/datasets/multinational-enterprises-and-global-value-chains.html), following the strategy delineated in Miroudot & Ye (2019: 14).
2. Apply the value-added trade accounting framework developed by Wang et al. (2013), using the `decompr` R package to perform the decomposition.
3. Delineate a strategy to estimate VA-trade content for specific sector-sector relations in the context of `decompr`.

This tool allows researchers and analysts to gain insights into global value chains and the contribution of multinational enterprises to international trade at specific sector-sector relations.

## Dependencies

This project requires R and the following R packages:

- `readr`
- `tidyr`
- `dplyr`
- `stringr`
- `decompr`
- `conflicted`
- `foreach` and `doParallel` (parallel scripts only)

You can install these packages using:

```R
install.packages(c("decompr", "dplyr", "readr", "tidyr", "stringr", "conflicted", "foreach", "doParallel"))
```

## Folder structure and data

You need to set up the following folder structure on your local machine:

```
.
├── 0_data/                 # Raw data files
├── 2_pipeline/             # Data processing pipelines
├── 3_output/               # Output files
```

If you prefer not to use your local machine, you may also explore setting up an [R-server on Linux](https://github.com/mmvvff/r_ubuntu).

The folder structure above draws on [Ties de Kok's suggestions](https://towardsdatascience.com/how-to-keep-your-research-projects-organized-part-1-folder-structure-10bd56034d3a). The first lines of code in all scripts include these suggestions to make it easier to create subfolders.

The data used in this project comes from the OECD's Analytical AMNE [database](https://www.oecd.org/en/data/datasets/multinational-enterprises-and-global-value-chains.html). You will need to download this data separately and place it in the `0_data/` directory. Please refer to the OECD website for access and usage terms. For convenience, [`data_urls/`](data_urls) lists static download URLs for the aAMNE 2026 release (`url_aamne26.txt`) and the ICIO 2026 tables (`url_icio26.txt`); the aAMNE 2023 release (updated May 2024) has no URL list.

The scripts in this project can handle the 2023 release (updated May 2024) and the 2026 release of aAMNE (`aamne24`, `aamne26`) and the 2026 release of the OECD ICIO tables in current or previous-year prices (`icio2026`), which has no ownership split.
The choice between versions depends on the researcher's judgment and specific research needs.

## Usage

1. Clone this repository:
   ```
   git clone https://github.com/mmvvff/aamne_decompr.git
   cd aamne_decompr
   ```

2. Place the yearly CSV files directly in the folder of their version under `0_data/`. Copy the matching sector classification CSV from [`data_urls/`](data_urls) into `0_data/`; the `cousec` and indexed-transform scripts read it from there.

   | `AAMNE_VERSION` | Folder | Yearly files | Years | Classification CSV |
   |---|---|---|---|---|
   | `aamne24` | `0_data/oecd_aamne/aamne24/` | `AAMNE_ICIO<YYYY>.csv` | 2000-2020 | `codes_sector_oecd_aamneV24_classification.csv` |
   | `aamne26` | `0_data/oecd_aamne/aamne26/` | `AAMNE_ICIO<YYYY>.csv` | 2000-2023 | `codes_sector_oecd_aamneV26_classification.csv` |
   | `icio2026` | `0_data/oecd_icio/icio2026/` | `<YYYY>_SML.csv` (1995-2022), `<YYYY>_PROJECTED.csv` (2023-2024), from the release's `CurrentPrices` folder; or `ICIO_PYP_<YYYY>.csv` (1996-2024) from its `PYP` folder | 1995-2024 (PYP: 1996-2024) | `codes_sector_oecd_icioV26_classification.csv` |

   The scripts are configured through environment variables, with sensible defaults: `AAMNE_PROJECT_DIR` (defaults to `.`, the current working directory), `AAMNE_PROJECT` (defaults to empty string), `AAMNE_RAW_DATA` (defaults to `0_data/`), `AAMNE_VERSION` (defaults to `aamne24`), `AAMNE_ICIO_PRICES` (`CurrentPrices` or `PYP`, for `icio2026`; defaults to `CurrentPrices`), `AAMNE_DATA_FROM_SOURCES` (defaults to `FALSE`), `AAMNE_DATA_SOURCES` (defaults to empty string), and `AAMNE_PIPELINE_DIR` (defaults to `2_pipeline`). Every script reads them through `src/config.R`, which also reads a `.Renviron` file in the folder R starts in (values already set in the environment take precedence) and sets the input folders, the pipeline folders and the data source. Set these once, before running any script, to customize your setup, e.g.:
   ```
   export AAMNE_PROJECT_DIR="$HOME/projects"
   export AAMNE_VERSION="aamne26"
   ```

   To read the yearly CSV files in place from a folder that keeps the layout of the OECD downloads, instead of copying them into `0_data/`, set `AAMNE_DATA_FROM_SOURCES` to `TRUE` and `AAMNE_DATA_SOURCES` to that folder (absolute path, with trailing slash). The scripts then read `<AAMNE_DATA_SOURCES>oecd_aamne/<version>/gmrio/` (`aamne24`, `aamne26`) or `<AAMNE_DATA_SOURCES>oecd_icio/icio2026/gmrio/<AAMNE_ICIO_PRICES>/` (`icio2026`). The classification CSV is still read from `0_data/`. To write the outputs elsewhere, set `AAMNE_PIPELINE_DIR`; the folder keeps its structure (`<AAMNE_PIPELINE_DIR>/<NAME>/{out,store,tmp}`) and is created if missing:
   ```
   export AAMNE_DATA_FROM_SOURCES="TRUE"
   export AAMNE_DATA_SOURCES="/Volumes/my_drive/oecd_datasets/"
   export AAMNE_PIPELINE_DIR="/Volumes/my_drive/aamne_pipeline"
   ```

3. There are two main subsets of R scripts: single-core and parallel processing. I strongly suggest using the latter for faster processing times.

   For single-core processing:
   ```
   Rscript -e 'source("src/1_prepdata_sngl.R"); source("src/cou/2_decompr_cou_sngl_all.R")'
   ```
   For parallel processing:
   ```
   Rscript -e 'source("src/1_prepdata_prll.R"); source("src/cou/2_decompr_cou_prll.R")'
   ```

4. There are two additional subsets of scripts addressing different analytical concerns:

   - If you are interested in revealing the VA content via backward linkages with the entire economy, choose this [subset of scripts](https://github.com/mmvvff/aamne_decompr/tree/main/src/cou). These scripts reveal the aggregate VA contributions from all sectors of origin (sources of VA) to each sector of destination (users of VA) covered in the aAMNE database. This is the typical approach of `decompr`. Please look at the [example provided](src/0_ubuntu_example_run/example-decompr-cou-readme.md).

   - Alternatively, if you are interested in revealing the VA content via backward linkages with a special focus on certain sectors (e.g., only tradable sectors), choose this [subset of scripts](https://github.com/mmvvff/aamne_decompr/tree/main/src/cousec). These scripts help reveal the VA contributions from a specific sector of origin (source of VA) to each destination sector (users of VA) covered in the aAMNE database. To accomplish this, these scripts modify the inputs feeding into `decompr`. Please look closely at the [example provided](src/0_ubuntu_example_run/example-decompr-cousec-readme.md).

5. The main results are saved under `2_pipeline/<NAME>/out/` (or `<AAMNE_PIPELINE_DIR>/<NAME>/out/`), where `<NAME>` is the pipeline name set in each script (e.g., `2_pipeline/R_aamne_decompr/out/` for the country-level and sector-focused decompositions, which share the folder with data preparation; their files end `_wwz_cou.rds` and `_wwz_cousec.rds`).

## Notes for researchers

- **Year coverage.** The data-prep scripts (`1_prepdata_sngl.R`, `1_prepdata_prll.R`) and the parallel scripts (`*_prll.R`) loop over the years found in the raw CSV file names of the version's folder under `0_data/`; the other single-core scripts (`*_sngl_all.R`) loop over 1995-2024, the span of all supported versions. Data prep and the indexed transform skip years whose raw CSV is absent from `0_data/`; `cou` and `cousec` skip years without data-prep output in `2_pipeline/R_aamne_decompr/tmp/`. Realized coverage therefore depends on the files you download, and on the years data prep has written. The batch scripts under `bash_prll/` (`*_sngl_btch.R`) take the first and last year as arguments, e.g. `Rscript src/cou/bash_prll/2_decompr_cou_sngl_btch.R 2000 2002`; on Ubuntu, `helpers/2_run_sngl_btch.sh` derives the ranges from the raw CSV files and the machine's RAM (10 GB per parallel batch for aAMNE data, 5 GB for ICIO data; 20 GB for the indexed transform).
- **Data version.** `AAMNE_VERSION` (`aamne24`, `aamne26`, or `icio2026`) defaults to `aamne24` in every script. Data preparation and the indexed transform stop if the input table's dimensions do not match it (`aamne24`: 6317x6777; `aamne26`: 6645x7129; `icio2026`: 4053x4538), and `cousec` stops if the data-prep outputs do not match its classification CSV. Set `AAMNE_VERSION` to match the data you placed in `0_data/`, and use the same value for data prep and `cousec`. On Ubuntu, export it before the walkthrough commands: setup downloads that version from its URL list in `data_urls/` (`url_aamne26.txt`, `url_icio26.txt`; `aamne24` has none, so place its yearly CSVs by hand or read them in place), and the wrappers and the batch dispatcher pass it to R.
- **ICIO tables (`icio2026`).** The ICIO tables have 50 industries per country and no domestic/foreign ownership split, so industries are sector codes without the `D_`/`F_` prefix and the indexed tables have no ownership columns. Their aggregate rows are read as the aAMNE ones (`TLS` as `TAXSUB`, `VA` as `GVA`, `OUT`/`TOTAL` as `GO`), and the total-output column (`OUT`/`TOTAL`) is dropped. Output file names and pipeline folders are the same for every version, so use a separate project folder (or clear `2_pipeline/`) per version and, for `icio2026`, per price basis.
- **Working directory.** Each script resolves the project root from `AAMNE_PROJECT_DIR` / `AAMNE_PROJECT` (defaults `.` and empty) to an absolute path via `normalizePath()`. Unless you set these variables, scripts run relative to the current working directory; set them explicitly when sourcing scripts from elsewhere.
- **Single-core vs. parallel.** Within each component, the single-core and parallel scripts are equivalent: same outputs, same file paths, same per-year processing. They differ in the loop backend (a `for` loop vs. a `foreach %dopar%` cluster), the source of the year list (see above), and the cluster size: one worker per 10 GB of RAM for aAMNE data or 5 GB for ICIO data, after reserving 2 GB, at least 1 (e.g., 24 GB gives 2 or 4 workers); the indexed transform uses 20 GB per worker. The data source follows the yearly file names (`src/config.R`): `ICIO_PYP_<YYYY>.csv` is ICIO; `<YYYY>_SML.csv` and `<YYYY>_PROJECTED.csv` are ICIO with `icio2026`; `AAMNE_ICIO<YYYY>.csv` is aAMNE. Parallel indexed runs need at least ~20 GB RAM per worker and are not advised on laptops.

## Sector Aggregation Logic (`cousec`)

The sector-focused decomposition (`cousec`) modifies the inputs fed into `decompr` to reveal the value-added contributions from (or excluding) specific subsets of origin sectors. This is achieved by zeroing out the corresponding entries in `decompr`'s value-added vector (`Vc`) before running the `wwz()` decomposition.

The subsets are defined by boolean flags in the sector classification CSV (`codes_sector_oecd_aamneV24_classification.csv` for `aamne24`, `codes_sector_oecd_aamneV26_classification.csv` for `aamne26`, with the same codes and flags; `codes_sector_oecd_icioV26_classification.csv` for `icio2026`). By default, the `cousec` scripts estimate VA-trade content for four research-oriented sector aggregates:

1. **`tradables_umxsx`**: Tradable sectors (manufacturing exporters `tradables_mx` and services exporters `tradables_sx`), *excluding* Natural Resource Related (NRR) value-chain producers (`nrrprd_vc`).
2. **`nrrprd_upstrm`**: Natural Resource Related (NRR) upstream producers.
3. **`nrrprd_dwnstrm`**: Natural Resource Related (NRR) downstream producers.
4. **`tradables_techrnd`**: Tradable sectors (as defined in `tradables_umxsx`) intersected with high/medium-high technology R&D intensity (`techrnd_highmed`).

For each aggregate, the script runs two decompositions per year: one *including* only the specified sectors as sources of VA (zeroing out all others), and one *excluding* the specified sectors (prefixing the output name with `x`).

### Classification-flag reference

The remaining boolean flags in the classification CSVs are listed below with their definitions, derived from the sector rows each flag marks (ISIC Rev.4 divisions).

| Flag | Definition (derived from flagged sectors) | Status |
|------|-------------------------------------------|--------|
| `mnfctrng_prdcrs` | Union of the three GVC case-study producer industries: textiles/apparel (C13T15), electronics (C26), automotive (C29). | Confirmed by author |
| `apparel_prdcrs` | Apparel GVC producers: textiles, wearing apparel, leather (C13T15). | Confirmed by author |
| `elctrncs_prdcrs` | Electronics GVC producers: computer, electronic and optical products (C26). | Confirmed by author |
| `autmtv_prdcrs` | Automotive GVC producers: motor vehicles, trailers and semi-trailers (C29). | Confirmed by author |
| `nontrdbls_sx` | Non-tradable services: utilities (D35TE36T39), construction (F41T43), postal services (H53), accommodation (I55T56), real estate (L68), public admin, education, health (O84, P85, Q86T88), arts/other services (R90T93, S94T96), households (T97T98). | Confirmed by author |
| `tradables_mx` | All manufacturing divisions (C10–C33). | Confirmed by author |
| `techrnd_highmed` | High and medium-high R&D-intensity industries (OECD taxonomy): chemicals/pharma (C20–C21), electronics through other transport (C26–C30), publishing/audiovisual and IT services (J58T60, J62T63). | Confirmed by author |

The flags used directly by the four default aggregates are `tradables_mx`, `tradables_sx`, `nrrprd_vc`, `nrrprd_upstrm`, `nrrprd_dwnstrm`, and `techrnd_highmed`. All but `techrnd_highmed` are defined in the aggregate list above; `techrnd_highmed` is defined in the table above.

### ICIO 2026 classification

`codes_sector_oecd_icioV26_classification.csv` has the columns of the aAMNE
classification CSVs and one row per ICIO industry (50; each country has 50
sector columns in the table headers). Each ICIO industry takes the aggregate
names and flags of the aAMNE (V24) sector covering the same ISIC Rev.4
divisions.

| Flag | ICIO 2026 industries flagged (inherited from V24) | Status |
|------|---------------------------------------------------|--------|
| `nrrprd_vc` | B05, B06, B07, B08, B09, C19, C24A, C24B | Confirmed by author |
| `nrrprd_upstrm` | B05, B06, B07, B08, B09 | Confirmed by author |
| `nrrprd_dwnstrm` | C19, C24A, C24B | Confirmed by author |
| `mnfctrng_prdcrs` | C13T15, C26, C29 | Confirmed by author |
| `apparel_prdcrs` | C13T15 | Confirmed by author |
| `elctrncs_prdcrs` | C26 | Confirmed by author |
| `autmtv_prdcrs` | C29 | Confirmed by author |
| `tradables_mx` | C10T12, C13T15, C16, C17T18, C19, C20, C21, C22, C23, C24A, C24B, C25, C26, C27, C28, C29, C301, C302T309, C31T33 | Confirmed by author |
| `tradables_sx` | G, H49, H50, H51, H52, J58T60, J61, J62T63, K, M, N | Confirmed by author |
| `nontrdbls_sx` | D, E, F, H53, I, L, O, P, Q, R, S, T | Confirmed by author |
| `techrnd_highmed` | C20, C21, C26, C27, C28, C29, C301, C302T309, J58T60, J62T63 | Confirmed by author |

A01, A02, and A03 carry no flag, as in V24's A01T03.

## Methodological note

Both decomposition components (`cou` and `cousec`) let `decompr` estimate gross output (`o`) and value added (`v`) from the supplied intermediate- and final-demand matrices, rather than passing aAMNE's own `GO` and `GVA` vectors. This is deliberate: aAMNE's supplied aggregates differ slightly from the values implied by the matrices (mean relative differences on the order of 2e-06 for output and 2e-08 for value added), which would otherwise fail `decompr`'s internal consistency checks. The rationale is documented inline in the decomposition scripts. Both data-preparation scripts recompute these differences for every year and issue a warning if either exceeds 1e-5, i.e., if `decompr`'s totals would no longer closely approximate aAMNE's published GO and GVA.

## Structure

The repository is structured as follows:

```
.
├── src/                    # Source code
│   ├── cou/
│   │   ├── 2_decompr_cou_sngl_all.R
│   │   └── ...
│   ├── cousec/
│   ├── 1_transform_indexed_example/
│   ├── 0_ubuntu_example_run/
│   ├── 1_prepdata_sngl.R
│   ├── config.R            # Settings, inputs and pipeline folders of every script
│   └── ...
├── data_urls/              # Data URLs and sector classification CSVs
├── README.md               # This file
└── LICENSE                 # License file
```


## Contributing

Contributions to this project are welcome. While the core framework and data pipelines are complete, the sector aggregation flags in the classification CSVs reflect specific research use cases (e.g., Global Value Chain analysis of NRR and tech-intensive sectors). Researchers are encouraged to adapt the boolean filters for their own analytical needs.

Please fork the repository and submit a pull request with your changes.

## Citation

If you use this tool in your research, please cite both this repository and the following references:

Miroudot, Sébastien & Ye, Ming (2019). "Multinational production in value-added terms". [Economic Systems Research, Online version](https://doi.org/10.1080/09535314.2019.1701997)

Quast, B.A. and V. Kummritz (2015). "decompr: Global Value Chain decomposition in R". [CTEI Working Papers, 1](https://repec.graduateinstitute.ch/pdfs/cteiwp/CTEI-2015-01.pdf). For the R project, [follow this link](https://cran.r-project.org/web/packages/decompr/index.html)

Wang, Z., Wei, S. J., & Zhu, K. (2013). "Quantifying international production sharing at the bilateral and sector levels" ([No. w19677](https://www.nber.org/papers/w19677)). National Bureau of Economic Research.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
