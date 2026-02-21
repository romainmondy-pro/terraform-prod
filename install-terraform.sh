#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}===================================="
echo -e "${RED} Installation de terraform${NC}"
echo -e "${RED}====================================${NC}"

apt install wget -y
wget -O - https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | tee /etc/apt/sources.list.d/hashicorp.list
apt update -y
apt install terraform -y

echo -e "${GREEN}✓ Terraform installé${NC}"

echo -e "${RED}===================================="
echo -e "${RED}  Création utilisateur terraform${NC}"
echo -e "${RED}====================================${NC}"

pveum user add terraform@pve
pveum role add Terraform -privs "Realm.AllocateUser, VM.PowerMgmt, Sys.Console, Sys.Audit, Sys.AccessNetwork, VM.Config.Cloudinit, VM.Replicate, Pool.Allocate, SDN.Audit, Realm.Allocate, SDN.Use, Mapping.Modify, VM.Config.Memory, VM.GuestAgent.FileSystemMgmt, VM.Allocate, SDN.Allocate, VM.Console, VM.Clone, VM.Backup, Datastore.AllocateTemplate, VM.Snapshot, VM.Config.Network, Sys.Incoming, Sys.Modify, VM.Snapshot.Rollback, VM.Config.Disk, Datastore.Allocate, VM.Config.CPU, VM.Config.CDROM, Group.Allocate, Datastore.Audit, VM.Migrate, VM.GuestAgent.FileWrite, Mapping.Use, Datastore.AllocateSpace, Sys.Syslog, VM.Config.Options, Pool.Audit, User.Modify, VM.Config.HWType, VM.Audit, Sys.PowerMgmt, VM.GuestAgent.Audit, Mapping.Audit, VM.GuestAgent.FileRead, Permissions.Modify"
pveum aclmod / -user terraform@pve -role Terraform

echo -e "${GREEN}✓ Utilisateur et rôle créés${NC}"

echo -e "${RED}===================================="
echo -e "${RED}  Création du token${NC}"
echo -e "${RED}====================================${NC}"

pveum user token add terraform@pve provider --privsep=0 > ./terraform-token.txt

echo -e "${GREEN}✓ Token sauvegardé dans ./terraform-token.txt${NC}"

echo -e "${RED}===================================="
echo -e "${RED}  Configuration terraform.tfvars${NC}"
echo -e "${RED}====================================${NC}"

touch terraform.tfvars

echo "Utilisateur SSH Proxmox :"
read user
echo "user = \"$user\"" >> terraform.tfvars

echo "Mot de passe SSH :"
read -s password
echo ""
echo "password = \"$password\"" >> terraform.tfvars

echo "IP du serveur Proxmox :"
read ip
echo "proxmox_source = \"https://$ip:8006\"" >> terraform.tfvars

token=$(grep -oE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' ./terraform-token.txt)
echo "token = \"terraform@pve!provider=$token\"" >> terraform.tfvars

echo -e "${GREEN}✓ terraform.tfvars généré${NC}"

echo -e "${GREEN}===================================="
echo -e "${GREEN}  Installation terminée !${NC}"
echo -e "${GREEN}  Token sauvegardé dans ./terraform-token.txt${NC}"
echo -e "${GREEN}  terraform.tfvars prêt à l'emploi${NC}"
echo -e "${GREEN}====================================${NC}"