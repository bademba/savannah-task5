<<<<<<< HEAD
# savannah-task5
Infrastructure as code (IaC)
=======
# Savannah Azure Infrastructure

Independent Terraform repository for the Savannah PHP/MySQL helpdesk application. This repository is a sibling of the application repository and does not contain or modify its source.

## Design

This learning environment adapts the architecture from the project history to the actual application stack:

- Existing Azure resource group, with this Terraform service principal assigned the built-in Contributor role at that resource-group scope.
- VNet 10.0.0.0/16 with edge 10.0.1.0/24, application 10.0.2.0/24, and delegated MySQL 10.0.3.0/24 subnets.
- Public Nginx reverse-proxy VM with a static IP; SSH is restricted to the configured administrator CIDR.
- Private Docker host VM with no public IP. Only the edge subnet can reach SSH and application port 25601.
- Azure Database for MySQL Flexible Server with VNet integration, private DNS, no public access, and a private helpdesk database.
- NAT Gateway for application subnet egress.
- Storage account, private blob container, private endpoint, and private DNS.
- Nginx access and error logs include timestamps, and Docker container logs use the rotating json-file driver. The Nginx VM starts with a self-signed TLS certificate for learning; replace it with a trusted certificate before real use.

The app is PHP/MySQL, so MySQL is used instead of the PostgreSQL in the earlier generic plan. The app VM is prepared with Docker, but this Terraform project does not build or publish an application image. Publish the app image to a registry the VM can reach, then deploy it on the private VM. The edge Nginx forwards HTTPS scheme information; the application currently decides its Secure session-cookie flag from the backend HTTPS variable, so configure the app container to trust the edge proxy or use TLS from proxy to app before production use.

## Prerequisites

1. Create the resource group manually in South Africa North, for example terraform-infrastructure-rg.
2. Assign the service principal the built-in role named exactly Contributor, scoped to that resource group. Its role ID is b24988ac-6180-42a0-ab88-20f7382dd24c. This role can manage resources but cannot create Azure RBAC assignments.
3. Ensure Microsoft.Network, Microsoft.Compute, Microsoft.DBforMySQL, and Microsoft.Storage resource providers are registered in the subscription. The provider is configured not to attempt subscription-wide registration.
4. Install Terraform 1.5 or newer and use the exported ARM_CLIENT_ID, ARM_CLIENT_SECRET, ARM_SUBSCRIPTION_ID, and ARM_TENANT_ID variables for service-principal authentication.
5. Generate an SSH key pair if needed. Only the public key is supplied to Terraform.

The configuration reads the existing resource group; it does not create or delete it. It does not create role assignments.

## Configure

Copy terraform.tfvars.example to terraform.tfvars and set:

- Existing resource group name and region.
- A unique lower-case MySQL server name and storage account name.
- Your SSH public key and current public IP in CIDR form, such as x.x.x.x/32.
- A strong MySQL administrator password.

The example tfvars file is a template only. Never commit terraform.tfvars, Terraform state, private SSH keys, or service-principal credentials. Terraform state contains the MySQL administrator password; use encrypted, access-controlled remote state for shared or production environments. The .gitignore excludes local state and tfvars.

## Terraform workflow

Run these commands from this directory:

    terraform init
    terraform fmt -recursive
    terraform validate
    terraform plan -out=learning.tfplan
    terraform apply learning.tfplan

Review the plan carefully before applying. Azure NAT Gateway, virtual machines, public IPs, managed MySQL, and private endpoints incur charges. Stop or destroy learning resources when they are no longer needed. To remove resources managed here, run terraform destroy; the pre-existing resource group is not managed by this configuration.

## Application deployment

The app VM address is available as output app_private_ip. Connect through the edge VM using output ssh_app_command. The app VM is restricted to SSH from the edge subnet and has Docker installed. Deploy a published application image so it listens on port 25601, then expose it only to the edge VM. Configure the app's database settings with the private MySQL FQDN from output mysql_fqdn, port 3306, and database helpdesk. Store deployment secrets on the VM or in a secret manager; do not add them to Terraform source or committed tfvars.

The edge VM redirects HTTP to HTTPS and reverse-proxies to the app VM. Its initial certificate is self-signed, so browsers show a certificate warning until a trusted certificate is installed.

## Repository scope

This repository provisions infrastructure only. It leaves the application repository and its Git history untouched. No Terraform apply is run automatically.

The private app VM has a system-assigned managed identity for future service-to-service authentication. This configuration does not create Azure RBAC role assignments because the scoped Contributor identity cannot create them. If the app later reads blobs, have an authorized administrator grant Storage Blob Data Contributor at the narrowest required storage scope.
>>>>>>> 706ca27 (Infrastructure provisioning)
