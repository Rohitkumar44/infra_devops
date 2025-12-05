#!/bin/bash
set -e

TF_DIR="terraform"
LOG_FILE="deployment_$(date +%Y%m%d_%H%M%S).log"

echo "Starting One-Click Deployment..."
echo "----------------------------------------------"

if [ ! -d "$TF_DIR" ]; then
    echo "ERROR: Terraform directory '$TF_DIR' not found."
    exit 1
fi

cd "$TF_DIR"

echo "1. Initializing Terraform..."
terraform init

echo "2. Validating Configuration..."
if ! terraform validate; then
    echo "ERROR: Terraform validation failed."
    exit 1
fi

echo "3. Applying Infrastructure (This may take 5-10 minutes)..."
# The --auto-approve flag makes this truly "one-click"
terraform apply -auto-approve | tee "../$LOG_FILE"

if [ $? -eq 0 ]; then
    echo "---------------------------------------------------"
    echo " Deployment Successful!"
    
    ALB_DNS=$(terraform output -raw alb_dns_name)
    
    echo "ALB DNS Name (Test URL): http://${ALB_DNS}"
    echo "Deployment logs saved to $LOG_FILE in the root directory."
else
    echo "---------------------------------------------------"
    echo " Deployment Failed. Check $LOG_FILE for details."
fi

cd ..
