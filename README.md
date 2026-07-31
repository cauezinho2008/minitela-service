# minitela-service

Sets up a systemd service to run [open-minitela-R15M](https://github.com/rpelicia/open-minitela-R15M) automatically on **login** and **wake from sleep** on Positivo R15M, C15M, and I15M notebooks.

## Installation

```bash
curl -fsSL https://raw.githubusercontent.com/cauezinho2008/minitela-service/main/install.sh | bash
```

### What the script does

1. Installs `python3-serial` (if needed)
2. Downloads `minitela.py` from the upstream repo to `~/.local/bin/`
3. Creates a **udev rule** (`/etc/udev/rules.d/99-minitela.rules`) for device access without `sudo`
4. Creates and enables a **login service**: runs the script on graphical session start
5. Creates and enables a **resume service**: runs the script after suspend/hibernate

## Manual usage

```bash
# Turn off the mini screen
minitela.py 0

# Max brightness with custom text
minitela.py 100 "Hello world"

# Min brightness with continuous battery monitoring
nohup bash -c 'while true; do minitela.py 1; sleep 5; done' > /dev/null 2>&1 &
```

## Check service status

```bash
# Login
systemctl --user status minitela.service

# Resume
sudo systemctl status minitela-resume.service
```

## Uninstall

```bash
sudo systemctl disable --now minitela-resume.service
sudo rm /etc/systemd/system/minitela-resume.service
systemctl --user disable --now minitela.service
rm ~/.config/systemd/user/minitela.service
sudo rm /etc/udev/rules.d/99-minitela.rules
sudo udevadm control --reload-rules
rm ~/.local/bin/minitela.py
```

## License

MIT
