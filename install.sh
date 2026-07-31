#!/usr/bin/env bash
set -euo pipefail

REPO="https://github.com/rpelicia/open-minitela-R15M"
SCRIPT="minitela.py"
INSTALL_DIR="${HOME}/.local/bin"
UDEV_RULE="99-minitela.rules"
SERVICE_USER="minitela.service"
SERVICE_SYSTEM="minitela-resume.service"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

ok()  { echo -e "  ${GREEN}✓${NC} $1"; }
err() { echo -e "  ${RED}✗${NC} $1"; exit 1; }

echo "========================================"
echo "  Minitela Auto-Service Installer (R15M / C15M / I15M)"
echo "========================================"
echo

# --- deps ---
echo "[1/6] Checking dependencies..."

command -v python3       >/dev/null || err "python3 not found"
command -v curl          >/dev/null || err "curl not found"
command -v sudo          >/dev/null || err "sudo not found"

python3 -c "import serial" 2>/dev/null || {
    echo "  → Installing python3-serial..."
    pip3 install --user pyserial 2>/dev/null ||
        sudo apt install -y python3-serial 2>/dev/null ||
        err "failed to install pyserial — install it manually: pip3 install pyserial"
}
ok "All dependencies satisfied"

# --- download script ---
echo "[2/6] Downloading ${SCRIPT}..."
mkdir -p "${INSTALL_DIR}"
curl -fsSL "${REPO}/raw/main/${SCRIPT}" -o "${INSTALL_DIR}/${SCRIPT}"
chmod +x "${INSTALL_DIR}/${SCRIPT}"
ok "Installed to ${INSTALL_DIR}/${SCRIPT}"

# --- udev rule ---
echo "[3/6] Installing udev rule..."
sudo tee /etc/udev/rules.d/${UDEV_RULE} >/dev/null <<'UDEV'
SUBSYSTEM=="tty", ATTRS{idVendor}=="0324", ATTRS{idProduct}=="0324", MODE="0666"
UDEV
sudo udevadm control --reload-rules
sudo udevadm trigger
ok "Device permissions configured"

# --- user service (login) ---
echo "[4/6] Creating login service..."
mkdir -p "${HOME}/.config/systemd/user"

cat > "${HOME}/.config/systemd/user/${SERVICE_USER}" <<EOF
[Unit]
Description=Run minitela.py on login
After=graphical-session.target

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 ${INSTALL_DIR}/${SCRIPT} 0
RemainAfterExit=yes

[Install]
WantedBy=graphical-session.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now "${SERVICE_USER}" || {
    ok "Login service created (will run on next login)"
}
ok "Login service enabled"

# --- system service (resume) ---
echo "[5/6] Creating resume service..."
sudo tee "/etc/systemd/system/${SERVICE_SYSTEM}" >/dev/null <<EOF
[Unit]
Description=Run minitela.py after resume
After=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 ${INSTALL_DIR}/${SCRIPT} 0
User=${USER}

[Install]
WantedBy=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable "${SERVICE_SYSTEM}"
ok "Resume service enabled"

# --- done ---
echo "[6/6] Done!"
echo
echo -e "  ${GREEN}✔ Instalação concluída!${NC}"
echo
echo "  O script roda automaticamente:"
echo "    • Ao fazer login (systemd user service)"
echo "    • Ao acordar da suspensão (systemd system service)"
echo
echo "  Use 'minitela.py <brilho> [texto]' para testar manualmente."
