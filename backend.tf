# Backend configuration for Terraform state storage
# Uncomment and configure the backend block to store state in GCS

terraform {
  backend "gcs" {
    bucket = "static-mediator-481508-q0-terraform-state"
    prefix = "gke-cluster-autoscaler"
  }
}

# To create the GCS bucket for state storage, run:
# gsutil mb -p $PROJECT_ID -l $REGION gs://your-terraform-state-bucket
# gsutil versioning set on gs://your-terraform-state-bucket
