# Enterprise IaaS Infrastructure Deployment, Administration and Operations Lab

A practical infrastructure operations lab covering VMware virtualization, Linux and Windows administration, virtual networking, SSH, firewall configuration, Nginx web hosting, automation, security auditing, monitoring, backup, log rotation, scheduled maintenance, and Azure Infrastructure as Code (IaC).

> **Scope and deployment status:** The VMware-based Linux and Windows lab activities were implemented locally. The Azure network template was developed and locally validated with Bicep. **No Azure resources were deployed**, because the authenticated Azure account had no active subscription.

## Project objectives

- Build a local virtualized infrastructure using Ubuntu Server, Windows 10 Pro and Kali Linux.
- Perform Linux administration, user/group and service management, storage checks and network configuration.
- Configure SSH remote administration and test Ed25519 public-key authentication.
- Deploy an Nginx-based Infrastructure Operations Portal.
- Configure UFW firewall policies and verify host-to-host TCP connectivity.
- Automate Linux inventory, health checks, security audit reporting and backups using Bash.
- Configure Windows security auditing, PowerShell Script Block Logging and event collection.
- Transfer Windows reports securely to Ubuntu using SCP and consolidate them into a central monitoring report.
- Test backup extraction, configure logrotate and schedule maintenance using cron.
- Define and locally validate Azure virtual network, subnet and NSG resources using Bicep.

## Lab environment

| Component | Configuration / purpose |
|---|---|
| Host | Windows 11 |
| Virtualization | VMware Workstation |
| Linux server | Ubuntu Server 24.04.1 LTS |
| Windows endpoint | Windows 10 Pro |
| Security testing VM | Kali Linux |
| Linux development environment | Ubuntu 24.04.4 LTS on WSL 2 |
| Editor | Visual Studio Code |
| Local automation | Bash and PowerShell |
| Web server | Nginx |
| Remote administration | OpenSSH / Ed25519 |
| Firewall and auditing | UFW, auditd, Windows audit policy |
| Cloud IaC tooling | Azure CLI and Azure Bicep |

### VMware network layout

| Virtual network | Mode | Subnet |
|---|---|---|
| VMnet1 | Host-Only | 192.168.183.0/24 |
| VMnet8 | NAT | 192.168.196.0/24 |

Recorded lab addresses include Ubuntu Server 192.168.196.132 (NAT) and 192.168.183.129 (Host-Only), and Windows endpoint 192.168.196.129 and 192.168.183.130.

## Implemented work

### 1. Linux development workspace and audit workflow

A WSL Ubuntu workspace was prepared at /mnt/d/cloud-infrastructure-lab. The project workflow used modular scripts for system inventory, user/group auditing, storage, networking, process/service inspection, security baseline checks and log auditing. The run.sh workflow produced timestamped infrastructure audit reports.

### 2. VMware setup and SSH administration

Ubuntu Server, Windows 10 Pro and Kali Linux VMs were configured with NAT and Host-Only connectivity. OpenSSH was installed and enabled on Ubuntu. Windows-to-Ubuntu SSH connectivity was tested. Ed25519 keys were configured; an initial key-format/authentication issue was investigated and corrected, followed by a successful public-key login.

### 3. Nginx Infrastructure Operations Portal

Nginx was installed and enabled. A custom portal was created under /var/www/infrastructure, configured with a dedicated Nginx virtual host, and verified locally with curl and through a browser. The recorded HTTP header response was **200 OK**.

### 4. Firewall and network connectivity

UFW was enabled with SSH (TCP/22) and HTTP (TCP/80) access rules. Additional interface-specific rules were created for the Host-Only interface ens37. Windows Test-NetConnection checks to the Ubuntu Host-Only address succeeded on ports 22 and 80.

**Firewall caveat:** General SSH and HTTP allow rules remained alongside the Host-Only-specific rules. The recorded configuration therefore does not demonstrate that SSH and HTTP were restricted exclusively to the private subnet.

### 5. Linux automation

Bash automation scripts under /opt/infra-ops/scripts/ generate timestamped reports under /opt/infra-ops/reports/:

- system_inventory.sh — OS, kernel, uptime, CPU, memory, disk, network and running-service inventory.
- health_check.sh — load, memory, root filesystem, SSH, Nginx, failed services and boot information.
- backup.sh — timestamped compressed archive of Nginx configuration and infrastructure scripts.
- audit_report.sh — audit events grouped by identity, privilege and SSH configuration changes.
- central_monitor.sh — Ubuntu status and selected Windows report information in one central report.

The documented health-check schedule is daily at 08:00. Backup archive creation and report generation were demonstrated.

### 6. Linux security and Windows auditing

The lab configured SSH public-key authentication, inspected effective SSH authentication settings, installed unattended-upgrades, and installed/enabled auditd with rules watching account, privilege and SSH configuration files.

On Windows 10 Pro, audit policies were enabled for logon, process creation, account management and audit policy changes. PowerShell Script Block Logging was enabled. Security event IDs 4624, 4625, 4634, 4688, 4720, 4726 and 4719, plus PowerShell event ID 4104, were exported to CSV reports.

### 7. Central monitoring and secure transfer

Windows Security, PowerShell, inventory and firewall reports were saved under C:\InfraOps\reports and transferred to Ubuntu using SCP. The central monitoring script reports Ubuntu hostname, uptime, memory, disk and key service status, and identifies the latest transferred Windows event reports.

### 8. Backup restoration, log rotation and cron

A backup archive was extracted into a temporary restoration directory. The restored Nginx configuration was checked with nginx -t; this was not a full production recovery. Logrotate was configured for daily rotation, compression and a 14-file retention count, then tested with a sample log. Cron entries were configured for health checks (08:00), backups (08:30) and audit reports (09:00).

### 9. Azure network IaC with Bicep

The documented Bicep template defines a virtual network, workload subnet and a Network Security Group associated with that subnet. A PowerShell validation workflow compiles the Bicep file, checks for generated ARM JSON and parses the parameter JSON.

**Azure implementation boundary:**
- The authenticated Azure account had no active subscription.
- No live Azure deployment was performed.
- The recorded Bicep NSG uses an empty securityRules array; custom NSG rules were not configured or tested.
- VM, NIC, public IP, storage account and boot diagnostics are part of the proposed architecture, but were not implemented in the recorded Bicep template.

## Repository contents

~~~text
.
├── README.md
├── docs/
│   ├── architecture.md
│   ├── evidence-and-screenshots.md
│   ├── implementation-guide.md
│   ├── operations-runbook.md
│   └── testing-and-limitations.md
├── scripts/
│   ├── linux/
│   │   ├── system_inventory.sh
│   │   ├── health_check.sh
│   │   ├── backup.sh
│   │   ├── audit_report.sh
│   │   └── central_monitor.sh
│   └── windows/
│       ├── configure-auditing.ps1
│       └── collect-windows-reports.ps1
├── azure/
│   ├── bicep/main.bicep
│   ├── parameters/main.parameters.json
│   └── scripts/validate.ps1
├── config/
│   ├── audit/infra-ops.rules
│   ├── logrotate/infra-ops
│   └── nginx/infrastructure
└── .gitignore
~~~

## Running the scripts

The Linux scripts are intended for the Ubuntu Server lab and use the documented paths under /opt/infra-ops. Review each script before running it, then make it executable with chmod +x. The shell files in this repository have executable Git file modes.

The Windows scripts must be run from an elevated PowerShell session on the Windows endpoint. Some event queries require appropriate local audit policy configuration and permissions.

The Azure validation script requires Azure CLI and the Bicep CLI integration. It performs local file/template checks only and does not deploy resources.

See the docs/ directory for architecture, implementation workflow, evidence index, operations and test boundaries.

## Project report and screenshots

The latest 76-page Word report remains the source document for the full screenshot evidence. The repository contains implementation documentation, configuration examples and source scripts, but the original DOCX binary and its embedded screenshot images are **not currently committed**. See docs/evidence-and-screenshots.md for the evidence index.

## Testing summary

The project report records 18 verification cases spanning Ubuntu and VMware configuration, SSH, Nginx, UFW, TCP connectivity, inventory, health checks, backups, Linux auditing, Windows auditing, central monitoring, restoration, log rotation, cron configuration and local Bicep validation.

## Limitations

1. Live Azure deployment was not possible because no active Azure subscription was available.
2. Azure VM provisioning, NSG enforcement and cloud storage access were not tested.
3. General SSH and HTTP UFW allow rules remain alongside Host-Only-specific rules.
4. Cron configuration and service activity were inspected, but successful completion of every scheduled task at its configured time was not independently demonstrated.
5. Backup extraction and Nginx configuration validation were performed; full production recovery was not demonstrated.

## Tools and technologies

VMware Workstation · Windows 11/10 · Ubuntu Server · Ubuntu WSL 2 · Kali Linux · Bash · PowerShell · OpenSSH · Ed25519 · Nginx · UFW · auditd · Windows Audit Policy · SCP · cron · logrotate · Azure CLI · Azure Bicep · Visual Studio Code · Git and GitHub.

## Disclaimer

This is an educational infrastructure lab, not a production deployment. Network addresses and resource sizes are specific to the documented lab. Review firewall rules and adapt configurations to your own environment before reuse.
