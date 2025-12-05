#!/bin/bash

usage() { echo "Usage $0 -u <username> -t <huggingface_token>" 1>&2; exit 0; }

while getopts "u:t:h" arg; do
  case "${arg}" in
    u)
      uname="${OPTARG}"
      ;;
    t)
      token="${OPTARG}"
      ;;
    h)
      usage
      ;;
    ?)
      usage
      ;;
  esac
done
if [[ "${uname}" == "" || "${token}" == "" ]]; then
  usage
fi

echo 'Installing prerequisites for Enterprise Inference'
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

set -e

echo 'Setting up SSH...'
cd /home/${uname}
su "${uname}" -c "mkdir .ssh"
cd .ssh
su "${uname}" -c "ssh-keygen -t rsa -b 4096 -f ~user/.ssh/id_rsa -N '' -q"
su "${uname}" -c "cat id_rsa.pub >> authorized_keys"
su "${uname}" -c "ssh-keyscan -H localhost >> ~user/.ssh/known_hosts"
su "${uname}" -c "ssh-keyscan -H 127.0.0.1 >> ~user/.ssh/known_hosts"

echo 'Adding hostname (api.example.com) to hosts file...'
echo '' >> /etc/hosts && echo '127.0.0.1 api.example.com' >> /etc/hosts

echo 'Creating certificate...'
cd /home/${uname}
su "${uname}" -c "mkdir -p certs"
cd certs
su "${uname}" -c "openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes -subj '/CN=api.example.com'"

echo 'Install Enterprise Inference Stack...'
cd ../Enterprise-Inference/core
export HUGGINGFACE_TOKEN=${token}
#su "${uname}" -c "echo -e \"1\nyes\" | bash ./inference-stack-deploy.sh --models '1,5' --cpu-or-gpu 'gaudi3' --hugging-face-token $HUGGINGFACE_TOKEN"

