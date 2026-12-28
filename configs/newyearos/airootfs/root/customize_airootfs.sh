#!/usr/bin/env bash
#
# NewYear OS — customize_airootfs.sh
# Runs inside the pacstrap chroot during ISO build (after packages install).
# Configures the live/install environment: hostname, locale, timezone,
# default user + KDE autologin, AMD RX 580 GPU tuning, and a first-boot
# welcome script.
#
set -euo pipefail

log() { printf '\033[1;34m[NewYear OS]\033[0m %s\n' "$*"; }

log "Configuring NewYear OS live environment..."

# ------------------------------------------------------------------
# 1. Identity & locale
# ------------------------------------------------------------------
echo "newyearos" >/etc/hostname

# Russian + English locales (user is in Krasnodar Krai, RU)
sed -i 's/^# *\(en_US.UTF-8\)/\1/' /etc/locale.gen 2>/dev/null || true
sed -i 's/^# *\(ru_RU.UTF-8\)/\1/' /etc/locale.gen 2>/dev/null || true
locale-gen

# Persist locale preference
{
  echo "LANG=ru_RU.UTF-8"
  echo "LC_ALL=ru_RU.UTF-8"
} >/etc/locale.conf

# ------------------------------------------------------------------
# 2. Timezone (Krasnodar Krai -> Europe/Moscow)
# ------------------------------------------------------------------
if [ -e /usr/share/zoneinfo/Europe/Moscow ]; then
  ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
  echo "Europe/Moscow" >/etc/timezone
fi

# ------------------------------------------------------------------
# 2b. Pacman mirrors — Russian mirrors first (Krasnodar Krai / South Russia),
#     official Arch mirrors as fallback. The build chroot used reliable
#     mirrors (see the profile overlay); we switch the installed system to
#     the user's regional mirrors for faster updates.
# ------------------------------------------------------------------
mkdir -p /etc/pacman.d
cat >/etc/pacman.d/mirrorlist <<'EOF'
# NewYear OS — user mirror list (Russian mirrors first)
Server = https://mirror.yandex.ru/mirrors/archlinux/$repo/os/$arch
Server = https://mirror.fedorina.com/archlinux/$repo/os/$arch
Server = https://mirror.pnl.ru/archlinux/$repo/os/$arch
Server = https://geo.dl.archlinux.org/$repo/os/$arch
Server = https://archlinux.org/mirrors/$repo/os/$arch
EOF

# ------------------------------------------------------------------
# 3. Default user + KDE autologin (root stays passwordless for live ISO)
# ------------------------------------------------------------------
if ! id "newyear" >/dev/null 2>&1; then
  # Only 'wheel' is guaranteed to exist in base; add extra groups if present
  extra_groups=""
  for g in audio video input; do
    if getent group "${g}" >/dev/null 2>&1; then
      extra_groups="${extra_groups:+$extra_groups,}$g"
    fi
  done
  useradd -m -s /bin/bash -G "wheel${extra_groups:+,$extra_groups}" newyear
  # No password on the live user (live ISO, no persistent secrets)
  passwd -d newyear >/dev/null
fi

# ------------------------------------------------------------------
# 4. SDDM autologin to KDE Plasma for the "newyear" user
# ------------------------------------------------------------------
mkdir -p /etc/sddm
if [ -e /usr/lib/systemd/system/sddm.service ]; then
  systemctl enable sddm.service >/dev/null 2>&1 || true
fi
cat >/etc/sddm/sddm.conf <<'EOF'
# NewYear OS — autologin to KDE Plasma on the live environment
[Autologin]
User = newyear
Session = kde

[XServer]
# Keep the default runlevel-friendly VT handling
EOF

# ------------------------------------------------------------------
# 5. Services
#    Disable systemd-networkd / resolved (they conflict with NetworkManager)
#    and enable the desktop-appropriate services.
# ------------------------------------------------------------------
for svc in systemd-networkd systemd-resolved; do
  systemctl disable "${svc}".service >/dev/null 2>&1 || true
  systemctl mask "${svc}".service >/dev/null 2>&1 || true
done

for svc in NetworkManager NetworkManager-wait-online systemd-timesyncd; do
  systemctl enable "${svc}".service >/dev/null 2>&1 || true
done
# Remove cloud-init / VM guest services we don't need on a real desktop
for svc in cloud-init-main vmtoolsd vboxservice hv_kvp_daemon hv_fcopy_daemon hv_vss_daemon; do
  systemctl disable "${svc}".service >/dev/null 2>&1 || true
  systemctl mask "${svc}".service >/dev/null 2>&1 || true
done

# ------------------------------------------------------------------
# 6. AMD RX 580 (Polaris) tuning — amdgpu module + firmware
#    RX 580 is GCN4/Polaris: well-supported by amdgpu + Mesa RADV.
#    We preload the module and set a couple of power-management
#    knobs that help on older X99 rigs.
# ------------------------------------------------------------------
mkdir -p /etc/modules-load.d
cat >/etc/modules-load.d/newyearos-gpu.conf <<'EOF'
# Pre-load the AMD GPU kernel driver for the RX 580
amdgpu
EOF

cat >/etc/modprobe.d/newyearos-amdgpu.conf <<'EOF'
# NewYear OS — AMD RX 580 (Polaris) tuning.
# vblank_mode=2 enables Tear Free (freesync-friendly) where supported.
# adaptive_gm clocks stay automatic; no aggressive OOD here (stability first).
options amdgpu vblank_mode=2
EOF

# Ensure the AMD GPU firmware directory is present and firmware is found
mkdir -p /lib/firmware/amdgpu

# ------------------------------------------------------------------
# 7. Kernel command line defaults (applied on install, also live)
#    - intel_iommu=on : X99/Xeon exposes VT-d, useful for VFIO/gaming
#    - amdgpu.fastboot=1 : reduce boot latency for the GPU
# ------------------------------------------------------------------
if [ -e /etc/kernelopts ]; then
  grep -q 'intel_iommu=on' /etc/kernelopts || echo 'intel_iommu=on' >>/etc/kernelopts
else
  echo 'intel_iommu=on' >/etc/kernelopts
fi

# ------------------------------------------------------------------
# 8. First-boot welcome script (available to run manually; non-blocking)
# ------------------------------------------------------------------
cat >/root/newyearos-welcome.sh <<'WELCOME'
#!/usr/bin/env bash
# NewYear OS welcome / setup helper. Run manually from a terminal.
set -euo pipefail

echo "=============================================================="
echo "  Welcome to NewYear OS 🎆"
echo "  KDE Plasma + Gaming / Work — AMD RX 580 ready"
echo "=============================================================="
echo
echo "Quick tips:"
echo "  • LIVE session — changes are not saved unless you install to disk."
echo "  • Install to disk: open Konsole and run:  sudo archinstall"
echo "    Then follow the guided installer (mirror, layout, KDE)."
echo
echo "  • Gaming: Steam + Lutris + ProtonUp preinstalled."
echo "    Check your RX 580 driver with: glxinfo | grep -A2 renderer"
echo "    or: vulkaninfo --summary | grep GPU"
echo
echo "  • Work: Firefox, Thunderbird, LibreOffice, GIMP, OBS, Kdenlive."
echo "=============================================================="
WELCOME
chmod 755 /root/newyearos-welcome.sh

# (The /etc/motd banner is already provided by the profile overlay.)

# ------------------------------------------------------------------
# 9. KDE Plasma: set the default wallpaper + a sensible theme
# ------------------------------------------------------------------
if command -v kwriteconfig6 >/dev/null 2>&1; then
  # Breeze wallpaper, dark-ish accent to match the boot splash
  kwriteconfig6 --file kwinrc --group WindowManagement --key wallpaper "org.kde.image:/usr/share/wallpapers/Breeze/desktop-drop-sheet.jpg" 2>/dev/null || \
  kwriteconfig6 --file kwinrc --group WindowManagement --key wallpaper "Breeze" 2>/dev/null || true
fi

# ------------------------------------------------------------------
# 10. Install guide symlink convenience
# ------------------------------------------------------------------
ln -sf /usr/local/bin/Installation_guide /usr/local/bin/newyearos-install-guide 2>/dev/null || true

log "NewYear OS customize step complete."
