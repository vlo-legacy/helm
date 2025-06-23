#!/bin/bash

# VLO Services Helm Chart Deployment Script

set -e

# Default values
NAMESPACE="vlo"
RELEASE_NAME="vlo-services"
DRY_RUN=false
UPGRADE=false

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -n, --namespace NAMESPACE    Kubernetes namespace (default: vlo)"
    echo "  -r, --release RELEASE        Helm release name (default: vlo-services)"
    echo "  -u, --upgrade                Upgrade existing release"
    echo "  -d, --dry-run                Perform a dry run"
    echo "  -h, --help                   Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                           # Install with default settings"
    echo "  $0 -n production -r vlo-prod # Install to production namespace"
    echo "  $0 -u                        # Upgrade existing installation"
    echo "  $0 -d                        # Dry run to see what would be installed"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--namespace)
            NAMESPACE="$2"
            shift 2
            ;;
        -r|--release)
            RELEASE_NAME="$2"
            shift 2
            ;;
        -u|--upgrade)
            UPGRADE=true
            shift
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Check if helm is installed
if ! command -v helm &> /dev/null; then
    print_error "Helm is not installed. Please install Helm first."
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if we can connect to Kubernetes cluster
if ! kubectl cluster-info &> /dev/null; then
    print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    exit 1
fi

print_status "Starting VLO Services deployment..."
print_status "Namespace: $NAMESPACE"
print_status "Release: $RELEASE_NAME"

# Validate the chart
print_status "Validating Helm chart..."
if ! helm lint .; then
    print_error "Helm chart validation failed."
    exit 1
fi

# Create namespace if it doesn't exist (only for new installations)
if [ "$UPGRADE" = false ]; then
    if ! kubectl get namespace "$NAMESPACE" &> /dev/null; then
        print_status "Creating namespace: $NAMESPACE"
        kubectl create namespace "$NAMESPACE"
    else
        print_warning "Namespace $NAMESPACE already exists."
    fi
fi

# Prepare helm command
HELM_COMMAND="helm"
if [ "$UPGRADE" = true ]; then
    HELM_COMMAND="$HELM_COMMAND upgrade"
    print_status "Upgrading release: $RELEASE_NAME"
else
    HELM_COMMAND="$HELM_COMMAND install"
    print_status "Installing release: $RELEASE_NAME"
fi

HELM_COMMAND="$HELM_COMMAND $RELEASE_NAME . --namespace $NAMESPACE"

if [ "$DRY_RUN" = true ]; then
    HELM_COMMAND="$HELM_COMMAND --dry-run --debug"
    print_status "Performing dry run..."
fi

# Execute helm command
print_status "Executing: $HELM_COMMAND"
if eval $HELM_COMMAND; then
    if [ "$DRY_RUN" = false ]; then
        print_status "Deployment completed successfully!"
        echo ""
        print_status "Checking deployment status..."
        
        # Wait a moment for resources to be created
        sleep 5
        
        # Show deployment status
        echo ""
        print_status "Deployment status:"
        kubectl get deployments -n "$NAMESPACE"
        
        echo ""
        print_status "Service status:"
        kubectl get services -n "$NAMESPACE"
        
        echo ""
        print_status "Pod status:"
        kubectl get pods -n "$NAMESPACE"
        
        echo ""
        print_status "To check logs for a specific service, use:"
        echo "kubectl logs -f deployment/SERVICE_NAME -n $NAMESPACE"
        
        echo ""
        print_status "To access services:"
        if kubectl get ingress -n "$NAMESPACE" &> /dev/null; then
            echo "Ingress configured. Check ingress status:"
            echo "kubectl get ingress -n $NAMESPACE"
        else
            echo "Services are exposed as ClusterIP by default."
            echo "To access externally, use port-forward:"
            echo "kubectl port-forward service/vlo-cms-svc 8080:8080 -n $NAMESPACE"
        fi
    else
        print_status "Dry run completed successfully!"
    fi
else
    print_error "Deployment failed!"
    exit 1
fi 