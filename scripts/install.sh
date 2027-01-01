#!/usr/bin/env bash
# Install a NixOS configuration of this repository over SSH on a machine that is
# booted from the official NixOS ISO. Run through `make vm/install` for virtual
# machines or `make pc/install` for real hardware.
#
# usage: install.sh vm|pc <address> <configuration> <user> [disk]
#
# Erases a whole disk after asking for confirmation. When an earlier run was
# interrupted and the machine is still up, it can continue without erasing.
#
# With `pc`, the hardware configuration is generated on the machine. With `vm`,
# the one in the repository is used, it fits every VM.
set -euo pipefail

die() {
  echo "install: $*" >&2
  exit 1
}

step() {
  printf '\n==> %s\n' "$*"
}

[ $# -ge 4 ] || die "usage: install.sh vm|pc <address> <configuration> <user> [disk]"
mode=$1
addr=$2
config=$3
user=$4
disk=${5:-}
case $mode in (vm | pc) ;; (*) die "unknown mode: $mode" ;; esac
[ -n "$addr" ] || die "no address, run: make $mode/install NIXADDR=<IP address>"

repo=$(cd "$(dirname "$0")/.." && pwd)
target=/home/$user/Projects/nix/nix-config
hardware=nixos/${config#nixos-}/hardware-configuration.nix
[ -f "$repo/$hardware" ] || die "$config has no $hardware"

step "Evaluating $config"
arch=$(nix --extra-experimental-features "nix-command flakes" eval --raw \
  "$repo#nixosConfigurations.$config" \
  --apply 'n: if n.config.boot.loader.systemd-boot.enable then n.pkgs.stdenv.hostPlatform.uname.processor else ""')
[ -n "$arch" ] || die "$config does not use systemd-boot, it cannot be installed on a disk"

# One connection for all steps, so that the password is only asked once. The ISO
# has a new host key on every boot, so there is nothing to compare it with.
control=$(mktemp -d /tmp/nixos-install.XXXXXX)
ssh_opts=(
  -o ControlMaster=auto
  -o ControlPath="$control/s"
  -o ControlPersist=60
  -o ServerAliveInterval=30
  -o StrictHostKeyChecking=no
  -o UserKnownHostsFile=/dev/null
  -o LogLevel=ERROR
)
cleanup() {
  ssh "${ssh_opts[@]}" -O exit "root@$addr" 2>/dev/null || true
  rm -rf "$control"
}
trap cleanup EXIT

remote() {
  ssh "${ssh_opts[@]}" "root@$addr" "$@"
}

step "Checking root@$addr"
# Refuse anything but the installer, an installed system must never be erased.
remote bash -s -- "$arch" <<'EOF'
set -eu
. /etc/os-release
fail() { echo "install: $*" >&2; exit 1; }
[ "${VARIANT_ID:-}" = installer ] || fail "this is not the NixOS installer ISO, refusing to continue"
[ "$(uname -m)" = "$1" ] || fail "the configuration is for $1, this machine is $(uname -m)"
[ -d /sys/firmware/efi ] || fail "the machine has to boot with UEFI"
EOF

# Whole disks that are not in use, except by an earlier run of this script. This
# leaves out the drive with the ISO.
disks=$(remote bash -s <<'EOF'
set -eu
lsblk -dnpo NAME,TYPE | while read -r name type; do
  [ "$type" = disk ] || continue
  # The leading parenthesis is for the bash 3.2 of macOS.
  case $name in (/dev/zram* | /dev/loop* | /dev/fd*) continue ;; esac
  if lsblk -nro MOUNTPOINTS "$name" | grep -v '^/mnt' | grep -q .; then
    continue
  fi
  echo "$name"
done
EOF
)
[ -n "$disks" ] || die "no unused disk found"

if [ -z "$disk" ]; then
  if [ "$(echo "$disks" | wc -l)" -eq 1 ]; then
    disk=$disks
  else
    echo
    # Word splitting is wanted, one argument for each disk.
    # shellcheck disable=SC2086
    remote lsblk -dpo NAME,SIZE,TRAN,MODEL,SERIAL $disks
    echo
    read -r -p "Several disks found. Install on which one? " disk
  fi
fi
echo "$disks" | grep -qxF -- "$disk" || die "'$disk' is not an unused disk, nothing was changed"

echo
remote lsblk -po NAME,SIZE,FSTYPE,LABEL,MODEL "$disk"
echo

# Still mounted from an earlier run of this script?
resume=no
if remote bash -s -- "$disk" <<'EOF'
[ "$(findmnt -no LABEL /mnt)" = nixos ] &&
  [ "$(lsblk -nrpo PKNAME "$(findmnt -no SOURCE /mnt)" | head -n 1)" = "$1" ]
EOF
then
  read -r -p "Continue the interrupted installation without erasing? [Y/n] " answer
  case $answer in ([nN]*) ;; (*) resume=yes ;; esac
fi

if [ "$resume" = no ]; then
  echo "EVERYTHING on $disk of $addr will be erased, including other operating systems."
  read -r -p "Type $disk to continue: " answer
  [ "$answer" = "$disk" ] || die "cancelled, nothing was changed"

  step "Partitioning $disk"
  remote bash -s -- "$disk" <<'EOF'
set -eu
disk=$1
if mountpoint -q /mnt; then umount -R /mnt; fi
wipefs -af "$disk"
sgdisk --zap-all "$disk"
sgdisk -n 1:0:+1G -t 1:ef00 -c 1:boot -n 2:0:0 -t 2:8300 -c 2:nixos "$disk"
partprobe "$disk"
udevadm settle
# By number instead of label, other disks can have the same labels.
part() { lsblk -nrpo NAME,PARTN "$disk" | awk -v n="$1" '$2 == n { print $1 }'; }
boot=$(part 1)
root=$(part 2)
[ -b "$boot" ] && [ -b "$root" ]
mkfs.fat -F 32 -n boot "$boot"
mkfs.ext4 -qF -L nixos "$root"
udevadm settle
mount "$root" /mnt
mkdir -p /mnt/boot
mount -o umask=0077 "$boot" /mnt/boot
EOF
fi

step "Copying $repo"
remote mkdir -p "/mnt$target"
# Without owners: the files belong to root during the installation.
rsync -rlptz -e "ssh ${ssh_opts[*]}" \
  --exclude /.agent-shell --exclude /.csearchindex --exclude /.tgrep \
  --exclude /result --exclude .DS_Store \
  "$repo/" "root@$addr:/mnt$target/"

if [ "$mode" = pc ]; then
  step "Detecting the hardware"
  remote "nixos-generate-config --root /mnt --show-hardware-config > /tmp/hardware.nix &&
    cp /tmp/hardware.nix '/mnt$target/$hardware'"
fi

step "Installing $config"
# The ISO runs from RAM, so keep the download cache on the disk. Finished builds
# and downloads are kept, so trying again after a network error is cheap.
until ssh -t "${ssh_opts[@]}" "root@$addr" "XDG_CACHE_HOME=/mnt/.install-cache nixos-install --root /mnt \
  --flake '/mnt$target#$config' --no-root-passwd --no-channel-copy --keep-going \
  --option accept-flake-config true"; do
  echo
  read -r -p "The installation failed. Try again, keeping what is done? [Y/n] " answer
  case $answer in ([nN]*) die "stopped, run the same command again to continue" ;; esac
done
remote rm -rf /mnt/.install-cache
remote nixos-enter --root /mnt -c "'chown -R $user:users /home/$user && chmod 700 /home/$user'"

step "Password for $user (login screen and sudo)"
until ssh -t "${ssh_opts[@]}" "root@$addr" "nixos-enter --root /mnt -c 'passwd $user'"; do
  echo "Try again."
done

if [ "$mode" = pc ]; then
  step "Hardware configuration"
  echo "The machine was installed with a new $hardware."
  echo "Without it, the repository would not boot this machine."
  read -r -p "Replace the file in $repo? [Y/n] " answer
  case $answer in
    ([nN]*) echo "Not replaced, it is only in $target on the machine." ;;
    (*)
      remote cat "/mnt$target/$hardware" >"$control/hardware.nix"
      [ -s "$control/hardware.nix" ] || die "could not copy $hardware"
      cp "$control/hardware.nix" "$repo/$hardware"
      echo "Replaced, check it with git diff and commit it."
      ;;
  esac
fi

step "Shutting down"
remote "sync; umount -R /mnt; systemctl poweroff" || true
echo "Done. Remove the ISO or the USB drive, then start the machine."
