#!/bin/bash

# prepare decompr inputs (run once; cou and cousec both read its output)
cd ~/0_scripts
[ -f 1_prepdata_sngl.R ] && sudo rm 1_prepdata_sngl.R
sudo wget -O 1_prepdata_sngl.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/1_prepdata_sngl.R

[ -f 1_prepdata_sngl_output.log ] && sudo rm 1_prepdata_sngl_output.log
# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz
# settings and folders: src/config.R, which every R script sources from the project root
sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
# to avoid that the r script stops because it loses connection:
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep '^AAMNE_')
sudo env "${aamne_env[@]}" nohup Rscript ~/0_scripts/1_prepdata_sngl.R > ~/0_scripts/1_prepdata_sngl_output.log 2>&1 &
