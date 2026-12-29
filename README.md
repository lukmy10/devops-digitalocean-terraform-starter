# DevOps DigitalOcean Terraform Starter

A minimal, production-ready Terraform boilerplate for provisioning an Ubuntu Linux Droplet on **DigitalOcean** with automated SSH key registration, Cloud Firewalling (SSH-only), and instant SSH access.

## Architecture Overview

This template provisions an isolated, ready-to-use Ubuntu compute instance on DigitalOcean with perimeter firewalling configured out of the box:

- **SSH Key Registration (`digitalocean_ssh_key`):** Uploads your local public SSH key directly into your DigitalOcean account and attaches it to the instance.
- **Compute (`digitalocean_droplet`):** Ubuntu 24.04 LTS x64 Droplet (`s-1vcpu-2gb` in `fra1`) with monitoring enabled and root SSH key authentication (`root`).
- **Cloud Firewall (`digitalocean_firewall`):** Explicit stateful inbound rule allowing TCP port `22` (SSH) and unrestricted outbound traffic attached directly to the Droplet.

## Repository Structure

```text
devops-digitalocean-terraform-starter/
├── .gitignore
├── LICENSE
├── README.md
└── terraform/
    ├── main.tf
    └── vars.auto.tfvars.example
```

## Prerequisites & DigitalOcean Setup

Before running Terraform, you need an active DigitalOcean account and a **Personal Access Token** with Read/Write permissions:

### 1. Generate a Personal Access Token
1. Log in to the [DigitalOcean Control Panel](https://digitalocean.com).
2. In the left sidebar, click **API** (under *Account*).
3. Under the **My Tokens** tab, click **Generate New Token**.
4. Enter a token name (e.g., `terraform-starter`), select **Full Access** (or custom **Read + Write** scopes for Droplets, SSH Keys, and Firewalls), and click **Generate Token**.
5. Immediately copy the generated token (`digitalocean_token`), as it will not be shown again.

### 2. Prepare a Local SSH Key Pair
If you do not already have an Ed25519 SSH key pair on your machine, generate one:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519
```

## Usage

### 1. Configure Variables
Navigate to the `terraform/` directory and create your local `vars.auto.tfvars` file from the template:

```bash
cd terraform
cp vars.auto.tfvars.example vars.auto.tfvars
```

Populate `vars.auto.tfvars` with your API token and SSH public key path:

```hcl
digitalocean_token = "YOUR_DIGITALOCEAN_API_TOKEN"
region             = "lon1"
vm_size            = "s-1vcpu-2gb"
image              = "ubuntu-22-04-x64"
public_key         = "~/.ssh/id_ed25519.pub"
```

> **Note on Regions, Sizes & Images:** The default configuration deploys an `s-1vcpu-2gb` Droplet running `ubuntu-24-04-x64` in `lon1` (London). You can customize `region` (e.g., `ams3`, `fra1`, `nyc1`), `size`, or `image` directly in `vars.auto.tfvars` to fit your workload.

### 2. Deploy Infrastructure
Initialize Terraform and apply the configuration:

```bash
terraform init
terraform apply -auto-approve
```

Once complete, Terraform will output the ready-to-use SSH connection command:

```bash
ssh root@<PUBLIC_IP_ADDRESS>
```

### 3. Teardown
To remove all provisioned resources and avoid ongoing charges:

```bash
terraform destroy -auto-approve
```

## License

Open-source under the Apache License 2.0.

