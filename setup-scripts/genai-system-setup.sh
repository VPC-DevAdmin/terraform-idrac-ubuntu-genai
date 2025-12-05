#!/bin/bash

usage() { echo "Usage $0 -u <Enterprise Inference owner username>" 1>&2; exit 0; }

while getopts "u:h" arg; do
  case "${arg}" in
    u)
      uname="${OPTARG}"
      ;;
    h)
      usage
      ;;
    ?)
      usage
      ;;
  esac
done
if [[ "${uname}" == "" ]]; then
  usage
fi

echo 'Installing system prerequisites for Enterprise Inference'
echo 'Installing needed packages...'
apt-get update

echo 'Install git'
apt-get install -y git

echo 'Cloning Enterprise Inference...'
cd /home/${uname}
su "${uname}" -c "git clone --depth 1 --branch dell-deploy https://github.com/VPC-Repo/Enterprise-Inference.git"

echo 'Installing gaudi3 firmware...'
cd /home/${uname}/Enterprise-Inference/core
chmod u+x scripts/firmware-update.sh
scripts/firmware-update.sh 1.22.1 --force

# need special option for kernel version 6.8
kernel=`uname -r`
if [[ "${kernel}" == 6.8.* ]]; then
  echo "Adding IOMMU to /etc/default/grub for kernel ${kernel}..."
  echo "" >> /etc/default/grub
  echo "# Gaudi3 requires this option for kernel version 6.8" >> /etc/default/grub
  echo 'GRUB_CMDLINE_LINUX_DEFAULT="iommu=pt intel_iommu=on"' >> /etc/default/grub
fi

echo 'Adding hostname (api.example.com) to hosts file...'
echo '' >> /etc/hosts && echo '127.0.0.1 api.example.com' >> /etc/hosts

echo 'Setup complete. System restart is required'
