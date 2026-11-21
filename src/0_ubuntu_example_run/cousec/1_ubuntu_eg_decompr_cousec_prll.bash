#!/bin/bash

# settings and folders: src/config.R, which every R script sources from the project root
cd ~/r_aamne_wwz && sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
# sector definitions aggregates for sector-sector relations: classification CSV of AAMNE_VERSION, into the raw-data folder
eval "$(Rscript src/config.R)"
sudo wget -O "$raw_data/$file_codes_sector" https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/data_urls/"$file_codes_sector"

# for parallel processing
cd ~/0_scripts
[ -f 2_decompr_cousec_prll.R ] && sudo rm 2_decompr_cousec_prll.R
sudo wget -O 2_decompr_cousec_prll.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/cousec/2_decompr_cousec_prll.R

[ -f 2_decompr_cousec_prll_output.log ] && sudo rm 2_decompr_cousec_prll_output.log
# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz
# to avoid that the r scripts stops becuase it looses connection:
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep '^AAMNE_')
sudo env "${aamne_env[@]}" nohup Rscript ~/0_scripts/2_decompr_cousec_prll.R > ~/0_scripts/2_decompr_cousec_prll_output.log 2>&1 &
