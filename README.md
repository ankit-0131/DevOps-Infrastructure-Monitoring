# DevOps Infrastructure Automation and Monitoring System

## Project Overview

The DevOps Infrastructure Automation and Monitoring System
is a local infrastructure management solution designed to
automate infrastructure provisioning, container deployment,
service configuration, and availability monitoring.

The project integrates Terraform, Ansible, Docker, and Nagios
Core to demonstrate practical DevOps principles, including
Infrastructure as Code (IaC), configuration management,
containerization, persistent storage, and service monitoring.

The system monitors Nginx and MySQL services, detects service
failures, and supports administrator-triggered automated
recovery through Ansible.

---

## Objectives

- Automate infrastructure provisioning using Terraform.
- Automate service deployment using Ansible.
- Deploy isolated services using Docker containers.
- Monitor service availability using Nagios Core.
- Detect service failures and recovery.
- Maintain persistent database storage.
- Secure credentials using Ansible Vault.
- Reduce manual infrastructure configuration.
- Demonstrate repeatable infrastructure deployment.

---

## Technology Stack

| Technology | Purpose |
|------------|---------|
| Terraform | Infrastructure as Code |
| Ansible | Configuration management and automation |
| Docker | Containerization |
| Nagios Core | Infrastructure and service monitoring |
| Nginx | Web server |
| MySQL | Database server |
| Ansible Vault | Credential encryption |
| Ubuntu | Linux execution environment |
| WSL 2 | Linux environment on Windows |
| Git and GitHub | Version control |

---

## System Architecture

```mermaid
flowchart TD
    A[Administrator] --> B[Terraform]
    A --> C[Ansible]

    B --> D[Docker Network]
    B --> E[Persistent MySQL Volume]

    C --> F[Nginx Container]
    C --> G[MySQL Container]
    C --> H[Nagios Container]

    D --- F
    D --- G
    D --- H

    H -->|HTTP Check| F
    H -->|TCP Check| G

    G --- E

    H --> I[Monitoring Dashboard]
```

### Architecture Components

#### Terraform

Terraform provisions the infrastructure resources
required by the system:

- Docker bridge network: devops-network
- Persistent Docker volume: mysql_data

#### Ansible

Ansible automates the deployment and configuration of:

- Nginx web server
- MySQL database server
- Nagios monitoring server
- Custom Nagios monitoring configuration
- Configuration permission handling
- Configuration validation

#### Docker

Docker provides isolated environments for all three
services. The containers communicate through a shared
Docker network.

#### Nagios Core

Nagios continuously performs scheduled availability
checks against Nginx and MySQL and displays their
current status through a centralized dashboard.

---

## Key Features

### Infrastructure as Code

- Automated Docker network provisioning.
- Automated persistent volume provisioning.
- Declarative infrastructure configuration.
- Infrastructure consistency verification.
- Repeatable resource provisioning.

### Configuration Management

- Role-based Ansible architecture.
- Automated container deployment.
- Centralized service configuration.
- Encrypted credential management.
- Automated Nagios permission handling.
- Nagios configuration validation.
- Conditional Nagios restart.

### Containerization

- Isolated Docker containers.
- Shared internal Docker network.
- Container restart policies.
- Persistent database storage.
- Restricted local port exposure.

### Service Monitoring

- Nginx HTTP availability monitoring.
- MySQL TCP connectivity monitoring.
- Custom Nagios monitoring commands.
- Custom host groups.
- Custom service groups.
- Centralized monitoring dashboard.
- Scheduled service health checks.

### Failure and Recovery

- Service failure detection.
- Host availability monitoring.
- Service recovery detection.
- Administrator-triggered recovery using Ansible.

### Security

- Ansible Vault encrypted credentials.
- Localhost-only access to published web ports.
- MySQL port not published to the host.
- Sensitive files excluded from version control.

---

## Project Structure

```text
monitoring-project/
|
|-- README.md
|-- .gitignore
|
|-- terraform/
|   |-- main.tf
|   |-- providers.tf
|   |-- variables.tf
|   |-- outputs.tf
|   |-- terraform.tfvars.example
|   |-- .terraform.lock.hcl
|
|-- ansible/
|   |-- ansible.cfg
|   |-- inventory.ini
|   |-- playbook.yml
|   |
|   |-- group_vars/
|   |   |-- all.yml.example
|   |
|   |-- roles/
|       |-- nginx/
|       |   |-- tasks/main.yml
|       |
|       |-- mysql/
|       |   |-- tasks/main.yml
|       |
|       |-- nagios/
|           |-- tasks/main.yml
|
|-- monitoring/
|   |-- README.md
|   |-- service-checks/
|       |-- devops-services.cfg
|
|-- docs/
|   |-- architecture.md
|   |-- testing.md
|
|-- screenshots/
    |-- README.md
```

Generated configuration files, encrypted credentials,
Terraform state files, and local backups are excluded
from the public repository.

---

## Service Configuration

| Service | Docker Image | Host Port |
|---------|--------------|-----------|
| Nginx | nginx:stable-alpine | 8080 |
| MySQL | mysql:8.4 | Internal only |
| Nagios | manios/nagios:4.5.14 | 8081 |

### Docker Network

- Network name: devops-network
- Network driver: bridge

### Persistent Storage

- Volume name: mysql_data
- Mount location: /var/lib/mysql
- Database name: devops_db

### Nagios Monitoring

| Host | Monitoring Check | Internal Port |
|------|------------------|---------------|
| Nginx | HTTP Availability | 80 |
| MySQL | MySQL Connectivity | 3306 |

Monitoring configuration:

- Check interval: 1 minute
- Retry interval: 1 minute
- Maximum check attempts: 2
- Custom host group: devops-servers
- Custom service group: devops-services

---

## Prerequisites

The following tools must be installed:

- Ubuntu or Ubuntu through WSL 2
- Docker Engine or Docker Desktop with WSL integration
- Terraform
- Python 3
- Ansible
- Git

Verify the installations:

```bash
docker --version
terraform version
ansible --version
python3 --version
git --version
```

---

## Installation and Deployment

### Step 1: Clone the Repository

```bash
git clone https://github.com/ankit-0131/DevOps-Infrastructure-Monitoring.git

cd DevOps-Infrastructure-Monitoring
```

Replace YOUR_USERNAME with the repository owner's
GitHub username.

### Step 2: Configure Python Environment

```bash
python3 -m venv ~/devops-env

source ~/devops-env/bin/activate

pip install ansible docker requests
```

Install the required Ansible Docker collection:

```bash
ansible-galaxy collection install community.docker
```

### Step 3: Provision Infrastructure

Navigate to the Terraform directory:

```bash
cd terraform
```

Initialize Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Generate an execution plan:

```bash
terraform plan -out=tfplan
```

Apply the infrastructure:

```bash
terraform apply tfplan
```

Terraform creates the Docker network and persistent
MySQL volume.

Verify the resources:

```bash
docker network ls

docker volume ls
```

### Step 4: Configure Ansible Vault

Navigate to the Ansible directory:

```bash
cd ../ansible
```

Create the credentials file:

```bash
cp group_vars/all.yml.example group_vars/all.yml

chmod 600 group_vars/all.yml

nano group_vars/all.yml
```

Configure the required credentials:

```yaml
mysql_root_password: "YOUR_MYSQL_PASSWORD"
nagios_admin_password: "YOUR_NAGIOS_PASSWORD"
```

Replace the placeholders with strong passwords.

Encrypt the credentials:

```bash
ansible-vault encrypt group_vars/all.yml
```

Never commit the actual credentials file.

### Step 5: Deploy Services

Execute the Ansible playbook:

```bash
ansible-playbook playbook.yml --ask-vault-pass -K
```

The playbook performs:

1. Nginx container deployment.
2. MySQL container deployment.
3. Nagios container deployment.
4. Nagios configuration availability checks.
5. Configuration permission handling.
6. Custom monitoring configuration.
7. Monitoring configuration validation.
8. Conditional Nagios restart.

Verify all containers:

```bash
docker ps
```

---

## Accessing the Services

### Nginx Web Server

Open:

http://127.0.0.1:8080

Verify HTTP availability:

```bash
curl -I http://127.0.0.1:8080
```

### Nagios Monitoring Dashboard

Open:

http://127.0.0.1:8081/nagios/

Username:

nagiosadmin

Use your configured Nagios administrator password.

### Dedicated DevOps Dashboard

Open:

http://127.0.0.1:8081/nagios/cgi-bin/status.cgi?servicegroup=devops-services&style=detail

The dashboard displays the availability of Nginx and
MySQL services.

### MySQL Database

Connect using:

```bash
docker exec -it mysql mysql -u root -p
```

View the available databases:

```sql
SHOW DATABASES;

USE devops_db;

SHOW TABLES;
```

---

## Monitoring Workflow

```mermaid
flowchart TD
    A[Nagios Scheduler] --> B[Execute Monitoring Plugins]
    B --> C{Service Available?}

    C -->|Yes| D[OK Status]
    C -->|No| E[Failure Status]

    E --> F[Retry Monitoring Check]
    F --> G[Update Dashboard]

    G --> H[Administrator Intervention]
    H --> I[Execute Ansible Playbook]
    I --> J[Restore Service]
    J --> B
```

### Nagios Service States

| State | Description |
|-------|-------------|
| OK | Service is functioning normally |
| WARNING | Service has a potential issue |
| CRITICAL | Service has a serious failure |
| UNKNOWN | Service status cannot be determined |
| PENDING | Initial monitoring check is pending |

---

## Failure and Recovery Testing

### Nginx Failure Simulation

```bash
docker stop nginx
```

Nagios detects that the Nginx service is unavailable.

Depending on hostname resolution, the service may
report CRITICAL or UNKNOWN.

Recover the service:

```bash
docker start nginx
```

Nagios detects service recovery during subsequent
scheduled monitoring checks.

### MySQL Failure Simulation

```bash
docker stop mysql
```

Nagios detects the MySQL connectivity failure.

Recover the database:

```bash
docker start mysql
```

Verify database connectivity:

```bash
docker exec nagios /opt/nagios/libexec/check_tcp -H mysql -p 3306
```

### Ansible-Driven Recovery

Stop the Nginx container:

```bash
docker stop nginx
```

Execute the Ansible playbook:

```bash
cd ~/monitoring-project/ansible

ansible-playbook playbook.yml --ask-vault-pass -K
```

Ansible restores the stopped container to its desired
running state.

This is administrator-triggered automated recovery,
not autonomous self-healing.

---

## Database Persistence

MySQL database files are stored inside the
Terraform-managed Docker volume named mysql_data.

This allows database records to remain available
after a container restart.

Verify volume attachment:

```bash
docker inspect mysql --format '{{range .Mounts}}{{println .Name .Destination}}{{end}}'
```

Restart MySQL:

```bash
docker restart mysql
```

Verify previously inserted database records after
the server becomes ready.

---

## Infrastructure Validation

### Terraform Validation

```bash
cd terraform

terraform fmt -check

terraform validate

terraform plan
```

The desired result is a valid configuration with
no unexpected infrastructure changes.

### Ansible Validation

```bash
cd ansible

ansible-playbook playbook.yml --syntax-check --ask-vault-pass

ansible-playbook playbook.yml --ask-vault-pass -K
```

A successful deployment reports zero failed and
zero unreachable hosts.

Repeated executions are intended to avoid unnecessary
configuration changes.

### Nagios Validation

```bash
docker exec nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
```

Expected result:

```text
Total Errors: 0
```

### Nginx Monitoring Plugin

```bash
docker exec nagios /opt/nagios/libexec/check_http -H nginx -p 80
```

### MySQL Monitoring Plugin

```bash
docker exec nagios /opt/nagios/libexec/check_tcp -H mysql -p 3306
```

---

## Testing and Results

| Test Case | Status |
|-----------|--------|
| Terraform infrastructure provisioning | Verified |
| Docker network creation | Verified |
| Persistent volume creation | Verified |
| Nginx deployment | Verified |
| MySQL deployment | Verified |
| Nagios deployment | Verified |
| Ansible Vault configuration | Verified |
| HTTP availability monitoring | Verified |
| MySQL TCP monitoring | Verified |
| Dedicated monitoring dashboard | Verified |
| Nginx failure detection | Verified |
| MySQL authentication recovery | Verified |
| Nginx recovery detection | Checklist completed |
| MySQL failure and recovery | Checklist completed |
| Database persistence testing | Checklist completed |
| Ansible-driven recovery | Checklist completed |
| Final repeatability testing | Checklist completed |

Detailed test procedures and supporting evidence
are documented in docs/testing.md.

---

## Challenges and Solutions

| Challenge | Solution |
|-----------|----------|
| Ansible configuration errors | Corrected configuration parameters |
| Nagios directory permission errors | Automated permission management |
| Nagios configuration registration | Automated configuration updates |
| MySQL authentication failure | Root credential recovery |
| MySQL InnoDB volume locking | Prevented simultaneous access to the same data volume |
| Docker hostname resolution during service failure | Interpreted UNKNOWN as service unavailability |
| Missing monitoring groups | Created custom host and service groups |

---

## Security Considerations

- Passwords are encrypted using Ansible Vault.
- MySQL is accessible through the internal Docker network.
- Nginx and Nagios published ports are bound to localhost.
- Sensitive credentials are excluded from Git.
- Terraform state files are excluded from Git.
- Generated Nagios authentication files are excluded.
- Database recovery backups must remain private.
- Configuration changes are validated before restarting
  Nagios.

---

## Project Limitations

- The system runs on a local machine.
- Cloud infrastructure is not included.
- Recovery requires administrator intervention.
- Email and SMS notifications are not configured.
- MySQL monitoring verifies TCP connectivity rather
  than database query health.
- Monitoring updates depend on scheduled checks.
- Nagios container startup may reset file ownership,
  requiring Ansible permission correction.
- Deployment on a fresh machine requires validation.
- The system does not provide high availability.

---

## Future Enhancements

- CI/CD pipeline integration using GitHub Actions.
- Automated service recovery.
- Email and SMS alert notifications.
- Prometheus and Grafana integration.
- CPU, memory, and disk utilization monitoring.
- Database query-level health checks.
- Automated database backups.
- Cloud infrastructure deployment.
- Kubernetes-based container orchestration.
- Centralized log management.
- Role-based monitoring dashboard access.

---

## Learning Outcomes

Through this project, the following practical DevOps
concepts were explored:

- Infrastructure as Code.
- Configuration management.
- Docker container networking.
- Persistent database storage.
- Infrastructure provisioning.
- Service availability monitoring.
- Failure detection and recovery.
- Secure credential management.
- Infrastructure repeatability.
- Linux system administration.
- DevOps troubleshooting.
- Git-based version control.

---

## Documentation

- [System Architecture](docs/architecture.md)
- [Testing Documentation](docs/testing.md)
- [Monitoring Documentation](monitoring/README.md)
- [Project Screenshots](screenshots/README.md)

---

## Conclusion

The DevOps Infrastructure Automation and Monitoring
System demonstrates how infrastructure provisioning,
configuration management, containerization, and
service monitoring can be integrated into a single
automated environment.

By combining Terraform, Ansible, Docker, and Nagios,
the project reduces manual configuration effort,
improves infrastructure consistency, and provides
centralized visibility into service availability.

The implementation provides a practical foundation
for advanced DevOps practices, cloud infrastructure
management, and production monitoring systems.

---

## Author

**Ankit Kumar Singh**

- B.Tech Computer Science and Engineering
- Lovely Professional University
- Project Domain: DevOps and Infrastructure Automation

---

Developed as an academic DevOps project to demonstrate
practical infrastructure automation, configuration
management, and service monitoring.