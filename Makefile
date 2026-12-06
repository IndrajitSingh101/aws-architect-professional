.PHONY: help init-lab destroy-lab destroy-all budget

ROOT := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
LAB_TF ?= terraform

help:
	@echo "SAP-C02 lab Makefile"
	@echo ""
	@echo "  make init-lab LAB=week-02-new-solutions/01-ha-web-app"
	@echo "  make destroy-lab LAB=week-02-new-solutions/01-ha-web-app"
	@echo "  make destroy-all"
	@echo "  make budget"

init-lab:
ifndef LAB
	$(error Set LAB=path/to/lab relative to repo root, e.g. week-02-new-solutions/01-ha-web-app)
endif
	cd "$(ROOT)$(LAB)/$(LAB_TF)" && terraform init

destroy-lab:
ifndef LAB
	$(error Set LAB=path/to/lab relative to repo root)
endif
	"$(ROOT)shared/scripts/destroy-lab.sh" "$(ROOT)$(LAB)/$(LAB_TF)"

destroy-all:
	"$(ROOT)shared/scripts/destroy-all-labs.sh"

budget:
	"$(ROOT)shared/scripts/setup-budget-alert.sh"