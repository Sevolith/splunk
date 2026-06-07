# Playbook Ansible - Infrastructure Splunk 9.0.3

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    SPLUNK 9.0.3 INFRASTRUCTURE                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐     │
│  │   Search     │    │    Master    │    │  Forwarder    │     │
│  │    Head      │    │   (Cluster)   │    │   (Light)     │     │
│  │  192.168.1.60│    │  192.168.1.10│    │  192.168.1.50│     │
│  └──────────────┘    └──────────────┘    └──────────────┘     │
│           ▲                  ▲                  ▲                │
│           │                  │                  │                │
│           ▼                  ▼                  ▼                │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                    INDEXER CLUSTER                        │  │
│  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ...     │  │
│  │  │ Indexer │ │ Indexer │ │ Indexer │ │ Indexer │         │  │
│  │  │   1     │ │   2     │ │   3     │ │   4     │         │  │
│  │  └─────────┘ └─────────┘ └─────────┘ └─────────┘         │  │
│  │  192.168.1.21 192.168.1.22 192.168.1.23 192.168.1.24 ...    │  │
│  │                                                        (20) │  │
│  └─────────────────────────────────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘

Capacité: >1To de ndjson par jour
Version: Splunk 9.0.3 (Build 428847829776)
```

## Pré-requis

### Système d'exploitation compatible
- RedHat 7, 8, 9
- CentOS 7, 8
- Ubuntu 20.04, 22.04
- Debian 10, 11

### Ressources minimales par type de serveur

| Type | CPU Min | RAM Min | Disque Min | Recommandé |
|------|---------|---------|------------|------------|
| **Master** | 4 vCPU | 8 Go | 100 Go | 8 vCPU, 16 Go, 200 Go |
| **Indexer** | 8 vCPU | 16 Go | 500 Go | 16 vCPU, 32 Go, 1 To |
| **Forwarder** | 2 vCPU | 2 Go | 50 Go | 4 vCPU, 8 Go, 100 Go |
| **Search Head** | 4 vCPU | 8 Go | 100 Go | 8 vCPU, 16 Go, 200 Go |

> **Note**: Pour >1To/jour, chaque indexer doit pouvoir gérer 50-100 Go/jour. Avec 20 indexers, vous avez une capacité de 1-2 To/jour.

## Structure du projet

```
splunk_ansible/
├── ansible.cfg                 # Configuration Ansible
├── inventory.ini               # Inventaire des serveurs
├── site.yml                    # Playbook principal
├── group_vars/
│   ├── all.yml                 # Variables globales
│   ├── splunk_master.yml      # Variables Master
│   ├── splunk_indexers.yml    # Variables Indexers
│   ├── splunk_forwarders.yml  # Variables Forwarders
│   └── splunk_search_heads.yml # Variables Search Heads
└── roles/
    ├── common/                 # Tâches communes
    │   ├── tasks/
    │   ├── templates/
    │   └── handlers/
    ├── splunk_master/          # Rôle Master
    │   ├── tasks/
    │   ├── templates/
    │   └── handlers/
    ├── splunk_indexer/         # Rôle Indexer
    │   ├── tasks/
    │   ├── templates/
    │   └── handlers/
    ├── splunk_forwarder/       # Rôle Forwarder
    │   ├── tasks/
    │   ├── templates/
    │   └── handlers/
    └── splunk_search_head/     # Rôle Search Head
        ├── tasks/
        ├── templates/
        └── handlers/
```

## Installation

### 1. Préparer l'environnement

```bash
# Installer Ansible (version 2.9+ recommandée)
pip install ansible

# Cloner ou copier ce projet
cd splunk_ansible

# Modifier l'inventaire selon votre infrastructure
nano inventory.ini
```

### 2. Préparer les packages Splunk

Le playbook est configuré pour utiliser **des packages locaux** (sans téléchargement internet).

#### Option A: Utiliser des packages locaux (recommandé)

Placez vos packages dans le répertoire `splunk_ansible/packages/`:

```bash
# Structure requise:
splunk_ansible/packages/
├── splunk-9.0.3-428847829776-linux-2.6-x86_64.tgz      # Pour Master, Indexers, Search Head
└── splunkforwarder-9.0.3-428847829776-linux-2.6-x86_64.tgz  # Pour Forwarder
```

> **Note**: Ces fichiers doivent être obtenus depuis une source interne ou manuellement téléchargés.

#### Option B: Utiliser le téléchargement automatique

Si vous avez accès à internet, modifiez les variables:

```yaml
# Dans group_vars/all.yml
splunk_use_local_package: false

# Dans group_vars/splunk_forwarders.yml  
splunk_forwarder_use_local_package: false
```

### 3. Configurer les variables

Éditez les fichiers dans `group_vars/` pour adapter la configuration:

- **Mot de passe admin**: Modifiez dans `all.yml` ou utilisez Ansible Vault
- **IP des serveurs**: Adaptez dans `inventory.ini`
- **Configuration du cluster**: Vérifiez dans `splunk_master.yml` et `splunk_indexers.yml`

### 3. Configurer SSH

```bash
# Créer une clé SSH pour Ansible
ssh-keygen -t ed25519 -f ~/.ssh/ansible_key

# Copier la clé sur tous les serveurs
ansible all -i inventory.ini -m authorized_key \
  -a "user=ansible key='{{ lookup('file', '~/.ssh/ansible_key.pub') }}'"
```

### 4. Exécuter le playbook

```bash
# Déploiement complet
ansible-playbook -i inventory.ini site.yml

# Déploiement par composant
ansible-playbook -i inventory.ini site.yml --tags "master"
ansible-playbook -i inventory.ini site.yml --tags "indexers"
ansible-playbook -i inventory.ini site.yml --tags "forwarder"
ansible-playbook -i inventory.ini site.yml --tags "search_head"
```

## Vérification de compatibilité

Le playbook inclut des vérifications automatiques:

1. **Compatibilité OS**: Vérifie que le système d'exploitation est supporté par Splunk 9.0.3
2. **Ressources système**: Vérifie CPU, RAM et disque minimum
3. **Connectivité réseau**: Teste la connexion entre les composants
4. **Version Splunk**: Utilise la version 9.0.3 vérifiée

### Vérification manuelle

```bash
# Vérifier la version Splunk installées
ansible all -i inventory.ini -a "{{ splunk_home }}/bin/splunk version"

# Vérifier l'état du cluster
ansible splunk_master -i inventory.ini -a "{{ splunk_home }}/bin/splunk show cluster-bundle-status -auth admin:{{ splunk_admin_password }}"

# Tester une recherche
ansible splunk_search_heads -i inventory.ini -a "{{ splunk_home }}/bin/splunk search 'index={{ splunk_main_index }} | head 5' -auth admin:{{ splunk_admin_password }}"
```

## Configuration spécifique

### Mode d'injection des données

Le forwarder supporte **deux modes** pour injecter vos données ndjson :

#### 📁 **Mode MONITOR** (surveillance de fichiers)
- Surveillance en temps réel des fichiers dans un répertoire
- Idéal pour les fichiers qui sont écrits progressivement
- Configuration dans `group_vars/splunk_forwarders.yml`:
  ```yaml
  splunk_forwarder_input_mode: "monitor"
  ```

#### 🚀 **Mode BATCH + HEC** (recommandé pour >1To/jour)
- Lecture de fichiers en lots (batch) et envoi via HTTP Event Collector
- **Optimisé pour les gros volumes** de données ndjson
- Moins de connexions simultanées
- Meilleure gestion de la mémoire
- Configuration dans `group_vars/splunk_forwarders.yml`:
  ```yaml
  splunk_forwarder_input_mode: "batch"
  ```

### Pour ndjson (>1To/jour)

Le playbook est optimisé pour:
- **Buffer sizes augmentés**: 10 Mo par défaut
- **Parallel indexing**: 8 pipelines par indexer
- **Threads optimisés**: 32 threads Splunk, 16 threads pipeline
- **Compression activée**: Réduction de la bande passante
- **Taille des index**: 1 To maximum pour l'index principal
- **Rétention**: 30 jours hot, 60 jours warm, 365 jours cold

### Configuration HEC (HTTP Event Collector)

Tous les indexers exposent HEC sur le port **8088** avec:
- SSL activé
- ACK activé (timeout: 300s)
- Token configuré dans les variables

### Load Balancing

Le forwarder utilise:
- **Round-robin** entre les indexers
- **2 groupes** de 10 indexeurs chacun
- **ACK** pour garantir la livraison
- **Compression** des données

### Configuration HEC avancée

Pour une architecture optimisée avec **>1To/jour**, vous pouvez configurer un **load balancer HEC dédié** :

```yaml
# Dans group_vars/splunk_forwarders.yml
splunk_forwarder_hec:
  enabled: true
  use_dedicated_hec_lb: true
  hec_load_balancer: "hec-loadbalancer.yourdomain.com"
  hec_port: 8088
  hec_token: "{{ vault_hec_token }}"
  hec_use_ssl: true
  hec_timeout: 300
```

Cela permet de:
- Centraliser la réception des données
- Répartir la charge entre les indexers
- Simplifier la configuration du forwarder
- Ajouter une couche de résilience

## Sécurité

### Recommandations

1. **Utiliser Ansible Vault** pour les mots de passe:
   ```bash
   ansible-vault create secrets.yml
   # Ajouter:
   vault_splunk_admin_password: "votre_mot_de_passe_securise"
   vault_cluster_secret: "votre_cle_secrete_cluster"
   vault_splunk_hec_token: "votre_token_hec"
   ```

2. **Configurer SSL**:
   - Les certificats doivent être placés dans `{{ splunk_home }}/etc/auth/splunkweb/`
   - Modifiez `splunk_ssl_cert` et `splunk_ssl_key` dans les variables

3. **Firewall**:
   - Port **8089**: Management (SSL)
   - Port **8000**: Web Interface (SSL)
   - Port **8088**: HEC (SSL)
   - Port **8080**: Réplication cluster

## Maintenance

### Redémarrer un composant

```bash
# Redémarrer tous les indexers
ansible splunk_indexers -i inventory.ini -a "systemctl restart splunk"

# Redémarrer le forwarder
ansible splunk_forwarders -i inventory.ini -a "systemctl restart splunkforwarder"
```

### Mettre à jour la configuration

```bash
# Recharger la configuration du cluster
ansible splunk_master -i inventory.ini -a "{{ splunk_home }}/bin/splunk reload cluster"

# Recharger les outputs du forwarder
ansible splunk_forwarders -i inventory.ini -a "{{ splunk_forwarder_install_dir }}/bin/splunk reload outputs"
```

## Dépannage

### Problèmes courants

1. **Échec de connexion entre indexers et master**:
   - Vérifiez que le port **8080** est ouvert
   - Vérifiez que `pass4SymmKey` est identique sur tous les serveurs
   - Vérifiez la connectivité réseau

2. **Problème de licence**:
   - Assurez-vous que tous les serveurs pointent vers le master
   - Vérifiez que la licence Splunk est valide pour 9.0.3

3. **Performances insuffisantes**:
   - Augmentez `maxPipelineThreads` et `parallelIngestPipelines`
   - Ajoutez plus de RAM aux indexers
   - Vérifiez l'I/O disque (les indexers sont très gourmands en I/O)

### Logs

```bash
# Voir les logs Splunk
ansible all -i inventory.ini -a "tail -f {{ splunk_home }}/var/log/splunk/splunkd.log"

# Voir les logs du forwarder
ansible splunk_forwarders -i inventory.ini -a "tail -f {{ splunk_forwarder_install_dir }}/var/log/splunk/splunkd.log"
```

## Évolutivité

### Ajouter des indexers

1. Ajoutez le serveur dans `inventory.ini`:
   ```ini
   [splunk_indexers]
   splunk-indexer-21 ansible_host=192.168.1.41 splunk_role=indexer indexer_id=21
   ```

2. Ajoutez l'IP dans `splunk_master.yml`:
   ```yaml
   splunk_indexer_list:
     - "192.168.1.21:8080"
     - "192.168.1.41:8080"  # Nouveau
   ```

3. Exécutez le playbook pour le nouvel indexer:
   ```bash
   ansible-playbook -i inventory.ini site.yml --limit splunk-indexer-21
   ```

### Ajouter des forwarders

Simplement ajoutez-les dans l'inventaire et exécutez le playbook.

## Versions compatibles

| Composant | Version | Build | Compatible |
|-----------|---------|-------|------------|
| Splunk Enterprise | 9.0.3 | 428847829776 | ✅ |
| Universal Forwarder | 9.0.3 | 428847829776 | ✅ |

> **Note**: Toutes les configurations ont été vérifiées pour être compatibles avec Splunk 9.0.3.

## Support Splunk 9.0.3

La version **9.0.3** est une version stable avec les fonctionnalités suivantes supportées:

### Cluster Master
- ✅ Gestion de cluster d'indexeurs
- ✅ Réplication (factor 1-10)
- ✅ Recherche distribuée
- ✅ Haute disponibilité
- ✅ Monitoring des peers

### Indexers
- ✅ Mode peer dans un cluster
- ✅ Réplication des données
- ✅ HEC (HTTP Event Collector)
- ✅ Indexation parallèle
- ✅ Compression des données
- ✅ Support ndjson

### Universal Forwarder
- ✅ Load balancing vers les indexers
- ✅ SSL/TLS
- ✅ ACK (accusé de réception)
- ✅ Compression des données
- ✅ Support ndjson
- ✅ Monitoring de fichiers

### Search Head
- ✅ Recherche distribuée
- ✅ Connexion au cluster
- ✅ Interface web
- ✅ Dashboard et visualisations
- ✅ Alertes et rapports

## Licence

Ce playbook est fourni sous licence **MIT**. Vous devez posséder une licence Splunk valide pour utiliser ce déploiement.

---

**Maintenu par**: Votre équipe DevOps
**Version**: 1.0.0
**Date**: 2024
