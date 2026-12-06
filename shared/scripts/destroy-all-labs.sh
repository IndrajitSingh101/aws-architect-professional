#!/usr/bin/env bash
# Walk the repo and destroy every lab that has a terraform state.
# Safe-ish: skips dirs without .terraform or terraform.tfstate*

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
FOUND=0

echo "Scanning for lab states under: $ROOT"
echo

while IFS= read -r -d '' TFDIR; do
  DIR="$(dirname "$TFDIR")"
  # Skip shared scaffolding
  if [[ "$DIR" == *"/shared/"* ]]; then
    continue
  fi
  if [[ -f "$DIR/terraform.tfstate" || -f "$DIR/terraform.tfstate.backup" || -d "$DIR/.terraform" ]]; then
    echo ">>> Found state: $DIR"
    FOUND=$((FOUND + 1))
    (
      cd "$DIR"
      terraform init -input=false >/dev/null 2>&1 || true
      terraform destroy -auto-approve || echo "WARN: destroy failed in $DIR — check manually"
    )
  fi
done < <(find "$ROOT" -type d -name terraform -print0)

if [[ "$FOUND" -eq 0 ]]; then
  echo "No lab states found. Nothing to destroy."
else
  echo
  echo "Processed $FOUND lab(s)."
  echo "Double-check: AWS Console → EC2 / VPC / RDS / S3 for Project=sap-c02-lab tags."
fi
