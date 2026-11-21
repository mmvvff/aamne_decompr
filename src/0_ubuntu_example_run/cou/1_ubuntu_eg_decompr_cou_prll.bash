#!/bin/bash

# for parallel processing
cd ~/0_scripts
[ -f 2_decompr_cou_prll.R ] && sudo rm 2_decompr_cou_prll.R
sudo wget -O 2_decompr_cou_prll.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/cou/2_decompr_cou_prll.R

[ -f 2_decompr_cou_prll_output.log ] && sudo rm 2_decompr_cou_prll_output.log
# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz
# settings and folders: src/config.R, which every R script sources from the project root
sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
# to avoid that the r script stops because it loses connection:
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep '^AAMNE_')
sudo env "${aamne_env[@]}" nohup Rscript ~/0_scripts/2_decompr_cou_prll.R > ~/0_scripts/2_decompr_cou_prll_output.log 2>&1 &
