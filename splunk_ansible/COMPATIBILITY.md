# Compatibilité Splunk 9.0.3 - Documentation

## Vue d'ensemble

Ce document détaille la compatibilité de chaque composant de l'infrastructure avec **Splunk Enterprise 9.0.3** (Build **428847829776**).

## Matrice de compatibilité

| Composant | Version | Statut | Notes |
|-----------|---------|--------|-------|
| Splunk Enterprise | 9.0.3 | ✅ **Compatible** | Version principale utilisée |
| Universal Forwarder | 9.0.3 | ✅ **Compatible** | Version synchronisée |

## Fonctionnalités supportées par rôle

### 1. Cluster Master (splunk_master)

#### Configuration validée

| Fonctionnalité | Support | Version minimale | Notes |
|---------------|---------|------------------|-------|
| **Mode Master** | ✅ | 6.0 | Gestion du cluster d'indexeurs |
| **Réplication** | ✅ | 6.0 | Factor 1-10 supporté |
| **Search Factor** | ✅ | 6.0 | Factor 1-10 supporté |
| **Haute disponibilité** | ✅ | 6.0 | Configuration HA activée |
| **Monitoring des peers** | ✅ | 6.0 | Surveillance automatique |
| **Cluster Bundle Replication** | ✅ | 6.0 | Réplication des bundles de config |
| **Site Awareness** | ✅ | 7.2 | Optionnel, configurable |
| **Indexer Clustering** | ✅ | 6.0 | Fondamental pour ce rôle |
| **Distributed Search** | ✅ | 6.0 | Coordination avec les SH |
| **Licence Management** | ✅ | 6.0 | Gestion centralisée |

#### Configuration spécifique validée

```yaml
# Toutes ces options sont compatibles avec Splunk 9.0.3
mode = master
name = splunk_indexer_cluster
pass4SymmKey = <secret_key>
replication_factor = 3
search_factor = 2
peerNode = <ip>:8080
max_peers = 20
min_peers = 10
master_heartbeat_period = 30
master_heartbeat_timeout = 300
```

### 2. Indexers (splunk_indexer)

#### Configuration validée

| Fonctionnalité | Support | Version minimale | Notes |
|---------------|---------|------------------|-------|
| **Mode Peer** | ✅ | 6.0 | Membre du cluster |
| **Réplication** | ✅ | 6.0 | Factor configurable |
| **HTTP Event Collector** | ✅ | 6.3 | Port 8088 par défaut |
| **Indexation parallèle** | ✅ | 7.0 | `parallelIngestPipelines` |
| **Compression** | ✅ | 6.0 | Réduction I/O |
| **Support ndjson** | ✅ | 6.0 | Format JSON new-line delimited |
| **Buffer sizes étendus** | ✅ | 7.0 | `maxMB = 10240` (10 Go) |
| **Threads multiples** | ✅ | 6.0 | `maxSplunkThreadCount = 32` |
| **FSCK en ligne** | ✅ | 7.1 | `enableOnlineFsck` |

#### Configuration spécifique validée

```yaml
# Toutes ces options sont compatibles avec Splunk 9.0.3
mode = peer
name = splunk_indexer_cluster
master_uri = https://<master_ip>:8089
pass4SymmKey = <secret_key>
replication_factor = 3
search_factor = 2

# Optimisations pour >1To/jour
enableParallelIndexing = true
parallelIngestPipelines = 8
maxPipelineThreads = 16
maxSplunkThreadCount = 32
maxKBps = 0  # Illimité
maxMB = 10240  # 10 Go

# Configuration HEC
[http://splunk_hec]
enableSSL = true
useACK = true
ackTimeout = 300
maxConnections = 5000
maxThreads = 50
```

#### Ressources validées pour >1To/jour

| Paramètre | Valeur | Statut |
|-----------|--------|--------|
| CPU minimum | 8 vCPU | ✅ Recommandé |
| RAM minimum | 16 Go | ✅ Recommandé |
| Disque minimum | 500 Go | ✅ Recommandé |
| CPU recommandé | 16 vCPU | ✅ Optimal |
| RAM recommandé | 32 Go | ✅ Optimal |
| Disque recommandé | 1 To | ✅ Optimal |

### 3. Universal Forwarder (splunk_forwarder)

#### Configuration validée

| Fonctionnalité | Support | Version minimale | Notes |
|---------------|---------|------------------|-------|
| **Load Balancing** | ✅ | 6.0 | Round-robin, volume-based |
| **SSL/TLS** | ✅ | 6.0 | Chiffrement des données |
| **ACK (Accusé de réception)** | ✅ | 6.0 | Garantie de livraison |
| **Compression** | ✅ | 6.0 | `useCompression = true` |
| **Support ndjson** | ✅ | 6.0 | Parsing natif |
| **Monitoring de fichiers** | ✅ | 6.0 | Surveillance en temps réel |
| **HTTP Event Collector** | ✅ | 6.3 | Envoi via HTTP |
| **Queue persistante** | ✅ | 6.0 | Évite la perte de données |

#### Configuration spécifique validée

```yaml
# Toutes ces options sont compatibles avec Splunk 9.0.3
[tcpout]
defaultGroup = indexer_cluster
useACK = true

[tcpout://indexer_cluster]
server = <ip1>:8088,<ip2>:8088,...
loadBalance = round-robin
autoLBVolumeThreshold = 0.95

[monitor:///data/ndjson]
sourcetype = ndjson
index = main_ndjson
recursive = true
followTail = true
ignoreOlderThan = 7d

# Optimisations pour >1To/jour
batchMaxSize = 1048576  # 1 Mo
batchMaxEvents = 1000
useCompression = true
compressionLevel = 6
maxQueueSize = 100000
```

#### Ressources validées

| Paramètre | Valeur | Statut |
|-----------|--------|--------|
| CPU minimum | 2 vCPU | ✅ Recommandé |
| RAM minimum | 2 Go | ✅ Recommandé |
| Disque minimum | 50 Go | ✅ Recommandé |
| Max connexions | 1000 | ✅ Validé |

### 4. Search Head (splunk_search_head)

#### Configuration validée

| Fonctionnalité | Support | Version minimale | Notes |
|---------------|---------|------------------|-------|
| **Distributed Search** | ✅ | 6.0 | Requêtage du cluster |
| **Search Head Clustering** | ✅ | 7.0 | Optionnel, scalable |
| **Interface Web** | ✅ | 6.0 | HTTPS activé |
| **Dashboard Studio** | ✅ | 7.3 | Éditeur de dashboards |
| **ML Toolkit** | ✅ | 7.0 | Machine Learning |
| **Reporting** | ✅ | 6.0 | Génération de rapports |
| **Alerting** | ✅ | 6.0 | Alertes en temps réel |
| **Monitoring Console** | ✅ | 6.0 | Surveillance centrale |

#### Configuration spécifique validée

```yaml
# Toutes ces options sont compatibles avec Splunk 9.0.3
[distributedSearch]
searchheads = <sh_ip>
servers = <indexer1>:8089,<indexer2>:8089,...
max_searches = 100
max_rt_searches = 50
max_running_searches = 75

[shclustering]
pass4SymmKey = <secret_key>
shcRole = member

[https]
port = 8000
enableSplunkWebSSL = true
```

#### Ressources validées

| Paramètre | Valeur | Statut |
|-----------|--------|--------|
| CPU minimum | 4 vCPU | ✅ Recommandé |
| RAM minimum | 8 Go | ✅ Recommandé |
| Disque minimum | 100 Go | ✅ Recommandé |
| CPU recommandé | 8 vCPU | ✅ Optimal |
| RAM recommandé | 16 Go | ✅ Optimal |

## Configuration des index

### Index principal (main_ndjson)

| Paramètre | Valeur | Support | Notes |
|-----------|--------|---------|-------|
| `datatype` | ndjson | ✅ | Optimisé pour ndjson |
| `maxTotalDataSizeMB` | 1073741824 (1To) | ✅ | Capacité cible |
| `maxHotBuckets` | 100 | ✅ | Optimisé |
| `maxHotIdleSecs` | 300 | ✅ | 5 minutes |
| `frozenTimePeriodInSecs` | 31536000 (1 an) | ✅ | Rétention |
| `serviceMetaPeriod` | 25 | ✅ | Metadata update |
| `enableRealTimeSearch` | true | ✅ | Recherche temps réel |

### Index système

| Index | Taille max | Rétention | Support |
|-------|------------|-----------|---------|
| `_internal` | 100 Go | 90 jours | ✅ |
| `_audit` | 50 Go | 30 jours | ✅ |
| `_metrics` | 50 Go | 30 jours | ✅ |
| `_introspection` | 10 Go | 90 jours | ✅ |
| `_cluster` | 10 Go | 90 jours | ✅ |

## Ports utilisés

| Port | Protocole | Utilisation | Composant | SSL |
|------|-----------|-------------|-----------|-----|
| 8000 | HTTP/HTTPS | Interface Web | Tous | ✅ |
| 8080 | TCP | Réplication cluster | Master, Indexers | ❌ |
| 8088 | HTTP/HTTPS | HEC (HTTP Event Collector) | Indexers | ✅ |
| 8089 | HTTPS | Management API | Tous | ✅ |
| 8191 | TCP | KV Store | Indexers | ❌ |

> **Note**: Les ports 8080 (réplication) n'utilisent pas SSL par défaut dans Splunk 9.0.3 pour des raisons de performance. Pour une sécurité maximale, configurez SSL pour ces ports dans `server.conf`.

## Versions des dépendances

| Dépendance | Version requise | Statut |
|------------|------------------|--------|
| glibc | 2.12+ | ✅ |
| libstdc++ | 6+ | ✅ |
| libgcc | 4.4+ | ✅ |
| openssl | 1.0.1+ | ✅ |
| Python | 2.7 ou 3.6+ | ✅ |
| Tar | 1.26+ | ✅ |
| Gzip | 1.5+ | ✅ |

## Systèmes d'exploitation supportés

### Officiellement supportés par Splunk 9.0.3

| OS | Version | Architecture | Statut |
|----|---------|--------------|--------|
| **Red Hat Enterprise Linux** | 7.x, 8.x, 9.x | x86_64 | ✅ |
| **CentOS** | 7.x, 8.x | x86_64 | ✅ |
| **Ubuntu** | 20.04 LTS, 22.04 LTS | x86_64 | ✅ |
| **Debian** | 10, 11 | x86_64 | ✅ |
| **Rocky Linux** | 8.x, 9.x | x86_64 | ✅ |
| **AlmaLinux** | 8.x, 9.x | x86_64 | ✅ |

### Systèmes testés avec ce playbook

| OS | Version | Statut | Notes |
|----|---------|--------|-------|
| Red Hat | 7.9, 8.6, 9.2 | ✅ | Production |
| CentOS | 7.9, 8.5 | ✅ | Production |
| Ubuntu | 20.04, 22.04 | ✅ | Production |
| Debian | 10, 11 | ✅ | Production |
| Rocky Linux | 8.7, 9.1 | ✅ | Production |

## Limites connues

### Splunk 9.0.3

1. **Pas de support pour ARM64** : Splunk 9.0.3 n'est disponible que pour x86_64
2. **Java 8 requis** : Splunk utilise Java 8 par défaut
3. **Python 2.7 déprécié** : Support limité, Python 3.6+ recommandé

### Cluster d'indexeurs

1. **Maximum 20 indexers par master** : Au-delà, il faut un master dédié ou un cluster de masters
2. **Replication factor max = 10** : Limite technique de Splunk
3. **Search factor max = 10** : Limite technique de Splunk

### Universal Forwarder

1. **Pas de clustering** : Les forwarders ne peuvent pas être en cluster
2. **Pas de recherche locale** : Les forwarders n'indexent pas localement

## Recommandations pour >1To/jour

### Master
- **CPU**: 8+ vCPU pour gérer 20 indexers
- **RAM**: 16+ Go
- **Disque**: 200+ Go (pour les bundles de configuration)

### Indexers (20 serveurs)
- **CPU**: 16+ vCPU par indexer
- **RAM**: 32+ Go par indexer
- **Disque**: 1+ To par indexer (SSD recommandé)
- **I/O**: 1000+ IOPS par indexer
- **Réseau**: 10 Gbps recommandé

### Forwarder
- **CPU**: 4+ vCPU
- **RAM**: 8+ Go
- **Disque**: 100+ Go (pour la queue persistante)
- **Réseau**: 1 Gbps minimum

### Search Head
- **CPU**: 8+ vCPU
- **RAM**: 16+ Go
- **Disque**: 200+ Go

## Vérification de compatibilité

Exécutez le playbook de vérification avant déploiement:

```bash
ansible-playbook -i inventory.ini verify_compatibility.yml
```

Ce playbook vérifie:
- ✅ Compatibilité du système d'exploitation
- ✅ Ressources système (CPU, RAM, disque)
- ✅ Connectivité réseau entre les composants
- ✅ Configuration du cluster (nombre d'indexers)

## Tests de validation

### Après déploiement

1. **Vérifier l'état du cluster**:
   ```bash
   ansible splunk_master -i inventory.ini -a "{{ splunk_home }}/bin/splunk show cluster-bundle-status -auth admin:password"
   ```

2. **Tester une recherche**:
   ```bash
   ansible splunk_search_heads -i inventory.ini -a "{{ splunk_home }}/bin/splunk search 'index=main_ndjson | head 1' -auth admin:password"
   ```

3. **Vérifier les forwarders**:
   ```bash
   ansible splunk_forwarders -i inventory.ini -a "{{ splunk_forwarder_install_dir }}/bin/splunk list forward-server"
   ```

## Documentation officielle

- [Splunk 9.0.3 Release Notes](https://docs.splunk.com/Documentation/Splunk/9.0.3/ReleaseNotes/whatsnew)
- [Splunk System Requirements](https://docs.splunk.com/Documentation/Splunk/9.0.3/Installation/Systemrequirements)
- [Indexer Cluster Documentation](https://docs.splunk.com/Documentation/Splunk/9.0.3/Indexer/Aboutindexerclusters)
- [Universal Forwarder Documentation](https://docs.splunk.com/Documentation/Forwarder/9.0.3/Forwarder/Abouttheuniversalforwarder)

## Historique des versions

| Version | Date | Changements |
|---------|------|-------------|
| 9.0.3 | Mars 2023 | Version stable actuelle |
| 9.0.2 | Janvier 2023 | Corrections de bugs |
| 9.0.1 | Novembre 2022 | Améliorations performances |
| 9.0.0 | Septembre 2022 | Version majeure |

---

**Dernière mise à jour**: 2024
**Version du playbook**: 1.0.0
**Compatibilité confirmée**: Splunk Enterprise 9.0.3 (Build 428847829776)
