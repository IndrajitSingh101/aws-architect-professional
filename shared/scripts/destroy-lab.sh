#!/usr/bin/env bash
# Destroy Terraform resources in the current directory (or path passed as $1).
# Usage:
#   ./destroy-lab.sh
#   ./destroy-lab.sh /path/to/lab/terraform

set -euo pipefail

TARGET="${1:-.}"
cd "$TARGET"

if [[ ! -f "main.tf" && ! -f "versions.tf" && ! -d ".terraform" ]]; then
  echo "ERROR: No Terraform project found in $(pwd)"
  echo "Run from a lab terraform/ directory, or pass its path."
  exit 1
fi

echo "=============================================="
echo " DESTROYING: $(pwd)"
echo "=============================================="
echo "This will permanently delete AWS resources."
read -r -p "Type 'destroy' to confirm: " CONFIRM
if [[ "$CONFIRM" != "destroy" ]]; then
  echo "Aborted."
  exit 0
fi

if [[ ! -d ".terraform" ]]; then
  terraform init -input=false
fi

terraform destroy -auto-approve
echo "Done. Verify in AWS Console → Resource Groups / Cost Explorer that nothing remains tagged Project=sap-c02-lab."
