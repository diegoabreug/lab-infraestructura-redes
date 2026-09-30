# Infrastructure as Code Lab: Terraform + Ansible on AWS

Provisions a web server on AWS with **Terraform** and configures it with **Ansible**, from an empty account to a live Nginx page with no manual clicks.

## What it does

1. **Terraform** (`main.tf`) creates:
   - A **security group** allowing HTTP (80) from anywhere and SSH (22) **only from your IP**
   - An **EC2 instance** (Ubuntu 22.04, `t2.micro`, free tier) with a public IP
   - An **output** with the server's public IP
2. **Ansible** (`playbook.yml` + `hosts.ini`) connects over SSH and:
   - Updates apt and installs **Nginx**
   - Starts and enables the Nginx service
   - Deploys a custom `index.html`

```
terraform apply ──► AWS: security group + EC2 ──► public IP
                                                   │
ansible-playbook ──► SSH ──► apt + nginx + index.html ──► http://<public-ip>
```

## Tech stack

- Terraform (AWS provider)
- Ansible
- AWS EC2, security groups
- Ubuntu 22.04, Nginx

## Usage

Prerequisites: an AWS account with credentials configured (`aws configure`), an EC2 key pair, Terraform and Ansible.

```bash
# 1. Provision (replace with your public IP)
terraform init
terraform apply -var="ssh_allowed_cidr=203.0.113.10/32"

# 2. Put the output IP and your key path in hosts.ini, then configure
ansible-playbook -i hosts.ini playbook.yml

# 3. Open http://<public-ip> in the browser

# 4. Clean up to avoid charges
terraform destroy -var="ssh_allowed_cidr=203.0.113.10/32"
```

## Security notes

- SSH is restricted to the CIDR you pass in `ssh_allowed_cidr` instead of `0.0.0.0/0`.
- Terraform state and `.tfvars` files are git-ignored because they can contain sensitive values.

## Author

**Diego Abreu** · [GitHub](https://github.com/diegoabreug)
