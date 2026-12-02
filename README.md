# alg-xfce
ALG edition with customized  XFCE 4.

## Build the ISO and a bootable USB stick (Arch Linux, December 2026)

On an up-to-date Arch Linux system:

```sh
./buildiso          # builds out/<edition>-YYYY.MM-x86_64.iso, then offers to write a USB stick
./buildiso --usb    # build, then go straight to the USB step
./buildiso --check  # only check that every package is still in the repos
./bootableusb.sh    # write the newest ISO in out/ to a USB stick
```

- `buildiso` needs archiso 92 or newer (the release behind Arch's 2026.12.01 ISO) and installs or updates it with
  `pacman -Syu`. Before building, it checks every entry in `packages.x86_64` against the repos in `pacman.conf`. If any
  are gone, it lists them and offers to comment them out (`ALG_DROP_MISSING=1` does that without asking).
- `bootableusb.sh` only offers USB or removable disks that are big enough, never the disk your system runs from. It
  makes you type the device name to confirm, writes the image, and checks the stick against the ISO.
