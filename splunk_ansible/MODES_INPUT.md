# Modes d'Injection des Données - Universal Forwarder

Ce document explique les **deux modes** disponibles pour injecter vos données ndjson dans Splunk via le Universal Forwarder.

## 📊 Comparaison des Modes

| Critère | Mode MONITOR | Mode BATCH + HEC |
|---------|---------------|------------------|
| **Mécanisme** | Surveillance de fichiers | Lecture en lots + HEC |
| **Latence** | Faible (temps réel) | Légèrement plus élevée |
| **Gros volumes** | Bon | **Excellent** ✅ |
| **Connexions** | Une par fichier | Optimisées (batch) |
| **Mémoire** | Modérée | **Optimisée** ✅ |
| **Complexité** | Simple | Simple |
| **Recommandé pour** | Fichiers en écriture continue | Fichiers en batch, >1To/jour |

---

## 📁 Mode MONITOR

### Description
Le forwarder **surveille** les fichiers dans un répertoire et envoie les nouvelles données au fur et à mesure qu'elles sont écrites.

### Configuration

```yaml
# Dans group_vars/splunk_forwarders.yml
splunk_forwarder_input_mode: "monitor"

splunk_forwarder_monitor_inputs:
  - path: "/data/ndjson"
    sourcetype: "ndjson"
    index: "main_ndjson"
    recursive: true
    followTail: true
    crcSalt: "<SOURCE>"
    ignoreOlderThan: "7d"
```

### Fichier de configuration généré
```ini
[monitor:///data/ndjson]
disabled = false
index = main_ndjson
sourcetype = ndjson
recursive = true
followTail = true
crcSalt = <SOURCE>
ignoreOlderThan = 7d
blacklist = (\.tmp$|\.swp$|\.lock$)
whitelist = (\.ndjson$|\.json$)
batchIndexMaxSize = 1048576
maxMatches = 10000
```

### Cas d'usage
✅ Fichiers de log écrits en continu
✅ Surveillance en temps réel
✅ Fichiers qui grandissent progressivement

### Avantages
- Faible latence
- Détection automatique des nouveaux fichiers
- Simple à configurer

### Inconvénients
- Une connexion par fichier ouvert
- Peut consommer plus de ressources pour beaucoup de fichiers

---

## 🚀 Mode BATCH + HEC (Recommandé pour >1To/jour)

### Description
Le forwarder **lit les fichiers par lots** (batch) et les envoie via **HTTP Event Collector** (HEC) vers les indexers. Cette méthode est optimisée pour les **gros volumes** de données ndjson.

### Configuration

```yaml
# Dans group_vars/splunk_forwarders.yml
splunk_forwarder_input_mode: "batch"

splunk_forwarder_batch_inputs:
  - path: "/data/ndjson"
    sourcetype: "ndjson"
    index: "main_ndjson"
    batchMaxSize: 1048576    # 1 Mo
    batchMaxEvents: 1000     # 1000 événements par lot
    batchTimeout: 30         # 30 secondes de timeout
    useACK: true
    compression: true
```

### Fichier de configuration généré
```ini
[batch:///data/ndjson]
disabled = false
index = main_ndjson
sourcetype = ndjson

# Taille des lots
batchMaxSize = 1048576
batchMaxEvents = 1000
batchTimeout = 30

# Compression
enableCompressedInput = true
compressionLevel = 6

# Performance
maxMatches = 10000
followSymlinks = true
blacklist = (\.tmp$|\.swp$|\.lock$)
whitelist = (\.ndjson$|\.json$)
useACK = true
```

### Cas d'usage
✅ **Gros volumes de données** (>50 Go/jour)
✅ Fichiers ndjson en batch
✅ **>1To/jour de données** (recommandé)
✅ Moins de connexions simultanées
✅ Meilleure gestion de la mémoire

### Avantages
- **Optimisé pour les gros volumes**
- Moins de connexions simultanées
- Meilleure gestion de la mémoire
- Compression intégrée
- Contrôle fin sur la taille des lots
- ACK pour garantie de livraison

### Paramètres de tuning

| Paramètre | Valeur par défaut | Recommandation pour >1To/jour | Description |
|-----------|-------------------|-------------------------------|-------------|
| `batchMaxSize` | 1048576 (1 Mo) | 1048576 - 10485760 (1-10 Mo) | Taille max d'un lot |
| `batchMaxEvents` | 1000 | 1000 - 10000 | Nombre max d'événements par lot |
| `batchTimeout` | 30 | 30 - 60 | Timeout avant envoi du lot (secondes) |
| `compression` | true | true | Active la compression |
| `useACK` | true | true | Garantie de livraison |

---

## 🎯 Quel mode choisir ?

### Choisissez **MONITOR** si :
- Vos fichiers sont écrits en continu (logs temps réel)
- Vous avez besoin d'une latence minimale
- Vos fichiers sont petits et nombreux
- Volume < 50 Go/jour

### Choisissez **BATCH + HEC** si :
- Vous avez des **fichiers en batch** (ndjson)
- Votre volume est **> 50 Go/jour**
- Vous voulez **optimiser les ressources**
- Vous avez besoin de **contrôler la taille des lots**
- **Recommandé pour >1To/jour** ✅

---

## 🔧 Configuration Avancée

### Utiliser un Load Balancer HEC Dédié

Pour une architecture encore plus scalable, vous pouvez configurer un **load balancer HEC dédié** :

```yaml
# Dans group_vars/splunk_forwarders.yml
splunk_forwarder_hec:
  enabled: true
  use_dedicated_hec_lb: true
  hec_load_balancer: "hec-lb.yourdomain.com"
  hec_port: 8088
  hec_token: "{{ vault_hec_token }}"
  hec_use_ssl: true
  hec_timeout: 300
```

Le forwarder enverra alors les données directement vers le load balancer au lieu de faire du load balancing entre les indexers.

### Architecture avec Load Balancer HEC

```
┌─────────────┐     ┌─────────────────┐     ┌─────────────┐
│             │     │                 │     │             │
│  Forwarder  ├──────▶ HEC Load       ├──────▶  Indexer 1 │
│             │     │  Balancer        │     │             │
└─────────────┘     └─────────────────┘     └─────────────┘
                       │                       ┌─────────────┐
                       ├──────────────────────▶  Indexer 2 │
                       │                       └─────────────┘
                       │                       ┌─────────────┐
                       └──────────────────────▶  Indexer N │
                                              └─────────────┘
```

### Avantages du Load Balancer HEC
- Centralisation de la réception des données
- Meilleure répartition de la charge
- Simplification de la configuration
- Possibilité d'ajouter des couches de sécurité (WAF, etc.)
- Haute disponibilité

---

## 📊 Benchmark et Recommandations

### Pour 1To/jour de ndjson

| Paramètre | Mode MONITOR | Mode BATCH + HEC |
|-----------|---------------|------------------|
| CPU Forwarder | 4-8 vCPU | **4 vCPU suffisent** ✅ |
| RAM Forwarder | 4-8 Go | **4 Go suffisent** ✅ |
| Réseau | 1 Gbps | **1 Gbps suffisant** ✅ |
| Latence | < 1s | 1-5s (configurable) |
| Stabilité | Bonne | **Excellente** ✅ |

### Recommandation finale

Pour votre infrastructure **>1To/jour de ndjson** :

```yaml
# Dans group_vars/splunk_forwarders.yml
splunk_forwarder_input_mode: "batch"

splunk_forwarder_batch_inputs:
  - path: "/data/ndjson"
    sourcetype: "ndjson"
    index: "main_ndjson"
    batchMaxSize: 1048576    # 1 Mo
    batchMaxEvents: 1000
    batchTimeout: 30
    useACK: true
    compression: true

splunk_forwarder_hec:
  enabled: true
  use_dedicated_hec_lb: false  # Utilise le load balancing natif vers les indexers
  hec_use_ssl: true
```

---

## 🔄 Changer de mode

Pour changer de mode, il suffit de modifier une seule variable :

```bash
# Passer en mode BATCH
ansible-playbook -i inventory.ini site.yml --tags "forwarder" -e "splunk_forwarder_input_mode=batch"

# Passer en mode MONITOR
ansible-playbook -i inventory.ini site.yml --tags "forwarder" -e "splunk_forwarder_input_mode=monitor"
```

Ou modifiez directement dans `group_vars/splunk_forwarders.yml` :
```yaml
splunk_forwarder_input_mode: "batch"  # ou "monitor"
```

---

## 💡 Bonnes Pratiques

### Pour le mode BATCH + HEC

1. **Taille des lots** : Commencez avec `batchMaxSize = 1048576` (1 Mo) et ajustez selon votre volume
2. **Timeout** : `batchTimeout = 30` est un bon compromis entre latence et performance
3. **Compression** : Activez toujours `compression: true` pour réduire la bande passante
4. **ACK** : Activez toujours `useACK: true` pour garantir la livraison
5. **Filtres** : Utilisez `whitelist` et `blacklist` pour éviter les fichiers temporaires

### Pour le mode MONITOR

1. **ignoreOlderThan** : Définissez à `7d` pour éviter de traiter les anciens fichiers
2. **followTail** : Activez pour suivre les fichiers en croissance
3. **crcSalt** : Utilisez `<SOURCE>` pour éviter les doublons

---

## 📚 Références

- [Splunk Batch Input Documentation](https://docs.splunk.com/Documentation/Forwarder/latest/Forwarder/Configurebatchinput)
- [Splunk HEC Documentation](https://docs.splunk.com/Documentation/Splunk/latest/Data/UsetheHTTPEventCollector)
- [Splunk Universal Forwarder Inputs](https://docs.splunk.com/Documentation/Forwarder/latest/Forwarder/Configureforwarderinputs)
