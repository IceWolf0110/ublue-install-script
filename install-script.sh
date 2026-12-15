
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# Universal Blue - base-main Customizer
# ==========================================

IMAGE="ghcr.io/ublue-os/silverblue-main"
TAG="${1:-latest}"

UNSIGNED="ostree-unverified-registry:${IMAGE}:${TAG}"
SIGNED="ostree-image-signed:docker://${IMAGE}:${TAG}"

FEDORA_VERSION="$(rpm -E %fedora)"

# ==========================================
# System utilities and Vietnamese input
# ==========================================

UTILS=(
    ffmpeg
    fastfetch
    power-profiles-daemon

    pipewire-pulse
    pipewire-jack-audio-connection-kit

    network-manager-applet
    NetworkManager-wifi

    fcitx5
    fcitx5-unikey
    fcitx5-configtool
    fcitx5-gtk
    fcitx5-qt
    fcitx5-autostart
)

# ==========================================
# GNOME desktop and applications
# ==========================================

DESKTOP=(
    gnome-shell
    gnome-tweaks
    file-roller
    firefox
    unzip
    tar
    unrar
    p7zip
    nautilus
    flatpak
    gnome-software
    gnome-control-center
    gnome-system-monitor
    gnome-text-editor
    ptyxis
)

# ==========================================
# Helper functions
# ==========================================

pause() {
    echo
    read -rp "Press Enter to continue..."
}

header() {
    clear
    echo "=========================================="
    echo "       Universal Blue Customizer"
    echo "=========================================="
    echo "Image:   $IMAGE"
    echo "Tag:     $TAG"
    echo "Fedora:  $FEDORA_VERSION"
    echo "=========================================="
    echo
}

# Administrative authentication
admin() {
    pkexec "$@"
}

# ==========================================
# Option 1 - Rebase unsigned
# ==========================================

rebase_unsigned() {
    echo "Rebasing to unsigned image..."
    rpm-ostree rebase "$UNSIGNED"

    echo
    echo "Unsigned image staged successfully."
    echo "Reboot to apply."
}

# ==========================================
# Option 2 - Rebase signed
# ==========================================

rebase_signed() {
    echo "Rebasing to signed image..."
    rpm-ostree rebase "$SIGNED"

    echo
    echo "Signed image staged successfully."
    echo "Reboot to apply."
}

# ==========================================
# Option 3 - Install RPM Fusion
# ==========================================

install_rpmfusion() {
    echo "Installing RPM Fusion repositories..."
    echo "Fedora version: $FEDORA_VERSION"
    echo

    FREE_URL="https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm"
    NONFREE_URL="https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"

    rpm-ostree install "$FREE_URL" "$NONFREE_URL"

    echo
    echo "RPM Fusion repositories staged successfully."
    echo "Reboot to apply."
}

# ==========================================
# Option 4 - Enable Flathub
# ==========================================

enable_flathub() {
    echo "Enabling Flathub..."

    flatpak remote-add --if-not-exists flathub \
        https://flathub.org/repo/flathub.flatpakrepo

    echo
    echo "Flathub enabled successfully."
}

# ==========================================
# Option 5 - Install utilities
# ==========================================

install_utils() {
    echo "Installing system utilities..."
    echo

    rpm-ostree install "${UTILS[@]}"

    echo
    echo "Utilities staged successfully."
    echo "Reboot to apply."
}

# ==========================================
# Option 6 - Install GNOME
# ==========================================

install_desktop() {
    echo "Installing GNOME desktop applications..."
    echo

    rpm-ostree install "${DESKTOP[@]}"

    echo
    echo "GNOME packages staged successfully."
    echo "Reboot to apply."
}

# ==========================================
# Option 7 - Clean images
# ==========================================

clean_images() {
    echo "Cleaning rpm-ostree metadata..."
    rpm-ostree cleanup -m

    echo
    echo "Cleaning cached deployments..."
    rpm-ostree cleanup -p

    echo
    echo "Pruning unreferenced OSTree objects..."
    admin ostree prune --refs-only

    echo
    echo "Cleanup completed successfully."
}

# ==========================================
# Option 8 - System status
# ==========================================

system_status() {
    echo "===== Fedora Version ====="
    cat /etc/fedora-release

    echo
    echo "===== RPM-OSTree Status ====="
    rpm-ostree status

    echo
    echo "===== OSTree Repository ====="
    ostree admin status

    echo
    echo "===== Flatpak Remotes ====="
    flatpak remotes --show-details
}

# ==========================================
# Main menu
# ==========================================

while true; do
    header

    echo "1. Rebase to unsigned image"
    echo "2. Rebase to signed image"
    echo "3. Install RPM Fusion"
    echo "4. Enable Flathub"
    echo "5. Install utilities"
    echo "6. Install GNOME desktop"
    echo "7. Clean images and deployments"
    echo "8. Show system status"
    echo "0. Exit"

    echo
    read -rp "Select an option: " OPTION

    case "$OPTION" in
        1)
            rebase_unsigned
            pause
            ;;
        2)
            rebase_signed
            pause
            ;;
        3)
            install_rpmfusion
            pause
            ;;
        4)
            enable_flathub
            pause
            ;;
        5)
            install_utils
            pause
            ;;
        6)
            install_desktop
            pause
            ;;
        7)
            clean_images
            pause
            ;;
        8)
            system_status
            pause
            ;;
        0)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid option."
            pause
            ;;
    esac
done
