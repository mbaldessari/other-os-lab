TAGS ?=
LIMIT ?=
VERBOSE ?= 2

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

##@ Common Tasks run on remote KVM
.PHONY: win-iso
win-iso: ## configure windows iso to hypervisoer
	ansible-playbook $(ANSIBLE_ARGS) playbooks/win-iso.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

.PHONY: deploy
deploy: ## deploy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/deploy.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

.PHONY: configure11
configure11: ## configure windows 11 vm
	ansible-playbook $(ANSIBLE_ARGS) playbooks/configure11.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

.PHONY: buildfreecad
buildfreecad: ## build freecad
	ansible-playbook $(ANSIBLE_ARGS) playbooks/buildfreecad.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

.PHONY: package
package: ## package freecad into 7z archive
	ansible-playbook $(ANSIBLE_ARGS) playbooks/package.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

.PHONY: destroy
destroy: ## destroy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/destroy.yml -e hypervisor=kvm -e '{"test_vms": ["win11"]}'

##@ Common Tasks run on local KVM
.PHONY: win-iso-local
win-iso-local: ## configure windows iso to hypervisoer
	ansible-playbook $(ANSIBLE_ARGS) playbooks/win-iso.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

.PHONY: deploy-local
deploy-local: ## deploy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/deploy.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

.PHONY: configure11-local
configure11-local: ## configure windows 11 vm
	ansible-playbook $(ANSIBLE_ARGS) playbooks/configure11.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

.PHONY: buildfreecad-local
buildfreecad-local: ## build freecad
	ansible-playbook $(ANSIBLE_ARGS) playbooks/buildfreecad.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

.PHONY: package-local
package-local: ## package freecad into 7z archive
	ansible-playbook $(ANSIBLE_ARGS) playbooks/package.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

.PHONY: destroy-local
destroy-local: ## destroy windows vms
	ansible-playbook $(ANSIBLE_ARGS) playbooks/destroy.yml -e hypervisor=kvmlocal -e '{"test_vms": ["win11bis"]}'

##@ macOS Tasks (macmini)
.PHONY: buildfreecad-macos
buildfreecad-macos: ## build freecad on macOS
	ansible-playbook $(ANSIBLE_ARGS) playbooks/buildfreecad-macos.yml

.PHONY: package-macos
package-macos: ## package freecad into DMG archive on macOS
	ansible-playbook $(ANSIBLE_ARGS) playbooks/package-macos.yml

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
