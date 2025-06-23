# VLO Services Helm Chart

This Helm chart deploys the VLO (TrueCaller-like) microservices stack on Kubernetes.

## Overview

The VLO Services include:
- **vlo-cms-svc**: Content Management Service
- **vlo-contact-svc**: Contact Management Service  
- **vlo-hit-rate-svc**: Hit Rate Analytics Service
- **vlo-logging-svc**: Logging Service
- **vlo-search-svc**: Search Service
- **vlo-spam-evaluator-svc**: Spam Evaluation Service
- **vlo-cdc-svc**: Change Data Capture Service

## Prerequisites

- Kubernetes 1.20+
- Helm 3.0+
- External dependencies:
  - PostgreSQL database
  - Kafka cluster
  - Redis instance
  - RabbitMQ (for some services)
  - MinIO object storage

## Installation

1. Clone or download this chart
2. Update the `values.yaml` file with your environment-specific configurations
3. Install the chart:

```bash
helm install vlo-services .
```

Or install to a specific namespace:

```bash
helm install vlo-services . --namespace vlo --create-namespace
```

## Configuration

### Global Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `global.imageRegistry` | Docker registry for images | `nexus.osdev.cloud/repository/docker_registry` |
| `global.pullPolicy` | Image pull policy | `Always` |
| `global.namespace` | Kubernetes namespace | `vlo` |

### Common Configuration

All services share common configuration for external dependencies:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `commonConfig.database.host` | PostgreSQL host | `192.168.24.101` |
| `commonConfig.database.port` | PostgreSQL port | `5432` |
| `commonConfig.database.username` | PostgreSQL username | `postgres` |
| `commonConfig.database.password` | PostgreSQL password | `Haha123` |
| `commonConfig.kafka.bootstrapServers` | Kafka brokers | `192.168.24.101:9092` |
| `commonConfig.redis.host` | Redis host | `192.168.24.101` |
| `commonConfig.redis.port` | Redis port | `6379` |

### Service-Specific Configuration

Each service can be individually enabled/disabled and configured:

```yaml
vloCmsService:
  enabled: true
  name: vlo-cms-svc
  image:
    repository: vlo-cms-svc
    tag: latest
  service:
    type: ClusterIP
    port: 8080
    nodePort: 30604  # Only used if type is NodePort
  resources:
    requests:
      memory: "256Mi"
      cpu: "250m"
    limits:
      memory: "512Mi"
      cpu: "500m"
```

## Service Details

### VLO CMS Service
- **Port**: 8080
- **Context Path**: `/cms`
- **Database**: `vlo_cms`
- **Features**: Content management, Email via Kafka

### VLO Contact Service  
- **Port**: 8080
- **Context Path**: `/contacts`
- **Database**: `vlo_contact`
- **Features**: Contact management, Redis caching, MinIO file storage

### VLO Hit Rate Service
- **Port**: 8080
- **Database**: `true_user`
- **Features**: Analytics, Ory integration for auth

### VLO Logging Service
- **Port**: 8080
- **Database**: `vlo_logging`
- **Features**: Centralized logging, Kafka consumer

### VLO Search Service
- **Port**: 8080
- **Database**: `vlo_contact`
- **Features**: Search functionality, Redis integration

### VLO Spam Evaluator Service
- **Port**: 8080
- **Database**: `vlo_spam_evaluator`
- **Features**: Spam detection and evaluation

### VLO CDC Service
- **Port**: 8080
- **Database**: `vlo_contact`
- **Features**: Change Data Capture, Redis Stack, Kafka consumer

## Exposed Services

By default, services are exposed as ClusterIP. To expose externally:

1. **NodePort**: Change service type to `NodePort` in values.yaml
2. **Ingress**: Enable ingress for specific services and configure your ingress controller

## Health Checks

All services include:
- **Liveness Probe**: Checks if service is running
- **Readiness Probe**: Checks if service is ready to accept traffic
- **Health Endpoint**: `/actuator/health` for Spring Boot services, `/health` for Go services

## Monitoring

Services expose Prometheus metrics at `/actuator/prometheus` endpoint.

## Upgrading

```bash
helm upgrade vlo-services .
```

## Uninstalling

```bash
helm uninstall vlo-services
```

## Troubleshooting

1. **Check pod status**: `kubectl get pods -n vlo`
2. **Check logs**: `kubectl logs -f deployment/vlo-cms-svc -n vlo`
3. **Check configuration**: `kubectl describe configmap vlo-common-config -n vlo`
4. **Check secrets**: `kubectl get secret vlo-secrets -n vlo`

## Database Setup

Ensure the following databases exist in your PostgreSQL instance:
- `vlo_cms`
- `vlo_contact`
- `vlo_logging`
- `vlo_spam_evaluator`
- `true_user`

## Development

To modify the chart:
1. Update templates in `templates/` directory
2. Update configuration in `values.yaml`
3. Test with `helm template .` or `helm install --dry-run`
4. Validate with `helm lint .` 