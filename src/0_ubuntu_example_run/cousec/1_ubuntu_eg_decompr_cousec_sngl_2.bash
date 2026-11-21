#!/bin/bash

# collect processed data
# download scripts
cd ~/0_scripts/sngl_btch &&
[ -f 2_decompr_cousec_sngl_btch_end.R ] && sudo rm 2_decompr_cousec_sngl_btch_end.R
sudo wget -O 2_decompr_cousec_sngl_btch_end.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/cousec/bash_prll/2_decompr_cousec_sngl_btch_end.R

[ -f 2_decompr_cousec_sngl_btch_end_output.log ] && sudo rm 2_decompr_cousec_sngl_btch_end_output.log
# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz
# settings and folders: src/config.R, which every R script sources from the project root
sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
echo "Starting 2_decompr_cousec_sngl_btch_end.R"
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep '^AAMNE_')
sudo env "${aamne_env[@]}" nohup Rscript ~/0_scripts/sngl_btch/2_decompr_cousec_sngl_btch_end.R > ~/0_scripts/2_decompr_cousec_sngl_btch_end_output.log 2>&1 &
echo "2_decompr_cousec_sngl_btch_end.R started in background"
