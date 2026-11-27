# Implementation Guide

This guide describes the activities documented in the project report. Commands assume the lab paths and hostnames recorded in that report.

## 1. Prepare the WSL workspace

~~~bash
whoami
cd /mnt/d
ls
cd /mnt/d/cloud-infrastructure-lab
code .
./run.sh
~~~

The workspace contains modular infrastructure audit scripts for system inventory, user/group auditing, storage, network configuration, process/service inspection, security baseline checks and log auditing.

## 2. Configure Ubuntu Server

The Ubuntu VM was configured with NAT and Host-Only adapters. OpenSSH was installed and enabled:

~~~bash
sudo apt update
sudo apt install openssh-server -y
sudo systemctl enable ssh
sudo systemctl start ssh
sudo systemctl status ssh
~~~

The Windows host connected to the Ubuntu NAT address:

~~~powershell
ssh socadmin@192.168.196.132
~~~

An Ed25519 key pair was generated and the Windows public key was added to the Ubuntu user's ~/.ssh/authorized_keys. The completed test authenticated using public key only:

~~~powershell
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no socadmin@192.168.196.132 "hostname && whoami"
~~~

The recorded effective SSH settings were publickeyauthentication yes, passwordauthentication no and kbdinteractiveauthentication no.

## 3. Deploy the Nginx Operations Portal

The portal document root was created at /var/www/infrastructure. Nginx was installed, enabled and started. A virtual host was configured under /etc/nginx/sites-available/infrastructure, enabled through sites-enabled, syntax-tested and reloaded.

~~~bash
sudo apt install nginx -y
sudo systemctl enable nginx
sudo systemctl start nginx
sudo mkdir -p /var/www/infrastructure
sudo chown -R www-data:www-data /var/www/infrastructure
sudo chmod -R 755 /var/www/infrastructure
sudo nginx -t
sudo systemctl reload nginx
curl http://localhost
curl -I http://localhost
~~~

The report recorded an HTTP 200 OK response and browser access using http://192.168.196.132.

## 4. Configure UFW and validate networking

~~~bash
sudo ufw status verbose
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw enable
sudo ufw status numbered
sudo ufw allow in on ens37 from 192.168.183.0/24 to any port 22 proto tcp
sudo ufw allow in on ens37 from 192.168.183.0/24 to any port 80 proto tcp
sudo ufw status verbose
~~~

Windows connectivity tests were performed using Test-NetConnection to the Ubuntu Host-Only address on TCP ports 22 and 80.

Firewall note: General allow 22/tcp and allow 80/tcp rules remained as well as interface-specific rules. The configuration is not exclusively restricted to the Host-Only subnet.

## 5. Linux automation

The Bash scripts in scripts/linux/ are based on the procedures documented in the report. They use /opt/infra-ops/scripts, /opt/infra-ops/reports, /opt/infra-ops/logs and /opt/infra-ops/backups.

~~~bash
sudo mkdir -p /opt/infra-ops/{scripts,reports,logs,backups}
sudo chown -R socadmin:socadmin /opt/infra-ops
sudo install -m 0750 scripts/linux/*.sh /opt/infra-ops/scripts/
~~~

Execute scripts as appropriate for the target host and permissions:

~~~bash
/opt/infra-ops/scripts/system_inventory.sh
/opt/infra-ops/scripts/health_check.sh
/opt/infra-ops/scripts/backup.sh
/opt/infra-ops/scripts/audit_report.sh
/opt/infra-ops/scripts/central_monitor.sh
~~~

## 6. Linux auditing and unattended updates

The documented audit rules are provided in config/audit/infra-ops.rules. Install and enable the tools, then load and verify the rules:

~~~bash
sudo apt install auditd audispd-plugins unattended-upgrades -y
sudo systemctl enable --now auditd
sudo augenrules --load
sudo auditctl -l
sudo dpkg-reconfigure -plow unattended-upgrades
sudo systemctl status unattended-upgrades --no-pager
~~~

## 7. Windows auditing and report collection

Run PowerShell as Administrator on the Windows 10 Pro VM. The scripts in scripts/windows/ document the policy and event collection activities:
- Logon, process creation, user account management and audit policy change auditing.
- PowerShell Script Block Logging.
- Process creation command-line capture.
- Security events 4624, 4625, 4634, 4688, 4720, 4726 and 4719.
- PowerShell Operational event 4104.
- Windows inventory and firewall profile reports.

Reports are written under C:\InfraOps\reports and sent to Ubuntu using SCP:

~~~powershell
scp C:\InfraOps\reports\* socadmin@192.168.196.132:/opt/infra-ops/reports/windows/
~~~

## 8. Backup restore, log rotation and cron

The report records extraction into a temporary restore directory and syntax validation of the restored Nginx configuration:

~~~bash
sudo mkdir -p /tmp/infra-backup-restore-test
sudo tar -xzf /opt/infra-ops/backups/infra_backup_20261125_002243.tar.gz -C /tmp/infra-backup-restore-test
sudo find /tmp/infra-backup-restore-test -type f
sudo nginx -t -c /tmp/infra-backup-restore-test/etc/nginx/nginx.conf
~~~

The logrotate configuration is in config/logrotate/infra-ops. Manual test commands:

~~~bash
sudo logrotate -d /etc/logrotate.d/infra-ops
echo "Log rotation test - $(date)" | sudo tee /opt/infra-ops/logs/rotation_test.log
sudo logrotate -f /etc/logrotate.d/infra-ops
ls -lh /opt/infra-ops/logs/
~~~

Recorded cron schedule:

~~~cron
0 8 * * * /opt/infra-ops/scripts/health_check.sh
30 8 * * * /opt/infra-ops/scripts/backup.sh
0 9 * * * /opt/infra-ops/scripts/audit_report.sh
~~~

Cron entries and service/log activity were inspected. Successful execution of every scheduled job at its configured time was not independently demonstrated.

## 9. Azure Bicep local validation

The template in azure/bicep/main.bicep defines the recorded network resources only. The local validation script compiles Bicep, checks the generated ARM JSON path and parses the parameter JSON. It does not deploy resources.

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\azure\scripts\validate.ps1"
~~~

No live deployment, VM provisioning, NSG rule enforcement or storage access test was performed.
