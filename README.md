# AIC8800 Wi-Fi Fix

This folder contains a standalone installer for the AIC8800 USB Wi-Fi driver on Ubuntu.

## What it does

The script:

- installs required build tools and kernel headers
- queries the latest `radxa-pkg/aic8800` release from GitHub
- downloads `aic8800-firmware` and `aic8800-usb-dkms`
- installs the packages with `apt`
- loads the AIC8800 USB Wi-Fi kernel modules
- prints current Wi-Fi device status

## Usage

Run:

```bash
sudo ./install-aic8800-wifi.sh
```

If the adapter does not appear immediately after installation, unplug and replug the USB adapter or reboot once.

## Notes

- Downloaded `.deb` files are stored in `./downloads/`
- The script is intended for AIC8800 USB adapters
- Internet access is required during installation
