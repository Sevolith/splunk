#!/bin/bash

# =============================================================================
# Script de déploiement rapide pour l'infrastructure Splunk 9.0.3
# =============================================================================

set -e

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonctions d'affichage
function print_header() {
    echo -e "${BLUE}===========================================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}===========================================================================${NC}"
}

function print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

function print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

function print_error() {
    echo -e "${RED}❌ $1${NC}"
}

function print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Vérifier Ansible
function check_ansible() {
    if ! command -v ansible &> /dev/null; then
        print_error "Ansible n'est pas installé!"
        echo "Installation: pip install ansible"
        exit 1
    fi
    version=$(ansible --version | head -1 | awk '{print $2}')
    print_success "Ansible $version détecté"
}

# Afficher l'aide
function show_help() {
    echo "Usage: $0 [OPTION]"
    echo ""
    echo "Options:"
    echo "  --verify, -v    Vérifier la compatibilité avant déploiement"
    echo "  --deploy, -d    Déployer l'infrastructure complète"
    echo "  --master, -m   Déployer uniquement le Cluster Master"
    echo "  --indexers, -i Déployer uniquement les Indexers"
    echo "  --forwarder, -f Déployer uniquement le Forwarder"
    echo "  --search-head, -s Déployer uniquement le Search Head"
    echo "  --all, -a      Déployer tout (équivalent à --deploy)"
    echo "  --help, -h     Afficher cette aide"
    echo ""
    echo "Exemples:"
    echo "  $0 --verify    # Vérifier la compatibilité"
    echo "  $0 --deploy    # Déployer tout"
    echo "  $0 -m -i       # Déployer Master + Indexers"
    exit 0
}

# Vérifier les packages locaux
function check_packages() {
    print_header "Vérification des packages locaux"
    
    local missing_packages=0
    
    # Vérifier Splunk Enterprise
    if [ ! -f "packages/splunk-9.0.3-428847829776-linux-2.6-x86_64.tgz" ]; then
        print_error "Package Splunk Enterprise manquant: splunk-9.0.3-428847829776-linux-2.6-x86_64.tgz"
        missing_packages=$((missing_packages + 1))
    else
        print_success "Package Splunk Enterprise trouvé"
    fi
    
    # Vérifier Universal Forwarder
    if [ ! -f "packages/splunkforwarder-9.0.3-428847829776-linux-2.6-x86_64.tgz" ]; then
        print_error "Package Universal Forwarder manquant: splunkforwarder-9.0.3-428847829776-linux-2.6-x86_64.tgz"
        missing_packages=$((missing_packages + 1))
    else
        print_success "Package Universal Forwarder trouvé"
    fi
    
    if [ $missing_packages -gt 0 ]; then
        print_error ""
        print_error "❌ $missing_packages package(s) manquant(s)!"
        print_info "Placez les packages dans: $(pwd)/packages/"
        exit 1
    fi
    
    print_success "Tous les packages sont présents!"
}

# Vérifier la compatibilité
function verify_compatibility() {
    check_packages
    print_header "Vérification de compatibilité"
    print_info "Vérification de l'infrastructure pour Splunk 9.0.3..."
    
    ansible-playbook -i inventory.ini verify_compatibility.yml --tags "summary" -v
    
    print_success "Vérification terminée!"
}

# Déployer l'infrastructure
function deploy_infrastructure() {
    print_header "Déploiement de l'infrastructure Splunk 9.0.3"
    
    print_info "Début du déploiement... (cela peut prendre plusieurs minutes)"
    print_info "Nombre de serveurs:"
    print_info "  - Master: $(grep -c 'splunk_role=master' inventory.ini || echo 0)"
    print_info "  - Indexers: $(grep -c 'splunk_role=indexer' inventory.ini || echo 0)"
    print_info "  - Forwarders: $(grep -c 'splunk_role=forwarder' inventory.ini || echo 0)"
    print_info "  - Search Heads: $(grep -c 'splunk_role=search_head' inventory.ini || echo 0)"
    
    # Exécuter le playbook principal
    ansible-playbook -i inventory.ini site.yml
    
    print_success "Déploiement terminé!"
}

# Déployer par composant
function deploy_master() {
    print_header "Déploiement du Cluster Master"
    ansible-playbook -i inventory.ini site.yml --tags "master" -v
    print_success "Cluster Master déployé"
}

function deploy_indexers() {
    print_header "Déploiement des Indexers"
    ansible-playbook -i inventory.ini site.yml --tags "indexers" -v
    print_success "Indexers déployés"
}

function deploy_forwarder() {
    print_header "Déploiement du Forwarder"
    ansible-playbook -i inventory.ini site.yml --tags "forwarder" -v
    print_success "Forwarder déployé"
}

function deploy_search_head() {
    print_header "Déploiement du Search Head"
    ansible-playbook -i inventory.ini site.yml --tags "search_head" -v
    print_success "Search Head déployé"
}

# Main
function main() {
    check_ansible
    
    if [ $# -eq 0 ]; then
        show_help
    fi
    
    while [ $# -gt 0 ]; do
        case "$1" in
            --verify|-v)
                verify_compatibility
                shift
                ;;
            --deploy|-d|--all|-a)
                deploy_infrastructure
                shift
                ;;
            --master|-m)
                deploy_master
                shift
                ;;
            --indexers|-i)
                deploy_indexers
                shift
                ;;
            --forwarder|-f)
                deploy_forwarder
                shift
                ;;
            --search-head|-s)
                deploy_search_head
                shift
                ;;
            --help|-h)
                show_help
                ;;
            *)
                print_error "Option inconnue: $1"
                show_help
                ;;
        esac
    done
}

main "$@"
