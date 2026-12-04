> **Archived (December 2026).** This fork is no longer maintained. Its monthly ISO builds have stopped, and the
> releases here are left as they were. To make an Arch Linux USB stick with a live desktop (KDE Plasma, GNOME, Xfce,
> Cinnamon, MATE or LXQt), built fresh from the current Arch packages, use
> [ALG USB Builder](https://github.com/Howarddj/alg-usb-builder) on Linux or Windows.

# alg-xfce
ALG edition with customized  XFCE 4.

## Ready-made ISOs

The *Build ISO* workflow (`.github/workflows/build-iso.yml`) builds this edition with the current Arch packages on the
2nd of every month, and when run by hand (Actions → Build ISO → Run workflow) or by pushing an `iso-*` tag. Each build
is published under Releases, which is where the ALG USB Builder app (Linux and Windows) downloads it from.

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

## ALG App Store

`./buildiso` builds the App Store from [Howarddj/alg-app-store](https://github.com/Howarddj/alg-app-store)
(`./build-app-store`) and puts that version on the ISO instead of the one in alg-repo.
To use the alg-repo version instead: `ALG_APP_STORE=upstream ./buildiso`.
To build from another branch or fork: `ALG_APP_STORE_REF=<branch>` / `ALG_APP_STORE_REPO=<git url>`.
