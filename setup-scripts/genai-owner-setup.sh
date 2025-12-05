#!/bin/bash

set -e

echo 'Installing user prerequisites for Enterprise Inference'

currdir=`pwd`

echo 'Setting up SSH...'
cd ~
mkdir .ssh
cd .ssh
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N '' -q
cat id_rsa.pub >> authorized_keys
ssh-keyscan -H localhost >> ~/.ssh/known_hosts
ssh-keyscan -H 127.0.0.1 >> ~/.ssh/known_hosts

echo 'Creating certificate...'
cd ~
mkdir -p certs
cd certs
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes -subj '/CN=api.example.com'

cd "${currdir}"

echo 'Prerequisite installation is complete. inference-stack-deploy.sh can now be used to deploy the inference cluster'
