#!/bin/bash

set -ouex pipefail


# RPMFusion
dnf5 install -y \
	https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
	https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm


# Base
dnf5 install -y \
	btrfsmaintenance \
	bubblewrap \
	cockpit \
	cockpit-machines \
	distrobox \
	ffmpegthumbnailer \
	firewall-config \
	fish \
	freerdp \
	gnome-shell-extension-appindicator \
	gnome-shell-extension-blur-my-shell \
	gnome-shell-extension-caffeine \
	gnome-shell-extension-gsconnect \
	gnome-tweaks \
	htop \
	just \
	langpacks-en_GB \
	libvirt \
	libvirt-nss \
	lshw \
	mutter-devel \
	nextcloud-client \
	nvtop \
	openrgb \
	python3-ramalama \
	rclone \
	restic \
	ripgrep \
	rocm-smi \
	smartmontools \
	socat \
	steam-devices \
	tailscale \
	vdpauinfo \
	virt-manager \
	virt-viewer \
	waypipe \
	wireguard-tools \
	zsh \
	--exclude cockpit-packagekit


# Media
dnf5 swap -y ffmpeg-free ffmpeg --allowerasing
dnf5 group install -y multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin
dnf5 install -y rpmfusion-free-release-tainted
dnf5 install -y libdvdcss


# Cleanup unused stuff
dnf5 remove -y \
	gnome-software \
	gnome-software-rpm-ostree \
	firefox \
	firefox-langpacks \
	PackageKit


# Add Flathub by default
mkdir -p /etc/flatpak/remotes.d
curl --retry 3 -o /etc/flatpak/remotes.d/flathub.flatpakrepo "https://dl.flathub.org/repo/flathub.flatpakrepo"


# Docker
curl https://download.docker.com/linux/fedora/docker-ce.repo | tee > /etc/yum.repos.d/docker-ce.repo

dnf5 install -y \
	containerd.io \
	docker-buildx-plugin \
	docker-ce \
	docker-ce-cli \
	docker-compose-plugin


# VSCode
rpm --import https://packages.microsoft.com/keys/microsoft.asc
echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\nautorefresh=1\ntype=rpm-md\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | tee /etc/yum.repos.d/vscode.repo > /dev/null

dnf5 install -y code


# Brew
dnf -y --setopt=install_weak_deps=False install gcc
dnf5 install -y procps-ng curl file


# Services
systemctl mask flatpak-add-fedora-repos.service

systemctl enable btrfs-balance.timer
systemctl enable btrfs-scrub.timer
systemctl enable cockpit.socket
systemctl enable docker.service
systemctl enable update-flatpaks.timer
systemctl enable libvirtd.service
systemctl enable rpm-ostreed-automatic.timer
sed -i 's/none/stage/g' /etc/rpm-ostreed.conf


# Cleanup
dnf5 clean all
