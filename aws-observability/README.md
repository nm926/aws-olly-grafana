# AWS Observability Project

This project sets up AWS Managed Grafana with CloudWatch monitoring, custom dashboards, and automated alert notifications.

## Project Structure

```
aws-observability/
├── terraform/
│   ├── main.tf                 # Main Terraform configuration
│   ├── variables.tf            # Variable definitions
│   ├── outputs.tf              # Output definitions
│   ├── grafana.tf              # AWS Managed Grafana resources
│   ├── cloudwatch.tf           # CloudWatch metrics & alarms
│   ├── sns.tf                  # SNS topic for notifications
│   ├── iam.tf                  # IAM roles and policies
│   └── dashboards/
│       ├── cloudwatch-dashboard.json
│       └── grafana-dashboard.json
├── github-actions/
│   └── workflows/
│       └── deploy-observability.yml
├── cloudformation/
│   └── grafana-plugins.yaml    # Custom resource for plugins
└── README.md
```

## Prerequisites

- AWS Account
- Terraform >= 1.0
- AWS CLI configured
- GitHub repository for CI/CD

## Usage

1. Initialize Terraform:
   ```bash
   cd terraform
   terraform init
   ```

2. Plan the changes:
   ```bash
   terraform plan
   ```

3. Apply the configuration:
   ```bash
   terraform apply
   ```

## GitHub Actions

The pipeline automatically deploys:
- Dashboard configurations
- Alert rules
- Notification templates

See [github-actions/workflows/deploy-observability.yml](github-actions/workflows/deploy-observability.yml)