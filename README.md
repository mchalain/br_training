# Simple buildroot project for Linux Embedded training

This project build buildroot image for:
 * Raspberry Pi4
 * Raspberry Pi3

## Usage
### Settings
The host system must be a standard Linux distribution. A good choice may be Debian.

Docker is used to create a container for the building. Its installation depends on
the [Linux distribution](https://docs.docker.com/engine/install/).

#### For Debian:
Uninstall unofficial packages:

```shell
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc | cut -f1)
```

Setup the packets manager

```shell
# Add Docker's official GPG key:
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
```

Install Docker

```shell
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### Building
Buildroot is a makefiles' collection and must be call from a console shell.

As the build is host dependent, this repository provide a Dockerfile to build inside a sandbox.
But Buildroot needs to download source archives, and to win the download time, we collect then
into a host directory (default /mnt/buildroot-dl).

```shell
$ BR_DL=/opt/buildroot-dl ./utils/docker.sh training_rpi4
...
builder:/home/builder > make -C $HOME/buildroot O=$HOME/output_training_rpi4 BR2_EXTERNAL=$HOME/br_system training_rpi4_defconfig
...
builder:/home/builder > cd output_training_rpi4
builder:/home/builder/output_training_rpi4 > make
...
builder:/home/builder/output_training_rpi4 > cp -r images $HOME/br_system/output_training_rpi4
```

or

```shell
$ BR_DL=/opt/buildroot-dl ./utils/docker.sh training_rpi4
...
builder:/home/builder > ./build.sh
...
```

### Installation
The generated image must be written on a SD card. And it must be done directly from the host PC.
Take care of the device node of the card before to write, it is easy to **destroy** your file system

```shell
$ # after SD card insertion
$ sudo dmesg
...
[ 3788.343425] sd 4:0:0:0: [sdd] Attached SCSI removable disk
[ 3789.706161] EXT4-fs (sdd2): recovery complete
[ 3789.708194] EXT4-fs (sdd2): mounted filesystem with ordered data mode. Quota mode: none.
$ sudo umount /dev/sdd2
$ sudo dd if=images/sdcard.img of=/dev/sdd bs=1M
$ |
```

### Startup
 * Insert the SD card inside the board.
 * Plug the Serial to USB cable between the board and the PC host.
 * Open minicom on the PC host.
 * Plug the USB type C (or mini-USB depending on the board) cable to the board from the alimentation.
 * Open the shell on terminal. User: root Passwd: training

## Progression
Into the docs directory we can find several files to describe exercices:
 * [wifi](/docs/wifi.md) creates a Wifi hotspot with hostapd, dnsmasq and iptables
 * [U-Boot](/docs/u-boot.md) builds U-Boot for Rapsberry Pi

