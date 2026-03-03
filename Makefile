TAGS ?=
LIMIT ?=
VERBOSE ?=

ifdef TAGS
	TAGS_STRING = --tags $(TAGS)
endif
ifdef LIMIT
	LIMIT_STRING = --limit $(LIMIT)
endif
ifdef VERBOSE
	VERBOSE_STRING = -$(shell printf 'v%.0s' $$(seq 1 $(VERBOSE)))
endif

ANSIBLE_ARGS = $(TAGS_STRING) $(LIMIT_STRING) $(VERBOSE_STRING)

##@ Setup
.PHONY: help
help: ## This help message
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^(\s|[a-zA-Z_0-9-])+:.*?##/ { printf "  \033[36m%-35s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

.PHONY: deps
deps: ## Install ansible-galaxy collections and roles from requirements.yml
	ansible-galaxy collection install -r requirements.yml
	ansible-galaxy role install -r requirements.yml

##@ Common Tasks
.PHONY: win-iso
win-iso: ## configure windows iso to hypervisoer
	ansible-playbook $(ANSIBLE_ARGS) playbooks/win-iso.yml

.PHONY: deploy
deploy: ## deploy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/deploy.yml

.PHONY: configure11
configure11: ## configure windows 11 vm
	ansible-playbook $(ANSIBLE_ARGS) playbooks/configure11.yml

.PHONY: buildfreecad
buildfreecad: ## build freecad
	ansible-playbook $(ANSIBLE_ARGS) playbooks/buildfreecad.yml

.PHONY: destroy
destroy: ## destroy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/destroy.yml

.PHONY: macos-setup
macos-setup: ## Setup macOS VM prerequisites
	ansible-playbook $(ANSIBLE_ARGS) playbooks/macos-setup.yml

.PHONY: macos-deploy
macos-deploy: ## Deploy macOS VMs
	ansible-playbook $(ANSIBLE_ARGS) playbooks/macos-deploy.yml

.PHONY: macos-destroy
macos-destroy: ## Destroy macOS VMs
	ansible-playbook $(ANSIBLE_ARGS) playbooks/macos-destroy.yml
##@ CI / Linter tasks
.PHONY: lint
lint: ## Run ansible-lint on the codebase
	ansible-lint -v

.PHONY: yamllint
yamllint: ## Run yamllint on the codebase
	yamllint .

.PHONY: syntax-check
syntax-check: ## Run ansible-playbook --syntax-check on all playbooks
	@for pb in playbooks/*.yml; do \
		echo "Checking $$pb..."; \
		ansible-playbook --syntax-check $$pb; \
	done
