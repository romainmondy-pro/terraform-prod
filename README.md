#  Déploiement VM Proxmox avec Terraform

Déploiement automatisé de machines virtuelles sur Proxmox via Terraform et cloud-init.

---

## 📁 Structure du projet

```
.
├── main.tf               # Provider Proxmox
├── variables.tf          # Variables du provider
├── terraform.tfvars      # Valeurs sensibles (ne pas commit !)
├── install-terraform.sh  # script bash pour l'installation de terraform
└── modules/
    ├── debian/
    │   ├── main.tf           # Ressources VM + cloud-init
    │   └── variables.tf      # Variables du module
    └── cloud-init/
        ├── default.yaml      # Cloud-config par défaut
        └── srv-web.yaml      # Cloud-config serveur web (nginx + docker)
```

---

## ⚙️ Prérequis

- Un serveur **Proxmox** accessible
- Un **template VM** Debian existant sur Proxmox (pour le clone)
- Un datastore `terraform` configuré sur Proxmox pour les snippets cloud-init

---

## 🛠️ Installation — Script automatique

Avant tout, lance le script de préparation **directement sur ton serveur Proxmox en root**. Il installe Terraform, crée l'utilisateur dédié, le rôle avec les permissions et génère le token API.

```bash
bash install-terraform.sh
```

### Ce que fait le script

**1. Installation de Terraform** via le dépôt officiel HashiCorp.

**2. Création de l'utilisateur** `terraform@pve` dédié sur Proxmox.

**3. Création du rôle** `Terraform` avec toutes les permissions nécessaires :

| Permission | Utilité |
|---|---|
| `VM.Allocate`, `VM.Clone` | Créer et cloner des VMs |
| `VM.Config.*` | Configurer CPU, RAM, disque, réseau, cloud-init |
| `VM.PowerMgmt` | Démarrer / arrêter les VMs |
| `Datastore.Allocate`, `Datastore.AllocateSpace` | Gérer les disques et snippets |
| `VM.GuestAgent.*` | Interagir avec le guest agent |
| `SDN.*` | Gérer le réseau SDN |
| `Sys.Modify`, `Sys.Audit` | Accès système Proxmox |

**4. Génération du token API** sauvegardé dans `./terraform-token.txt`.

**5. Génération automatique du fichier `terraform.tfvars`** — le script demande interactivement l'utilisateur SSH, le mot de passe et l'IP de Proxmox, puis génère le fichier complet prêt à l'emploi.

> ⚠️ Le fichier `terraform.tfvars` contient des données sensibles, ne le commit jamais ! Ajoute-le dans ton `.gitignore`.

### Récupérer le token après le script

```bash
cat ./terraform-token.txt
```

Le token aura ce format :
```
terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```
---

## 🔧 Configuration

### Le fichier `terraform.tfvars` (généré automatiquement par le script)

```hcl
user           = "root"
password       = "ton_mot_de_passe_ssh"
token          = "user@pam!token_id=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
proxmox_source = "https://192.168.1.x:8006"
```

> ⚠️ Ne jamais commit ce fichier ! Ajoute `terraform.tfvars` dans ton `.gitignore`

---

## 📋 Variables

### Variables racine (provider) — toutes **obligatoires**

| Variable | Type | Description |
|---|---|---|
| `user` | string | Utilisateur SSH Proxmox (ex: `root`) |
| `password` | string | Mot de passe SSH Proxmox |
| `token` | string | API token Proxmox |
| `proxmox_source` | string | URL de l'API Proxmox (ex: `https://192.168.1.x:8006`) |

---

### Variables du module VM

| Variable | Type | Défaut | Obligatoire | Description |
|---|---|---|---|---|
| `node` | string | — | ✅ Oui | Nom du nœud Proxmox (ex: `pve`) |
| `idclone` | number | — | ✅ Oui | ID du template VM à cloner |
| `name_vm` | string | `debian` | Non | Nom de la VM |
| `memory_vm` | number | `512` | Non | RAM en MB |
| `cpucores_vm` | number | `1` | Non | Nombre de cœurs CPU |
| `diskinterface_vm` | string | `scsi0` | Non | Interface disque |
| `disksize_vm` | number | `20` | Non | Taille du disque en GB |
| `networkbridge_vm` | string | `vmbr0` | Non | Bridge réseau Proxmox |
| `ip_vm` | string | `dhcp` | Non | IP de la VM (ex: `192.168.1.50/24`) |
| `gateway_vm` | string | `""` | Non | Passerelle (obligatoire si IP fixe) |
| `type_vm` | string | `default` | Non | Nom du fichier cloud-init (sans `.yaml`) |

---

---

##  Lancer le déploiement

```bash
# 1. Initialiser Terraform (racine)
terraform init

# 2. Vérifier le plan
terraform plan

# 3. Appliquer
terraform apply
```

Pour détruire la VM :
```bash
terraform destroy
```

---

## 🐳 Cloud-init — Type VM

Si `type_vm = "srv-web"`, le fichier `cloud-init/srv-web.yaml` est utilisé.  
Il installe automatiquement Docker, clone ton dépôt Git et lance un conteneur nginx avec ta page web.

| type_vm | Description | Services déployés |
|---|---|---|
| `default` | VM basique sans Docker | Aucun service applicatif |
| `srv-web` | Serveur web | Conteneur nginx via Docker |
| `super` | Supervision | Grafana + Prometheus via Docker Compose |
---

## 💡 Exemple d'appel du module

```hcl
module "vm_web" {
  source = "./modules/vm"

  node     = "pve"
  idclone  = 100
  name_vm  = "serveur-web"
  memory_vm    = 1024
  cpucores_vm  = 2
  ip_vm        = "192.168.1.50/24"
  gateway_vm   = "192.168.1.1"
  type_vm      = "web"
}
```

---

## ⚠️ Points d'attention

- Le datastore `terraform` doit exister sur Proxmox et accepter les **snippets**
- L'agent SSH doit être actif (`ssh-agent`) pour que Terraform puisse se connecter
- Si tu utilises une IP fixe, `gateway_vm` est **obligatoire**
- Le template cloné doit avoir **cloud-init** installé (`apt install cloud-init cloud-initramfs-growroot`)
- Le **qemu-guest-agent** est optionnel (utile pour voir l'IP dans Proxmox, mais pas requis par Terraform)