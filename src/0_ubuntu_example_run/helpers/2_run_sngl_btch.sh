#!/bin/bash

# usage: 2_run_sngl_btch.sh <batch script in ~/0_scripts/sngl_btch> [GB of RAM per year; default by data source: 10 aAMNE, 5 ICIO]
script=$1

# run from the project root: scripts resolve AAMNE_PROJECT_DIR (default ".") against it
cd ~/r_aamne_wwz

# settings and folders: src/config.R, which every R script sources from the project root; it prints
# the years of the yearly CSVs and the GB of RAM per year of their data source (AAMNE or ICIO)
sudo mkdir -p src && sudo wget -O src/config.R https://raw.githubusercontent.com/mmvvff/aamne_decompr/main/src/config.R
eval "$(Rscript src/config.R)"
years=($years)
gb_per_year=${2:-$gb_per_worker}
n=${#years[@]}

# parallel batches: (RAM GB - 2) / GB per year, at least 1
ram_gb=$(awk '/MemTotal/ {print int($2 / 1024 / 1024 + 0.999)}' /proc/meminfo)
slots=$(( (ram_gb - 2) / gb_per_year )); (( slots < 1 )) && slots=1

# years per batch: spread evenly over the slots, capped at 3
size=$(( (n + slots - 1) / slots )); (( size > 3 )) && size=3

# one "<first year> <last year>" line per batch; xargs runs $slots at a time and queues the rest
# sudo resets the environment: pass the exported AAMNE_* settings to R (one array element per variable, so values keep their spaces)
echo "Starting $script: $n years, $slots at a time, $size years per batch"
for (( k = 0; k < n; k += size )); do
    batch=("${years[@]:k:size}")
    echo "${batch[0]} ${batch[${#batch[@]}-1]}"
done | nohup xargs -P "$slots" -L 1 bash -c \
    'aamne_env=(); while IFS= read -r v; do aamne_env+=("$v"); done < <(env | grep "^AAMNE_"); sudo env "${aamne_env[@]}" Rscript ~/0_scripts/sngl_btch/"$0" "$1" "$2" > ~/0_scripts/"${0%.R}_$1-$2_output.log" 2>&1' \
    "$script" > /dev/null 2>&1 &

echo "All batches have been queued in the background."
