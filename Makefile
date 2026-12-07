

UNAME := $(shell uname)
HOSTNAME := $(shell hostname)

# Tailscale tailnet (MagicDNS names survive address changes, unlike the old
# 100.64.0.x headscale pool).
TS := tail8f067a.ts.net
GMKTEC := root@gmktec.$(TS)
# asus and beershot are currently NOT members of the tailnet; `tailscale ping`
# for their old headscale addresses answers "no matching peer". Replace these
# with MagicDNS names once they have rejoined.
ASUS := root@100.64.0.7
BEERSHOT := root@100.64.0.1

home:
ifndef TARGET
	home-manager switch --flake ".#${USER}@${HOSTNAME}"
else
	home-manager switch --flake $(TARGET)
endif



switch:
ifeq ($(UNAME), Darwin)
	echo "skipping"
else
	sudo nix-collect-garbage -d
	sudo nixos-rebuild switch --flake ".#" --show-trace
endif


boot:
ifeq ($(UNAME), Darwin)
	echo "skipping"
else
	sudo nix-collect-garbage -d
	sudo nixos-rebuild boot --flake ".#"
endif


test:
ifeq ($(UNAME), Darwin)
	echo "skipping"
else
	sudo nixos-rebuild test --flake ".#"
endif


gmktec-switch:
	nixos-rebuild switch --flake .#gmktec --build-host localhost --no-reexec --target-host $(GMKTEC)

#pi-switch:
#	nixos-rebuild switch --flake .#beershot --build-host localhost --no-reexec --target-host $(BEERSHOT)

asus-switch:
	nixos-rebuild switch --flake .#asus --build-host localhost --no-reexec --target-host $(ASUS)



gmktec-boot:
	nixos-rebuild boot --flake .#gmktec --build-host localhost --no-reexec --target-host $(GMKTEC)

pi-boot:
	nixos-rebuild boot --flake .#beershot --build-host localhost --no-reexec --target-host $(BEERSHOT)

asus-boot:
	nixos-rebuild boot --flake .#asus --build-host localhost --no-reexec --target-host $(ASUS)

