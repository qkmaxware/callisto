#!/bin/bash

set -ouex pipefail

dnf5 -y remove firefox firefox-langpacks toolbox plasma-discover-rpm-ostree plasma-welcome-fedora
rm -rf /etc/skel/.mozilla   # remove excess mozilla config

# Replace fedora logos with generic logos
dnf -y swap fedora-logos callisto-logos --best --allowerasing --setopt=debug_solver=true

# Category: Hardware & Peripheral Management
dnf5 -y install libratbag-ratbagd solaar-udev openrgb-udev-rules nvme-cli smartmontools lshw powerstat intel-vaapi-driver alsa-firmware

# Category: Containers & Sandboxing
dnf5 -y install distrobox flatpak-spawn kind

# Category: Terminal Utilities & Productivity
dnf5 -y install fastfetch nano htop tmux fzf just wl-clipboard

# Category: Networking & Connectivity
dnf5 -y install net-tools tcpdump traceroute wireguard-tools

# Category: Security & Authentication
dnf5 -y install yubikey-manager pam-u2f pam_yubico pamu2fcfg

# Category: Mobile Device Support
dnf5 -y install libimobiledevice-utils usbmuxd

# Category: Typography
dnf5 install -y liberation-fonts google-carlito-fonts google-crosextra-caladea-fonts google-noto-fonts-common

dnf5 -y install courier-prime-fonts \
  --repofrompath='hyperreal-better_fonts,https://download.copr.fedorainfracloud.org/results/hyperreal/better_fonts/fedora-$releasever-x86_64/' \
  --setopt="hyperreal-better_fonts.gpgkey=https://download.copr.fedorainfracloud.org/results/hyperreal/better_fonts/pubkey.gpg"

dnf5 -y install fontconfig-font-replacements \
  --repofrompath='tigro-better_fonts,https://download.copr.fedorainfracloud.org/results/tigro/better_fonts/fedora-$releasever-x86_64/' \
  --setopt="tigro-better_fonts.gpgkey=https://download.copr.fedorainfracloud.org/results/tigro/better_fonts/pubkey.gpg"

# SUSE Font
dnf install -y unzip
wget -P /tmp/ https://github.com/SUSE/suse-font/releases/download/v2.001/suse-font-v2.001.zip
mkdir -p /usr/share/fonts/suse-fonts
unzip -j /tmp/suse-font-v2.001.zip "suse-font-v2.001/fonts/ttf/*.ttf" -d /usr/share/fonts/suse-fonts/
chmod 644 /usr/share/fonts/suse-fonts/*.ttf
rm /tmp/suse-font-v2.001.zip

# Rebuild user and system font caches to apply rerouting
fc-cache -f -v

# Category: Graphics, Media & Thumbnails
dnf5 -y install heif-pixbuf-loader libheif ffmpegthumbnailer fdk-aac libfdk-aac ffmpeg ffmpeg-libs libavcodec

# Category: Multimedia Infrastructure & Cameras
dnf5 -y install libcamera libcamera-gstreamer libcamera-ipa libcamera-tools pipewire-libs-extra pipewire-plugin-libcamera

# Category: Filesystem & Archive Tools
dnf5 -y install zstd fuse squashfs-tools symlinks

# Category: System Libraries & Low-Level Tools
dnf5 -y install nvtop apr apr-util openssl grub2-tools-extra

# Category: Virtualization
dnf5 -y install libvirt libvirt-daemon-config-network qemu-kvm virt-manager virt-viewer

if [[ "$EDITION" == *"virtualbox"* ]]; then
    dnf5 -y install virtualbox-guest-additions 
fi

# 32 bit version of libraries, needed by some proton runners
dnf5 -y install glibc.i686 libgcc.i686 mesa-dri-drivers.i686 mesa-vulkan-drivers.i686 mesa-libGL.i686 alsa-lib.i686

# Gamescope, commonly used for games and proton
dnf5 -y install gamescope

# Umu launcher, enables proton without requiring Steam
# Nobara isn't released for Fedora 45. This hopefully won't be an issue for this single package.
#dnf5 -y install nobara-gpg-keys --nogpgcheck \
#    --repofrompath="nobara-temp,https://mirrors.nobaraproject.org/rolling/baseos" \
#    --setopt="nobara-temp.mirrorlist=https://mirrors.nobaraproject.org/rolling/baseos" \
#    --enablerepo="nobara-temp"
#dnf5 -y install umu-launcher \
#    --repofrompath="nobara-temp,https://mirrors.nobaraproject.org/rolling/baseos" \
#    --setopt="nobara-temp.mirrorlist=https://mirrors.nobaraproject.org/rolling/baseos" \
#    --enablerepo="nobara-temp" \
#    --setopt="nobara-temp.gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-nobara-baseos-pubkey-44" \
#    --best
#dnf5 -y remove nobara-gpg-keys
git clone --depth=1 --recurse-submodules https://github.com/Open-Wine-Components/umu-launcher
cd umu-launcher
./configure.sh --prefix=/usr/local
make
make install
cd ..
rm -rf umu-launcher

dnf5 -y install winetricks

# Add Flathub to the image for eventual application
mkdir -p /etc/flatpak/remotes.d/

# Add flathub repo
curl --retry 3 -Lo /etc/flatpak/remotes.d/flathub.flatpakrepo https://dl.flathub.org/repo/flathub.flatpakrepo