#!/bin/bash

# for parallel processing
cd ~/0_scripts
[ -f 1_trnsfrm_indexed_prll.R ] && sudo rm 1_trnsfrm_indexed_prll.R
sudo wget -O 1_trnsfrm_indexed_prll.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/1_transform_indexed_example/1_trnsfrm_indexed_prll.R

# add directory permission before execution
cd ~
sudo chmod u+rwx ~/r_aamne_wwz

[ -f 1_trnsfrm_indexed_prll.log ] && sudo rm 1_trnsfrm_indexed_prll.log
# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz
# settings and folders: src/config.R, which every R script sources from the project root
sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
# to avoid that the r scripts stops becuase it looses connection:
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep '^AAMNE_')
sudo env "${aamne_env[@]}" nohup Rscript ~/0_scripts/1_trnsfrm_indexed_prll.R > ~/0_scripts/1_trnsfrm_indexed_prll.log 2>&1 &
