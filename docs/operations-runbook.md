# Operations Runbook

This runbook consolidates the commands and paths used in the local lab. Confirm hostnames, addresses, usernames and paths before applying them outside the documented environment.

## Ubuntu Server service checks

~~~bash
hostnamectl
ip -br addr
ip route
sudo systemctl status ssh --no-pager
sudo systemctl status nginx --no-pager
sudo systemctl status auditd --no-pager
sudo systemctl status cron --no-pager
~~~

## Nginx

~~~bash
sudo nginx -t
sudo systemctl reload nginx
curl -I http://localhost
~~~

The portal is served from /var/www/infrastructure; the recorded VM NAT address was 192.168.196.132.

## UFW

~~~bash
sudo ufw status verbose
sudo ufw status numbered
~~~

The lab added general rules for TCP 22 and 80 and interface-specific rules for ens37 from 192.168.183.0/24. Review and tighten these rules before any reuse.

## Infrastructure scripts

~~~bash
/opt/infra-ops/scripts/system_inventory.sh
/opt/infra-ops/scripts/health_check.sh
/opt/infra-ops/scripts/backup.sh
/opt/infra-ops/scripts/audit_report.sh
/opt/infra-ops/scripts/central_monitor.sh
~~~

Reports are written to /opt/infra-ops/reports; Windows reports are placed in /opt/infra-ops/reports/windows.

## Backup and restore check

~~~bash
/opt/infra-ops/scripts/backup.sh
sudo tar -tzf /opt/infra-ops/backups/<archive-name>.tar.gz
sudo mkdir -p /tmp/infra-backup-restore-test
sudo tar -xzf /opt/infra-ops/backups/<archive-name>.tar.gz -C /tmp/infra-backup-restore-test
sudo nginx -t -c /tmp/infra-backup-restore-test/etc/nginx/nginx.conf
~~~

Replace <archive-name> with an actual archive filename. The documented test is not a complete production recovery.

## Log rotation

~~~bash
sudo logrotate -d /etc/logrotate.d/infra-ops
sudo logrotate -f /etc/logrotate.d/infra-ops
ls -lh /opt/infra-ops/logs/
~~~

## Cron

~~~bash
crontab -l
sudo systemctl status cron --no-pager
sudo journalctl -u cron --since "today" --no-pager
~~~

The documented daily schedule is health check 08:00, backup 08:30 and audit report 09:00.

## Windows reports

On the Windows endpoint, run the report collector from elevated PowerShell. Reports are saved under C:\InfraOps\reports and transferred over SSH:

~~~powershell
scp C:\InfraOps\reports\* socadmin@192.168.196.132:/opt/infra-ops/reports/windows/
~~~

## Azure local validation only

~~~powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\azure\scripts\validate.ps1"
~~~

This compiles the Bicep file and checks local JSON files. It does not deploy Azure resources.
