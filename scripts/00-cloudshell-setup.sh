#!/usr/bin/env bash
# Run once in AWS CloudShell (Terraform, kubectl, Helm are not preinstalled). Installs into ~/bin (persistent).
set -euo pipefail
mkdir -p ~/bin && cd /tmp
TFV=1.9.8
curl -fsSLO https://releases.hashicorp.com/terraform/${TFV}/terraform_${TFV}_linux_amd64.zip
unzip -oq terraform_${TFV}_linux_amd64.zip -d ~/bin
curl -fsSL -o ~/bin/kubectl "https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ~/bin/kubectl
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | HELM_INSTALL_DIR=$HOME/bin USE_SUDO=false bash
grep -q 'HOME/bin' ~/.bashrc || echo 'export PATH=$HOME/bin:$PATH' >> ~/.bashrc
export PATH=$HOME/bin:$PATH
terraform version | head -1; kubectl version --client | head -1; helm version --short
