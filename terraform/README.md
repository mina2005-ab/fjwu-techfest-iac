# Automated Event Web Infrastructure (FJWU Tech Fest)

## Architecture Overview
This repository automates the deployment and configuration of a load-balanced web infrastructure on AWS (`ap-south-1`) using **Terraform** (Infrastructure as Code) and **Ansible** (Configuration Management).

## Key Architectural Decisions
1. **Network Design (`10.0.0.0/16`):** Created a custom VPC with two public subnets (`10.0.1.0/24` in `ap-south-1a` and `10.0.2.0/24` in `ap-south-1b`) connected via an Internet Gateway. Using two different Availability Zones ensures high availability and meets AWS Application Load Balancer requirements.
2. **Web Server & Templating:** Deployed **Nginx** on Ubuntu 22.04 EC2 instances because it is lightweight and fast. Used Ansible's `template` module with a Jinja2 file (`index.html.j2`) to dynamically inject `{{ ansible_hostname }}` so traffic distribution across servers can be verified.
3. **Security & Cost Optimization:**
   - Restricted SSH (port 22) strictly to the administrator's IP while opening HTTP (port 80) publicly.
   - Configured `.gitignore` to prevent `.terraform/`, `*.tfstate`, and `*.pem` keys from being pushed to GitHub.
   - Stored Terraform state remotely in an AWS S3 bucket (`fjwu-techfest-tfstate-minahil2026`).
   - Used free-tier eligible `t2.micro` instances and implemented `terraform destroy` for post-event teardown.
4. **Open-Ended Feature (CI/CD Validation):** Added a **GitHub Actions** workflow (`.github/workflows/terraform.yml`) that automatically runs `terraform fmt -check` and `terraform validate` on every push to `main`.
