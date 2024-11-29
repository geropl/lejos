#!/bin/bash

# Expose the appropriate USB permissions file
mkdir -p /etc/udev/rules.d
touch /etc/udev/rules.d/70-lego.rules
# Add udev rules for LEGO USB devices
echo 'BUS=="usb", SYSFS{idVendor}=="03eb", GROUP="lego", MODE="0660"' | sudo tee -a /etc/udev/rules.d/70-lego.rules
echo 'BUS=="usb", SYSFS{idVendor}=="0694", GROUP="lego", MODE="0660"' | sudo tee -a /etc/udev/rules.d/70-lego.rules

# Make sure the udev rules are reloaded
sudo udevadm control --reload