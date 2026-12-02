# Nagios Monitoring Configuration

## Overview

This module provides centralized service availability
monitoring for the DevOps Infrastructure Automation
and Monitoring System using Nagios Core.

Nagios monitors the Nginx web server and MySQL database
server through scheduled HTTP and TCP connectivity checks.

## Technology

- Nagios Core 4.5.14
- Docker
- Ansible
- Nagios Monitoring Plugins

## Monitoring Architecture

```mermaid
flowchart TD
    A[Administrator] --> B[Nagios Dashboard]

    subgraph Docker Network
        B --> C[Nagios Core]
        C -->|HTTP Check Port 80| D[Nginx]
        C -->|TCP Check Port 3306| E[MySQL]
        E --> F[Persistent MySQL Volume]
    end

    G[Ansible] --> C
    G --> D
    G --> E
```

## Configuration Structure

```text
monitoring/
|-- README.md
|-- service-checks/
|   |-- devops-services.cfg
|
|-- nagios/
    |-- etc/
        |-- nagios.cfg
        |-- objects/
            |-- devops-services.cfg
```

The service-checks directory contains the source
monitoring configuration.

The nagios/etc directory contains generated runtime
configuration files and is excluded from Git.

## Monitored Hosts

| Host | Address | Description |
|------|---------|-------------|
| nginx | nginx | Nginx Web Server |
| mysql | mysql | MySQL Database Server |

Docker internal DNS provides hostname resolution
between containers connected to devops-network.

## Monitored Services

| Host | Service | Protocol | Port |
|------|---------|----------|------|
| Nginx | HTTP Availability | HTTP | 80 |
| MySQL | MySQL Connectivity | TCP | 3306 |

## Monitoring Commands

### Nginx HTTP Check

The HTTP monitoring plugin verifies whether the
Nginx web server responds successfully.

```text
define command {
    command_name    devops_check_http
    command_line    $USER1$/check_http -H $HOSTADDRESS$ -p 80
}
```

### MySQL TCP Check

The TCP monitoring plugin verifies whether the
MySQL database port accepts connections.

```text
define command {
    command_name    devops_check_mysql
    command_line    $USER1$/check_tcp -H $HOSTADDRESS$ -p 3306
}
```

The MySQL TCP check does not verify SQL queries,
database authentication, or data integrity.

## Monitoring Parameters

| Parameter | Configured Value |
|-----------|------------------|
| Check interval | 1 minute |
| Retry interval | 1 minute |
| Maximum check attempts | 2 |
| Notifications | Disabled |
| Host group | devops-servers |
| Service group | devops-services |

The monitoring intervals assume the standard Nagios
interval_length setting of 60 seconds.

## Host Group

The custom host group organizes infrastructure
hosts into a dedicated monitoring category.

```text
define hostgroup {
    hostgroup_name    devops-servers
    alias             DevOps Infrastructure Servers
    members           nginx,mysql
}
```

## Service Group

The custom service group provides a dedicated
dashboard for project-specific monitoring.

```text
define servicegroup {
    servicegroup_name    devops-services
    alias                DevOps Infrastructure Services
    members              nginx,HTTP Availability,mysql,MySQL Connectivity
}
```

## Automated Configuration Management

Ansible manages the Nagios deployment and custom
monitoring configuration.

The Nagios role performs the following operations:

1. Deploys the Nagios Docker container.
2. Waits for configuration files to become available.
3. Ensures configuration directory permissions.
4. Copies the custom monitoring configuration.
5. Registers the configuration in nagios.cfg.
6. Validates the Nagios configuration.
7. Restarts Nagios only when configuration changes.

Source configuration:

monitoring/service-checks/devops-services.cfg

Container configuration:

/opt/nagios/etc/objects/devops-services.cfg

## Dashboard Access

### Main Dashboard

http://127.0.0.1:8081/nagios/

Username: nagiosadmin

Use the administrator password configured for
your local Nagios installation.

### Dedicated Service Dashboard

http://127.0.0.1:8081/nagios/cgi-bin/status.cgi?servicegroup=devops-services&style=detail

The dedicated dashboard displays project-specific
Nginx and MySQL monitoring results.

## Nagios Monitoring States

| State | Description |
|-------|-------------|
| OK | Service check completed successfully |
| WARNING | Potential service issue detected |
| CRITICAL | Serious service failure detected |
| UNKNOWN | Service status cannot be determined |
| PENDING | Initial service check is pending |

Host monitoring states:

- UP: Host availability check successful.
- DOWN: Host availability check unsuccessful.
- UNREACHABLE: Host cannot be reached through its configured network path.

## Monitoring Workflow

```mermaid
flowchart TD
    A[Scheduled Nagios Check] --> B[Execute Plugin]
    B --> C{Check Successful?}
    C -->|Yes| D[Service OK]
    C -->|No| E[Non-OK Status]
    E --> F[Retry Check]
    F --> G[Update Dashboard]
    G --> H[Administrator Investigation]
    H --> I[Service Recovery]
    I --> A
    D --> A
```

## Manual Monitoring Commands

### Check Nginx

```bash
docker exec nagios /opt/nagios/libexec/check_http -H nginx -p 80
```

Expected result:

```text
HTTP OK: HTTP/1.1 200 OK
```

### Check MySQL

```bash
docker exec nagios /opt/nagios/libexec/check_tcp -H mysql -p 3306
```

Expected result:

```text
TCP OK - Connection established
```

## Configuration Validation

Validate the Nagios configuration before applying
configuration changes.

```bash
docker exec nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
```

Expected result:

```text
Total Errors: 0
```

Warnings should be reviewed separately.

## Failure Detection Testing

### Nginx Failure

Stop the Nginx container:

```bash
docker stop nginx
```

Observe the Nagios dashboard after scheduled
monitoring checks.

When the container is stopped, Docker DNS may
stop resolving its hostname.

Nagios may consequently report UNKNOWN instead
of CRITICAL while the host reports DOWN.

### Nginx Recovery

```bash
docker start nginx
```

Nagios detects successful HTTP connectivity
during subsequent scheduled checks.

### MySQL Failure

```bash
docker stop mysql
```

Observe MySQL connectivity status in Nagios.

### MySQL Recovery

```bash
docker start mysql
```

Once MySQL is ready, Nagios should detect
successful TCP connectivity.

Nagios should remain running throughout the
failure and recovery tests.

## Ansible-Driven Recovery

An administrator can restore stopped services
by executing the Ansible deployment playbook.

```bash
cd ~/monitoring-project/ansible

ansible-playbook playbook.yml --ask-vault-pass -K
```

Ansible restores containers to their desired state.

Nagios subsequently detects service recovery.

This is administrator-triggered automated recovery,
not fully autonomous self-healing.

## Troubleshooting

### Configuration Directory Not Writable

The Nagios container may change configuration
directory ownership during startup.

The Ansible role includes elevated permission
management to correct this issue.

Execute the deployment playbook using:

```bash
ansible-playbook playbook.yml --ask-vault-pass -K
```

### Empty Monitoring Groups

Verify that devops-services.cfg is registered
in the main Nagios configuration.

```bash
docker exec nagios grep devops-services /opt/nagios/etc/nagios.cfg
```

Expected configuration:

```text
cfg_file=/opt/nagios/etc/objects/devops-services.cfg
```

### Invalid Hostname or Address

An invalid hostname error may occur when a
monitored Docker container is stopped.

Verify the container status:

```bash
docker ps -a
```

Verify Docker network membership:

```bash
docker network inspect devops-network
```

### Default Localhost Monitoring Warnings

Nagios includes default localhost checks that
may report unrelated HTTP or SSH failures.

The dedicated DevOps service group separates
project-specific services from default checks.

## Security Considerations

- Dashboard access is restricted to localhost
  through the published Docker port.
- Administrator credentials are managed locally.
- Sensitive authentication files are excluded
  from version control.
- MySQL does not expose a published host port.
- Monitoring configuration is validated before
  Nagios is restarted.

## Limitations

- Monitoring focuses on service availability.
- Database query-level health is not monitored.
- CPU, memory, and disk utilization monitoring
  for application containers is not implemented.
- Email and SMS notifications are disabled.
- Monitoring updates depend on scheduled checks.
- Service recovery requires administrator action.
- Fresh-installation behavior requires validation.

## Future Enhancements

- Database query-level health checks.
- Automated recovery workflows.
- Email and SMS notifications.
- Container resource utilization monitoring.
- Centralized logging.
- Historical availability reports.
- Integration with Prometheus and Grafana.

## Conclusion

The Nagios monitoring module provides centralized
visibility into the availability of Nginx and MySQL.

Its integration with Docker and Ansible demonstrates
scheduled monitoring, failure detection, configuration
automation, and administrator-triggered recovery
within a local DevOps infrastructure.