#!/usr/bin/env bash
# Bootable USB maker for ALG
# SPDX-License-Identifier: GPL-3.0
#
#   ./bootableusb.sh                    newest ISO in out/, pick the stick from a list
#   ./bootableusb.sh my.iso             a specific ISO
#   ./bootableusb.sh my.iso /dev/sdX    a specific stick (still asks you to confirm)
#
# Only USB/removable disks are offered; the disk your system runs from is never offered.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

say()  { printf '\e[1;32m==>\e[0m %s\n' "$*"; }
die()  { printf '\e[1;31m==> ERROR:\e[0m %s\n' "$*" >&2; exit 1; }

# --- ISO ----------------------------------------------------------------------
iso=${1:-}
if [[ -z $iso ]]; then
    iso=$(ls -t out/*.iso 2>/dev/null | head -1 || true)
    [[ -n $iso ]] || die "No ISO in out/. Build one with ./buildiso, or pass the ISO's path."
fi
[[ -f $iso ]] || die "ISO not found: $iso"
iso_bytes=$(stat -c %s "$iso")
if [[ -f $iso.sha256 ]]; then
    say "Checking $(basename "$iso") against its checksum"
    (cd "$(dirname "$iso")" && sha256sum --quiet -c "$(basename "$iso").sha256") || die "Checksum mismatch: rebuild or re-download the ISO."
fi

# --- stick ----------------------------------------------------------------------
# Disks holding /, /boot, /efi or swap are never candidates.
sys_disks=" "
while read -r src; do
    [[ $src == /dev/* ]] || continue
    for d in $(lsblk -nspo NAME,TYPE "$src" 2>/dev/null | awk '$2=="disk"{print $1}'); do sys_disks+="$d "; done
done < <( { findmnt -nro SOURCE / ; findmnt -nro SOURCE /boot; findmnt -nro SOURCE /efi; findmnt -nro SOURCE /boot/efi; swapon --noheadings --raw --show=NAME; } 2>/dev/null | sed 's/\[.*//')

declare -a cand=() desc=()
re='PATH="([^"]*)" TYPE="([^"]*)" TRAN="([^"]*)" RM="([^"]*)" SIZE="([^"]*)" MODEL="([^"]*)"'
while read -r line; do
    [[ $line =~ $re ]] || continue
    path=${BASH_REMATCH[1]} type=${BASH_REMATCH[2]} tran=${BASH_REMATCH[3]}
    rm=${BASH_REMATCH[4]} size=${BASH_REMATCH[5]} model=${BASH_REMATCH[6]//\\x20/ }
    model=${model%"${model##*[! ]}"}
    [[ $type == disk ]] || continue
    [[ $tran == usb || $rm == 1 ]] || continue
    [[ $sys_disks == *" $path "* ]] && continue
    (( size >= iso_bytes )) || continue
    cand+=("$path")
    desc+=("$path  $(numfmt --to=iec --suffix=B "$size")  ${model:-USB disk}")
done < <(lsblk -dnbpPo PATH,TYPE,TRAN,RM,SIZE,MODEL)

dev=${2:-}
if [[ -n $dev ]]; then
    printf '%s\n' "${cand[@]}" | grep -qx -- "$dev" \
        || die "$dev is not a USB/removable disk of at least $(numfmt --to=iec "$iso_bytes")B, or it's a system disk."
else
    (( ${#cand[@]} )) || die "No USB stick of at least $(numfmt --to=iec "$iso_bytes")B found. Plug one in and try again."
    echo "USB sticks found:"
    for i in "${!desc[@]}"; do echo "  $((i+1))) ${desc[$i]}"; done
    read -rp "Which one? [1-${#cand[@]}] " n
    [[ $n =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#cand[@]} )) || die "No stick chosen."
    dev=${cand[$((n-1))]}
fi

echo
lsblk -po NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS "$dev"
echo
echo "EVERYTHING on $dev will be erased and replaced with $(basename "$iso")."
read -rp "Type the device name ($dev) to continue: " c
[[ $c == "$dev" ]] || die "Cancelled, nothing was written."

# --- write ----------------------------------------------------------------------
say "Unmounting $dev"
lsblk -lnpo NAME,MOUNTPOINTS "$dev" | awk 'NF>1 {print $1}' | while read -r part; do sudo umount "$part"; done
say "Writing (the stick's own write speed is the limit)"
sudo wipefs -aq "$dev"
sudo dd if="$iso" of="$dev" bs=4M oflag=direct conv=fsync status=progress
sync
say "Verifying"
sudo cmp -n "$iso_bytes" "$iso" "$dev" || die "Verification failed: what's on $dev doesn't match the ISO. Try another stick or port."
sudo partprobe "$dev" 2>/dev/null || true
say "Done. $dev now boots $(basename "$iso") (UEFI and BIOS). You can unplug it."
