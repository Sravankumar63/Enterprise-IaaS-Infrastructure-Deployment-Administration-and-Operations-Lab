# Enterprise IaaS Infrastructure Deployment, Administration and Operations Lab

A hands-on infrastructure lab that brings together Linux server administration, Windows endpoint auditing, VMware networking, secure remote access, web hosting, operational automation, monitoring, backup and Azure Infrastructure as Code validation.

The repository is organised so another learner can reproduce the local lab, run the scripts, inspect the configurations and understand what was—and was not—deployed.

> **Important scope:** The VMware-based Linux and Windows activities were implemented locally. The Azure Bicep network template was compiled and locally validated only. No Azure resources were deployed because the authenticated Azure account had no active subscription.

---

## 1. What you will build

By following this project, you will create a small enterprise-style lab containing:

- An Ubuntu Server VM for SSH, Nginx, UFW, auditd, Linux automation, log rotation and backup.
- A Windows 10 Pro VM for security audit policy, PowerShell logging and event collection.
- A Kali Linux VM as a separate security-testing environment.
- A Windows 11 host and Ubuntu WSL 2 development environment.
- A central monitoring workflow that brings selected Windows reports into the Ubuntu reporting area.
- An Azure Bicep template that defines a virtual network, workload subnet and associated Network Security Group (NSG), with local validation.

### Architecture at a glance

~~~text
                         Windows 11 Host
                     VMware Workstation / VS Code
                                |
              +-----------------+------------------+
              |                 |                  |
         Ubuntu Server     Windows 10 Pro       Kali Linux
          Infrastructure    Endpoint audit     Security lab
              |                 |
       SSH / Nginx / UFW     PowerShell audit
       auditd / Bash         Event CSV reports
       backup / logrotate         |
              |                   | SCP over SSH
              +---------+---------+
                        |
             Central monitoring report
             (Ubuntu + selected Windows data)


        Separate Azure IaC workstream (not deployed)
        Bicep: VNet + workload subnet + NSG
        Local compile and JSON validation only
~~~

---

## 2. Repository layout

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

---

## 3. Lab requirements

### Hardware and software used in the documented lab

| Component | Documented configuration |
|---|---|
| Host | Windows 11 |
| CPU | Intel Core i5-1135G7 |
| Host RAM | 8 GB |
| Hypervisor | VMware Workstation |
| Ubuntu Server VM | Ubuntu Server 24.04.1 LTS, 4 GB RAM, 4 vCPU, 80 GB disk |
| Windows endpoint VM | Windows 10 Pro, 2 GB RAM, 2 vCPU, 32 GB disk |
| Kali VM | Kali Linux, 2 GB RAM, 2 vCPU, approximately 80 GB disk |
| Linux development | Ubuntu 24.04.4 LTS on WSL 2 |
| Editor | Visual Studio Code |

Resource values can be adjusted to suit your computer. Running all three VMs simultaneously may require more host memory than the documented 8 GB.

### VMware network configuration

| VMware network | Mode | Subnet |
|---|---|---|
| VMnet1 | Host-Only | 192.168.183.0/24 |
| VMnet8 | NAT | 192.168.196.0/24 |

Recorded addresses in the project lab:

| Machine | NAT address | Host-Only address |
|---|---|---|
| Ubuntu Server | 192.168.196.132 | 192.168.183.129 |
| Windows endpoint | 192.168.196.129 | 192.168.183.130 |

Your IP addresses and Linux interface names may differ. Check them on your own VM rather than assuming the recorded addresses are assigned to you.

On Ubuntu:

~~~bash
ip -br addr
ip route
~~~

---

## 4. Clone the repository

Run these commands in PowerShell, Windows Terminal or a Git-enabled terminal:

~~~bash
git clone https://github.com/Sravankumar63/Enterprise-IaaS-Infrastructure-Deployment-Administration-and-Operations-Lab.git
cd Enterprise-IaaS-Infrastructure-Deployment-Administration-and-Operations-Lab
~~~

Open the folder in Visual Studio Code:

~~~bash
code .
~~~

---

## 5. Prepare Ubuntu Server

The following steps are for the Ubuntu Server VM, not the Windows host or WSL development environment.

### Step 5.1 — Update packages and install services

~~~bash
sudo apt update
sudo apt install -y nginx openssh-server ufw auditd audispd-plugins logrotate unattended-upgrades
~~~

Enable the core services:

~~~bash
sudo systemctl enable --now ssh
sudo systemctl enable --now nginx
sudo systemctl enable --now auditd
sudo systemctl status ssh --no-pager
sudo systemctl status nginx --no-pager
sudo systemctl status auditd --no-pager
~~~

### Step 5.2 — Create the infrastructure workspace

The scripts use the paths documented in the project report.

~~~bash
sudo install -d -o "$USER" -g "$USER" -m 0750   /opt/infra-ops/scripts   /opt/infra-ops/reports   /opt/infra-ops/reports/windows   /opt/infra-ops/logs   /opt/infra-ops/backups
~~~

### Step 5.3 — Install the Linux automation scripts

From the repository root on Ubuntu:

~~~bash
sudo install -o "$USER" -g "$USER" -m 0750 scripts/linux/*.sh /opt/infra-ops/scripts/
~~~

Run the scripts individually:

~~~bash
/opt/infra-ops/scripts/system_inventory.sh
/opt/infra-ops/scripts/health_check.sh
/opt/infra-ops/scripts/backup.sh
/opt/infra-ops/scripts/audit_report.sh
~~~

The scripts create timestamped reports under **/opt/infra-ops/reports/**. The backup script writes archives under **/opt/infra-ops/backups/**.

To run the central monitoring script after Windows reports have been transferred:

~~~bash
/opt/infra-ops/scripts/central_monitor.sh
~~~

### Step 5.4 — Configure Linux audit rules

Copy the project's audit rules into the Ubuntu audit rules directory:

~~~bash
sudo install -m 0640 config/audit/infra-ops.rules /etc/audit/rules.d/infra-ops.rules
sudo augenrules --load
sudo auditctl -l
sudo systemctl status auditd --no-pager
~~~

The rules monitor selected changes to account, privilege and SSH configuration files. The audit report script uses ausearch to collect events by audit key.

### Step 5.5 — Configure log rotation

~~~bash
sudo install -m 0644 config/logrotate/infra-ops /etc/logrotate.d/infra-ops
sudo logrotate -d /etc/logrotate.d/infra-ops
~~~

Create a test log and force a test rotation:

~~~bash
echo "Log rotation test - $(date)" | sudo tee /opt/infra-ops/logs/rotation_test.log
sudo logrotate -f /etc/logrotate.d/infra-ops
ls -lh /opt/infra-ops/logs/
~~~

The sample configuration rotates daily, retains 14 rotated files, compresses rotated logs and uses the documented socadmin ownership for newly created files. Adjust the owner and group if your Ubuntu account is different.

---

## 6. Deploy the Nginx Infrastructure Operations Portal

### Step 6.1 — Create the website directory

~~~bash
sudo install -d -o www-data -g www-data -m 0755 /var/www/infrastructure
~~~

Create a simple landing page. You can customise the HTML content for your own lab:

~~~bash
sudo tee /var/www/infrastructure/index.html > /dev/null <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Infrastructure Operations Portal</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 0; background: #eef2f7; color: #172033; }
    header { background: #172554; color: white; padding: 28px; text-align: center; }
    main { max-width: 850px; margin: 30px auto; padding: 0 18px; }
    section { background: white; padding: 22px; margin: 16px 0; border-radius: 10px; }
    .status { color: #15803d; font-weight: bold; }
  </style>
</head>
<body>
  <header>
    <h1>Infrastructure Operations Portal</h1>
    <p>Enterprise IaaS Infrastructure Lab</p>
  </header>
  <main>
    <section>
      <h2>Server Information</h2>
      <p>Hostname: soc-server</p>
      <p>Operating System: Ubuntu Server</p>
      <p>Web Server: Nginx</p>
    </section>
    <section>
      <h2>Infrastructure Services</h2>
      <p>SSH Remote Administration: <span class="status">Configured</span></p>
      <p>HTTP Web Service: <span class="status">Configured</span></p>
    </section>
    <section>
      <h2>Project Objective</h2>
      <p>Deploy, administer, secure, automate and monitor an enterprise-style
      infrastructure using Linux, Windows, virtual networking and infrastructure tools.</p>
    </section>
  </main>
</body>
</html>
HTML
~~~

### Step 6.2 — Install the Nginx virtual host

~~~bash
sudo install -m 0644 config/nginx/infrastructure /etc/nginx/sites-available/infrastructure
sudo ln -sfn /etc/nginx/sites-available/infrastructure /etc/nginx/sites-enabled/infrastructure
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
~~~

### Step 6.3 — Verify the website

On Ubuntu:

~~~bash
curl http://localhost
curl -I http://localhost
~~~

A successful HTTP response should include **200 OK**. From a browser on a machine that can reach the Ubuntu VM, open:

~~~text
http://<UBUNTU_SERVER_IP>
~~~

Use the current reachable IP address from ip -br addr. The project report recorded 192.168.196.132 for the Ubuntu NAT address.

---

## 7. Configure SSH access from Windows

On Ubuntu, confirm SSH is active and identify the address reachable from the Windows host:

~~~bash
sudo systemctl status ssh --no-pager
ip -br addr
~~~

From Windows PowerShell, connect using your Ubuntu username and the current Ubuntu IP:

~~~powershell
ssh <ubuntu-user>@<ubuntu-server-ip>
~~~

For key-based access, generate an Ed25519 key on Windows if you do not already have one:

~~~powershell
ssh-keygen -t ed25519
~~~

Add the contents of the Windows public key file (id_ed25519.pub) to the Ubuntu user's **~/.ssh/authorized_keys**, then verify public-key-only authentication:

~~~powershell
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no <ubuntu-user>@<ubuntu-server-ip> "hostname && whoami"
~~~

Never upload a private key, password, token or authorised_keys file to this repository.

---

## 8. Configure Windows security auditing and collect reports

Run Windows PowerShell **as Administrator** on the Windows 10 Pro VM. Change into the cloned repository folder first.

### Step 8.1 — Configure audit policy and PowerShell logging

~~~powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\windows\configure-auditing.ps1
~~~

The script configures logon, process creation, account management and audit policy change auditing. It also enables PowerShell Script Block Logging and process command-line auditing.

### Step 8.2 — Collect Windows reports

~~~powershell
.\scripts\windows\collect-windows-reports.ps1
Get-ChildItem C:\InfraOps\reports
~~~

The collector creates timestamped Windows Security event CSV, PowerShell event CSV, inventory and firewall reports under **C:\InfraOps\reports**.

### Step 8.3 — Transfer reports to Ubuntu

On Ubuntu, create the destination folder:

~~~bash
sudo install -d -o socadmin -g socadmin -m 0750 /opt/infra-ops/reports/windows
~~~

From Windows PowerShell, transfer the report files over SSH:

~~~powershell
scp C:\InfraOps\reports\* socadmin@<ubuntu-server-ip>:/opt/infra-ops/reports/windows/
~~~

Replace socadmin and the IP address with the account and address used in your lab. After transfer, run the central monitoring script on Ubuntu:

~~~bash
/opt/infra-ops/scripts/central_monitor.sh
~~~

---

## 9. Configure UFW firewall rules and test connectivity

The documented project enabled UFW and allowed SSH and HTTP. Apply firewall changes only from the VM console or while you have a confirmed recovery path; incorrect SSH rules can lock out remote administration.

Inspect the current rules first:

~~~bash
sudo ufw status verbose
ip -br addr
~~~

The project recorded general SSH/HTTP rules and additional Host-Only rules on interface ens37:

~~~bash
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow in on ens37 from 192.168.183.0/24 to any port 22 proto tcp
sudo ufw allow in on ens37 from 192.168.183.0/24 to any port 80 proto tcp
sudo ufw status numbered
~~~

Enable UFW only after confirming the required SSH access rule is present:

~~~bash
sudo ufw enable
sudo ufw status verbose
~~~

**Security observation:** The general allow rules for TCP/22 and TCP/80 permit more than the Host-Only subnet. The documented configuration should not be described as exclusively private-subnet access. Review and tighten the rules for your own environment.

From Windows PowerShell, test the Ubuntu Host-Only address:

~~~powershell
Test-NetConnection <ubuntu-host-only-ip> -Port 22
Test-NetConnection <ubuntu-host-only-ip> -Port 80
~~~

---

## 10. Validate the Azure Bicep template locally

This step does not require a live Azure deployment. It requires Azure CLI with Bicep support.

Check Azure CLI:

~~~powershell
az version
az bicep install
~~~

From the repository root, run:

~~~powershell
Set-ExecutionPolicy -Scope Process Bypass
.\azure\scripts\validate.ps1
~~~

The validation script:
1. Compiles azure/bicep/main.bicep into ARM JSON.
2. Checks that the generated ARM JSON file exists and can be parsed.
3. Parses azure/parameters/main.parameters.json.

Expected final message:

~~~text
PASS: All local validation checks completed.
NOTE: This validates files only; it does not deploy Azure resources.
~~~

### Azure implementation boundary

The recorded Bicep template defines:
- Virtual Network.
- Workload subnet.
- Network Security Group associated with the subnet.

The template's NSG securityRules array is empty. No custom inbound or outbound NSG rules were defined or tested.

The wider architecture mentions a VM, NIC, public IP, storage account and boot diagnostics, but these resources are not implemented in the recorded Bicep template. No Azure deployment was performed because the authenticated account had no active subscription.

---

## 11. Verification checklist

After completing the relevant steps, use this checklist to confirm the lab functions:

| Area | Verification command / method | Expected evidence |
|---|---|---|
| Ubuntu | hostnamectl; ip -br addr | Host and interface information |
| SSH | systemctl is-active ssh | active |
| SSH key access | Windows SSH public-key-only test | Ubuntu hostname and username returned |
| Nginx | systemctl is-active nginx | active |
| Website | curl -I http://localhost | HTTP 200 response |
| Firewall | sudo ufw status verbose | Active UFW rules displayed |
| Inventory | system_inventory.sh | Timestamped inventory report |
| Health | health_check.sh | Timestamped health report |
| Backup | backup.sh | Timestamped .tar.gz archive |
| Linux audit | sudo auditctl -l | Configured audit rules displayed |
| Windows collection | Inspect C:\InfraOps\reports | Timestamped event and inventory reports |
| SCP | Inspect /opt/infra-ops/reports/windows | Transferred Windows reports |
| Central monitoring | central_monitor.sh | Combined monitoring report |
| Log rotation | Inspect /opt/infra-ops/logs | Test log and rotated file |
| Cron | crontab -l; systemctl status cron | Scheduled entries and active service |
| Azure local validation | azure/scripts/validate.ps1 | Bicep and local JSON validation result |

The project report records 18 test cases. See **docs/testing-and-limitations.md** for the detailed test matrix and evidence boundaries.

---

## 12. Troubleshooting

| Problem | Checks |
|---|---|
| SSH connection fails | Check the Ubuntu IP with ip -br addr, confirm ssh is active, and inspect UFW rules. |
| Nginx does not start | Run sudo nginx -t and inspect sudo systemctl status nginx. |
| Website does not load | Check the Nginx site symlink, document root, VM network mode and TCP/80 reachability. |
| Audit rules are not listed | Check auditd service state, then run sudo augenrules --load and sudo auditctl -l. |
| Windows SCP transfer fails | Confirm SSH works from Windows, verify the Ubuntu destination directory and check account permissions. |
| No Windows events are exported | Run PowerShell as Administrator, confirm the audit policy and inspect whether the requested event IDs exist in the selected time window. |
| Azure validation fails | Check az version, run az bicep install, confirm the repository folder is complete and rerun the validation script. |

---

## 13. Project documentation

- [Architecture](docs/architecture.md)
- [Implementation guide](docs/implementation-guide.md)
- [Operations runbook](docs/operations-runbook.md)
- [Testing results and limitations](docs/testing-and-limitations.md)
- [Evidence and screenshots index](docs/evidence-and-screenshots.md)

The full 76-page implementation report contains the original screenshot evidence. The DOCX and individual screenshots are not included in this repository at present.

## 14. Limitations and responsible use

- This is an educational virtual lab, not a production deployment.
- No live Azure resources were deployed.
- Custom NSG rules were not configured or tested.
- General SSH and HTTP firewall allow rules remained alongside Host-Only-specific rules.
- Cron entries and service activity were inspected, but successful completion of every scheduled job at its configured time was not independently demonstrated.
- Backup extraction and Nginx configuration validation were performed; full production recovery was not demonstrated.
- Review all scripts and firewall rules before running them. Adapt usernames, interfaces, IP addresses and directories to your own environment.

## Technologies

VMware Workstation · Windows 11 / Windows 10 Pro · Ubuntu Server · Ubuntu WSL 2 · Kali Linux · Bash · PowerShell · OpenSSH · Ed25519 · Nginx · UFW · auditd · SCP · cron · logrotate · Azure CLI · Azure Bicep · Visual Studio Code · Git and GitHub.
