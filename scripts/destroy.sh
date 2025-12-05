#!/bin/bash
set -e

TF_DIR="terraform"
LOG_FILE="teardown_$(date +%Y%m%d_%H%M%S).log"

echo "Starting Teardown..."
echo "---------------------------------------------------"

# 1. Check for Terraform directory
if [ ! -d "$TF_DIR" ]; then
    echo "ERROR: Terraform directory '$TF_DIR' not found."
    exit 1
fi

cd "$TF_DIR"

echo "1. Initializing Terraform..."
terraform init

echo "2. Destroying all infrastructure (This may take a few minutes)..."
terraform destroy -auto-approve | tee "../$LOG_FILE"

if [ $? -eq 0 ]; then
    echo "---------------------------------------------------"
    echo " Teardown Successful! All AWS resources have been destroyed."
    echo "Teardown logs saved to $LOG_FILE in the root directory."
else
    echo "---------------------------------------------------"
    echo " Teardown Failed. Some resources may remain. Check $LOG_FILE for details."
fi

cd ..
