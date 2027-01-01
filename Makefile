.DEFAULT_GOAL := build

OS      := $(shell uname -r | grep -qi wsl && echo wsl || uname | tr '[:upper:]' '[:lower:]')
MACHINE := $(shell uname -m | tr '[:upper:]' '[:lower:]')
NIXOPTS := --extra-experimental-features "nix-command flakes"

WIDTH := 80
SYSTEM := "os: $(OS), machine: $(MACHINE)"
define space
	$$(($(WIDTH) - $(shell echo -n $(1) | wc -c)))
endef
define announce
	@printf "╭%s╮\n" "$(shell printf '%*s' $(WIDTH) '' | sed 's/ /─/g')"
	@printf "│%*s%s%*s│\n" $$(($(call space,$(SYSTEM))/2)) "" $(SYSTEM) $$(($(call space,$(SYSTEM))/2 + $(call space,$(SYSTEM))%2))
	@printf "│%*s%s%*s│\n" $$(($(call space,$(1))/2)) "" "$(1)" $$(($(call space,$(1))/2 + $(call space,$(1))%2))
	@printf "╰%s╯\n" "$(shell printf '%*s' $(WIDTH) '' | sed 's/ /─/g')"
endef

.PHONY: setup build switch linux/build linux/switch vm/install pc/install \
	update shell check repair clean format size

setup:
ifeq (, $(shell which nix))
	$(call announce,Installing Determinate Nix Installer...)
	curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
endif

build:
ifeq ($(OS), darwin)
	$(call announce,nix build .#darwinConfigurations.macos.system)
	@nix ${NIXOPTS} build .#darwinConfigurations.macos.system --show-trace
else ifeq ($(OS), wsl)
	$(call announce,sudo nixos-rebuild build --flake .#nixos-wsl)
	@sudo nixos-rebuild build --flake .#nixos-wsl
else
    ifeq ($(MACHINE), aarch64)
	$(call announce,sudo nixos-rebuild build --flake .#nixos-aarch64)
	@sudo nixos-rebuild build --flake .#nixos-aarch64
    else
	$(call announce,sudo nixos-rebuild build --flake .#nixos-x86_64)
	@sudo nixos-rebuild build --flake .#nixos-x86_64
    endif
endif

switch:
ifeq ($(OS), darwin)
	$(call announce,darwin-rebuild switch --flake .#macos)
	@nix ${NIXOPTS} build .#darwinConfigurations.macos.system --show-trace
	@sudo ./result/sw/bin/darwin-rebuild switch --flake .#macos
else ifeq ($(OS), wsl)
	$(call announce,sudo nixos-rebuild switch --flake .#nixos-wsl)
	@sudo nixos-rebuild switch --flake .#nixos-wsl
else
    ifeq ($(MACHINE), aarch64)
	$(call announce,sudo nixos-rebuild switch --flake .#nixos-aarch64)
	@sudo nixos-rebuild switch --flake .#nixos-aarch64
    else
	$(call announce,sudo nixos-rebuild switch --flake .#nixos-x86_64)
	@sudo nixos-rebuild switch --flake .#nixos-x86_64
    endif
endif

linux/build:
	$(call announce,nix build .#homeConfigurations.linux.activationPackage)
	@nix ${NIXOPTS} build .#homeConfigurations.linux.activationPackage --show-trace

linux/switch:
	$(call announce,./result/activate)
	@nix ${NIXOPTS} build .#homeConfigurations.linux.activationPackage --show-trace
	@./result/activate

# Install on a machine booted from the NixOS ISO. Both erase its disk.
vm/install: HOST = nixos-aarch64
pc/install: HOST = nixos-x86_64
vm/install pc/install:
	@./scripts/install.sh $(@D) "$(NIXADDR)" "$(HOST)" \
		"$$(nix $(NIXOPTS) eval --raw .#lib.user.name)" $(DISK)

update:
	$(call announce,nix flake update)
	@nix ${NIXOPTS} flake update

shell:
	$(call announce,nix develop)
	@nix ${NIXOPTS} develop

check:
	$(call announce,nix flake check --all-systems --no-build)
	@nix ${NIXOPTS} flake check --all-systems --no-build

repair:
	$(call announce,nix store verify --no-trust --repair --all)
	@nix store verify --no-trust --repair --all

# What takes up space in the running system, e.g. `make size N=50`.
size:
	@./scripts/size.sh $(N)

clean:
	$(call announce,nix-collect-garbage --delete-older-than 5d)
	nix-collect-garbage --delete-older-than 5d
	sudo nix-collect-garbage --delete-older-than 5d

format:
	$(call announce,nix fmt)
	@nix fmt
