# Répertoire des packages Splunk

Placez vos packages Splunk locaux dans ce répertoire avant le déploiement.

## Fichiers requis

### 1. Splunk Enterprise 9.0.3
```
splunk-9.0.3-428847829776-linux-2.6-x86_64.tgz
```

### 2. Splunk Universal Forwarder 9.0.3
```
splunkforwarder-9.0.3-428847829776-linux-2.6-x86_64.tgz
```

## Où obtenir les packages ?

1. **Depuis le site Splunk** (si accès internet):
   - https://www.splunk.com/en_us/download/splunk-enterprise.html
   - https://www.splunk.com/en_us/download/universal-forwarder.html

2. **Depuis un miroir local** si disponible dans votre entreprise

3. **Depuis un serveur de fichiers interne**

## Configuration

Le playbook est configuré pour utiliser les packages locaux par défaut.

Pour utiliser les packages locaux, assurez-vous que:
1. Les fichiers sont dans ce répertoire (`splunk_ansible/packages/`)
2. Les noms de fichiers correspondent exactement aux noms attendus

## Vérification avant déploiement

```bash
# Vérifier que les packages existent
ls -la splunk_ansible/packages/

# Les fichiers suivants doivent être présents:
# - splunk-9.0.3-428847829776-linux-2.6-x86_64.tgz (pour Master, Indexers, Search Head)
# - splunkforwarder-9.0.3-428847829776-linux-2.6-x86_64.tgz (pour Forwarder)
```

## Si vous voulez utiliser le téléchargement automatique

Modifiez dans `group_vars/all.yml`:
```yaml
splunk_use_local_package: false
```

Et dans `group_vars/splunk_forwarders.yml`:
```yaml
splunk_forwarder_use_local_package: false
```

Le playbook téléchargera alors automatiquement les packages depuis Splunk.com.

## Tailles des packages

| Package | Taille approximative |
|--------|---------------------|
| Splunk Enterprise | ~500 Mo |
| Universal Forwarder | ~100 Mo |

## Permissions

Assurez-vous que les fichiers sont lisibles par l'utilisateur qui exécute Ansible:
```bash
chmod 644 splunk_ansible/packages/*.tgz
```
