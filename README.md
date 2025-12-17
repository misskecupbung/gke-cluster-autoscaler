# GKE Cluster with Cluster Autoscaler

This Terraform configuration creates a GKE Standard cluster with Cluster Autoscaler enabled.

## Features

- **GKE Standard Cluster**: Zonal cluster with VPC-native networking
- **Cluster Autoscaler**: Automatically scales nodes based on workload demands
- **VPC Network**: Dedicated VPC with subnet and secondary ranges for pods/services
- **Workload Identity**: Enabled for secure workload authentication
- **Shielded Nodes**: Secure boot and integrity monitoring enabled

## Architecture

## Prerequisites

1. [Terraform](https://www.terraform.io/downloads.html) >= 1.0
2. [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
3. A GCP project with billing enabled
4. Required APIs enabled:
   - Kubernetes Engine API
   - Compute Engine API

## Setup

### 1. Set Environment Variables

Make sure you have a Google Cloud project and billing is enabled.

Set your `PROJECT_ID` and `REGION` environment variables:

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-central1
echo "Project: $PROJECT_ID, Region: $REGION"
```

### 2. Enable Required APIs

```bash
gcloud services enable container.googleapis.com
gcloud services enable compute.googleapis.com
```

### 3. Configure Remote State (Optional)

Create a GCS bucket to store Terraform state:

```bash
gsutil mb -p $PROJECT_ID -l $REGION gs://${PROJECT_ID}-terraform-state
gsutil versioning set on gs://${PROJECT_ID}-terraform-state
```

Then uncomment and update the backend configuration in `backend.tf` with your actual bucket name:

```hcl
terraform {
  backend "gcs" {
    bucket = "your-project-id-terraform-state"  # Replace with your bucket name
    prefix = "gke-cluster-autoscaler"
  }
}
```

## Usage

### 1. Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your project details (use `echo $PROJECT_ID` to get your project ID):

```hcl
project_id = "your-gcp-project-id"  # Replace with your actual project ID
region     = "us-central1"
zone       = "us-central1-a"
```

### 2. Initialize Terraform

```bash
terraform init
```

> **Note:** If you configured a remote backend in `backend.tf`, Terraform will automatically configure the GCS backend during init. If you're migrating from local to remote state, run `terraform init -migrate-state`.

### 3. Plan and Apply

```bash
terraform plan
terraform apply
```

### 4. Get Cluster Credentials

```bash
gcloud container clusters get-credentials gke-autoscaler-demo \
  --zone us-central1-a \
  --project $PROJECT_ID
```

## Testing Cluster Autoscaler

Deploy a sample workload to test autoscaling:

```yaml
# test-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-autoscale-test
spec:
  replicas: 20
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        resources:
          requests:
            cpu: "500m"
            memory: "512Mi"
```

Apply the deployment:

```bash
kubectl apply -f test-deployment.yaml
```

Watch the nodes scale up:

```bash
kubectl get nodes -w
```

Scale down to test scale-in:

```bash
kubectl scale deployment nginx-autoscale-test --replicas=1
```

## Autoscaler Configuration

| Parameter | Default | Description |
|-----------|---------|-------------|
| `min_node_count` | 1 | Minimum number of nodes |
| `max_node_count` | 5 | Maximum number of nodes |
| `initial_node_count` | 1 | Initial nodes when created |
| `location_policy` | BALANCED | How nodes are distributed |

## Cleanup

```bash
terraform destroy
```

## Cost Estimation

- **GKE Cluster Management Fee**: $0.10/hour (~$73/month)
- **Node Costs**: Depends on machine type and count
  - e2-medium: ~$24/month per node
- **Network**: Egress charges may apply

## Troubleshooting

### Check Autoscaler Status

```bash
kubectl describe configmap cluster-autoscaler-status -n kube-system
```

### View Autoscaler Logs

```bash
kubectl logs -l app=cluster-autoscaler -n kube-system
```

### Check Node Pool Status

```bash
gcloud container node-pools describe gke-autoscaler-demo-node-pool \
  --cluster=gke-autoscaler-demo \
  --zone=us-central1-a
```

## References

- [GKE Cluster Autoscaler Documentation](https://cloud.google.com/kubernetes-engine/docs/concepts/cluster-autoscaler)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
