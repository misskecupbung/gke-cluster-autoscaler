# GKE Cluster with Cluster Autoscaler

This Terraform configuration creates a GKE Standard cluster with Cluster Autoscaler enabled.

## Features

- **GKE Standard Cluster**: Zonal cluster with VPC-native networking
- **Cluster Autoscaler**: Automatically scales nodes based on workload demands
- **VPC Network**: Dedicated VPC with subnet and secondary ranges for pods/services
- **Workload Identity**: Enabled for secure workload authentication
- **Shielded Nodes**: Secure boot and integrity monitoring enabled

## Architecture

## Resources Created

| Resource | Type | Description |
|----------|------|-------------|
| `google_compute_network.vpc` | VPC Network | Custom VPC for the GKE cluster |
| `google_compute_subnetwork.subnet` | Subnet | Subnet with secondary ranges for pods and services |
| `google_container_cluster.primary` | GKE Cluster | GKE Standard cluster with Workload Identity |
| `google_container_node_pool.primary_nodes` | Node Pool | Node pool with Cluster Autoscaler enabled (min: 1, max: 5) |

## Prerequisites

1. [Terraform](https://www.terraform.io/downloads.html) >= 1.0
2. [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
3. A GCP project with billing enabled
4. Required APIs enabled:
   - Kubernetes Engine API
   - Compute Engine API

## Setup

### 1. Authenticate with Google Cloud

```bash
gcloud auth login
gcloud auth application-default login
```

### 2. Set Environment Variables

Make sure you have a Google Cloud project and billing is enabled.

Set your `PROJECT_ID` and `REGION` environment variables:

```bash
PROJECT_ID=your-project-id
REGION=us-central1
gcloud config set project $PROJECT_ID
gcloud config set compute/region $REGION
```

### 3. Enable Required APIs

```bash
gcloud services enable container.googleapis.com \
                       compute.googleapis.com
```

### 4. Configure Remote State (Optional)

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
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

### 4. Get Cluster Credentials

```bash
gcloud container clusters get-credentials gke-autoscaler-demo \
  --zone us-central1-a \
  --project $PROJECT_ID
```

### 5. Check Node Pool Status

```bash
gcloud container node-pools describe gke-autoscaler-demo-node-pool \
  --cluster=gke-autoscaler-demo \
  --zone=us-central1-a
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
terraform destroy -var-file="terraform.tfvars"
```

If you created a GCS bucket for remote state, delete it:

```bash
gsutil rm -r gs://${PROJECT_ID}-terraform-state
```

## References

- [GKE Cluster Autoscaler Documentation](https://cloud.google.com/kubernetes-engine/docs/concepts/cluster-autoscaler)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
