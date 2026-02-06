# Enterprise Kubernetes Platform 🚀

[![Kubernetes](https://img.shields.io/badge/kubernetes-v1.28-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Azure AKS](https://img.shields.io/badge/Azure_AKS-0078D4?logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/en-us/products/kubernetes-service)
[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![ArgoCD](https://img.shields.io/badge/ArgoCD-EF7B4D?logo=argo&logoColor=white)](https://argoproj.github.io/cd/)

A production-ready, multi-cluster Kubernetes platform built on Azure AKS with GitOps-based deployments, auto-scaling, and enterprise-grade security.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      Azure Traffic Manager                       │
└─────────────────────────┬───────────────────────────────────────┘
                          │
          ┌───────────────┼───────────────┐
          ▼               ▼               ▼
    ┌──────────┐    ┌──────────┐    ┌──────────┐
    │  AKS     │    │  AKS     │    │  AKS     │
    │ Cluster 1│    │ Cluster 2│    │ Cluster 3│
    │  (Dev)   │    │ (Staging)│    │  (Prod)  │
    └──────────┘    └──────────┘    └──────────┘
          │               │               │
          └───────────────┼───────────────┘
                          ▼
                   ┌─────────────┐
                   │   ArgoCD    │
                   │  (GitOps)   │
                   └─────────────┘
```

## ✨ Features

- **Multi-Cluster Architecture**: Dev, Staging, and Production environments
- **GitOps Deployments**: ArgoCD for declarative, version-controlled deployments
- **Auto-Scaling**: Cluster Autoscaler + HPA for dynamic scaling
- **RBAC**: Fine-grained access control with Azure AD integration
- **Network Policies**: Calico-based network segmentation
- **Secrets Management**: Azure Key Vault integration with CSI driver
- **Monitoring**: Prometheus + Grafana stack pre-configured
- **Cost Optimization**: Spot instances for non-critical workloads

## 📁 Project Structure

```
├── terraform/
│   ├── modules/
│   │   ├── aks-cluster/
│   │   ├── networking/
│   │   ├── key-vault/
│   │   └── monitoring/
│   ├── environments/
│   │   ├── dev/
│   │   ├── staging/
│   │   └── prod/
│   └── main.tf
├── argocd/
│   ├── applications/
│   ├── projects/
│   └── app-of-apps.yaml
├── helm-charts/
│   ├── base/
│   └── overlays/
├── policies/
│   ├── network-policies/
│   └── opa-gatekeeper/
└── docs/
```

## 🚀 Quick Start

### Prerequisites

- Azure CLI
- Terraform >= 1.5
- kubectl
- Helm 3.x
- ArgoCD CLI

### Deployment

```bash
# Clone the repository
git clone https://github.com/SanjaySundarMurthy/enterprise-k8s-platform.git
cd enterprise-k8s-platform

# Initialize Terraform
cd terraform/environments/dev
terraform init

# Plan and apply
terraform plan -out=tfplan
terraform apply tfplan

# Configure kubectl
az aks get-credentials --resource-group rg-k8s-dev --name aks-dev-cluster

# Bootstrap ArgoCD
kubectl apply -k argocd/
```

## 🔧 Configuration

### Cluster Configuration

```hcl
# terraform/environments/prod/main.tf
module "aks_cluster" {
  source = "../../modules/aks-cluster"
  
  cluster_name        = "aks-prod-cluster"
  kubernetes_version  = "1.28"
  node_count          = 5
  node_size           = "Standard_D4s_v3"
  enable_auto_scaling = true
  min_nodes           = 3
  max_nodes           = 20
  
  # Enable advanced features
  enable_azure_policy    = true
  enable_key_vault_csi   = true
  enable_workload_identity = true
}
```

### ArgoCD Application

```yaml
# argocd/applications/app-of-apps.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: app-of-apps
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/SanjaySundarMurthy/enterprise-k8s-platform.git
    targetRevision: main
    path: argocd/applications
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

## 📊 Monitoring & Observability

The platform includes a pre-configured observability stack:

- **Prometheus**: Metrics collection and alerting
- **Grafana**: Visualization dashboards
- **Loki**: Log aggregation
- **Jaeger**: Distributed tracing

Access Grafana:
```bash
kubectl port-forward svc/grafana 3000:80 -n monitoring
```

## 🔐 Security

- Azure AD integration for authentication
- Managed Identity for workloads
- Network policies for pod-to-pod communication
- Pod Security Standards enforcement
- Image scanning with Trivy

## 📈 Cost Optimization

- Spot instances for dev/staging environments
- Node auto-shutdown for non-production clusters
- Resource quotas and limit ranges
- Cluster autoscaler with scale-to-zero

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Sanjay S**
- Senior DevOps Engineer
- [LinkedIn](https://www.linkedin.com/in/sanjay-s-094586160/)
- [GitHub](https://github.com/SanjaySundarMurthy)
