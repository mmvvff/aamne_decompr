#!/bin/bash

# Calculate the number of cores to use (total available minus 2) to avoid system overload
cores=$(($(nproc) - 2))

# Create a directory for the zipped files if it doesn't exist
cd ~ && sudo mkdir -p ~/zipped

# Change to the home directory and ensure proper permissions for the source directory
sudo chown $USER:$USER ~/zipped

# Move to the zipped directory
cd ~/zipped

# Remove any existing compressed file with the same name
[ -f R_aamne_decompr_cousec.tar.gz ] && sudo rm R_aamne_decompr_cousec.tar.gz

# pipeline folder (pipeline_dir) from src/config.R: AAMNE_PIPELINE_DIR (default 2_pipeline); relative paths start at the project root
eval "$(cd ~/r_aamne_wwz && Rscript src/config.R)"

# Compress the cousec results (*_wwz_cousec.rds in store/ and out/ of R_aamne_decompr, shared with cou and data prep) using tar and pigz (parallel gzip)
# The -9 flag sets maximum compression, and -p $cores specifies the number of cores to use
tar cf - "$pipeline_dir"/R_aamne_decompr/store/*_wwz_cousec.rds "$pipeline_dir"/R_aamne_decompr/out/*_wwz_cousec.rds | pigz -9 -p $cores > R_aamne_decompr_cousec.tar.gz

# Check if the compressed file exists and has content
if [ -s R_aamne_decompr_cousec.tar.gz ]; then
    echo "Compression completed successfully using $cores cores"
else
    echo "Compression failed"
    exit 1
fi

# to copy individual file
# gsutil cp ~/zipped/R_aamne_decompr_cousec.tar.gz gs://zipped2download/

# to sync all contents of folder
# gsutil -m rsync -r ~/zipped/ gs://zipped2download/
