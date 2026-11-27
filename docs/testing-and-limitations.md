# Testing Results and Limitations

## Recorded verification matrix

The project report documents 18 test cases. The summaries below reflect the recorded evidence; they are not claims of production readiness.

| Test | Component | Verification method | Recorded result |
|---|---|---|---|
| T01 | Ubuntu Server | hostnamectl, ip -br addr | System information and interfaces inspected |
| T02 | VMware networking | Windows and Ubuntu network configuration | NAT and Host-Only interfaces identified |
| T03 | SSH service | systemctl status ssh | Active service |
| T04 | SSH key authentication | Windows PowerShell SSH test | Successful public-key login |
| T05 | Nginx service | systemctl status nginx | Active service |
| T06 | Web portal | Browser and curl | Portal accessible; HTTP 200 recorded |
| T07 | UFW firewall | sudo ufw status verbose | Firewall active |
| T08 | Network connectivity | Test-NetConnection | TCP tests on ports 22 and 80 succeeded |
| T09 | System inventory | system_inventory.sh | Inventory report generated |
| T10 | Health monitoring | health_check.sh | Health report generated |
| T11 | Backup creation | backup.sh | Backup archive created |
| T12 | Linux auditing | auditctl -l | Audit rules listed |
| T13 | Windows security auditing | auditpol and PowerShell | Audit policies configured |
| T14 | Central monitoring | central_monitor.sh | Combined monitoring report generated |
| T15 | Backup restoration | tar extraction and nginx -t | Files restored and configuration validated |
| T16 | Log rotation | logrotate | Test log rotation demonstrated |
| T17 | Scheduled maintenance | crontab -l and cron service inspection | Scheduled entries configured |
| T18 | Azure IaC | Bicep build and local validation script | Local validation completed |

## Security and operational observations

### Firewall

The recorded UFW configuration retains general SSH and HTTP allow rules in addition to Host-Only-specific rules. Therefore the project does not claim that SSH and HTTP access were restricted exclusively to the private subnet.

### Azure

The account had no active Azure subscription. The Bicep template was compiled and local files were checked, but there was no Azure provisioning. The Bicep NSG's securityRules array is empty; custom NSG traffic controls were not tested.

### Cron

Cron entries and service/job-related activity were inspected. The screenshots do not prove that all scheduled scripts completed successfully at their configured times.

### Backup recovery

The archive was extracted to a temporary directory and the restored Nginx configuration passed a syntax test. No full production recovery or replacement of the active configuration was demonstrated.

## Project limitations

1. No live Azure deployment due to lack of an active subscription.
2. Azure VM provisioning, NSG enforcement and cloud storage access were not tested.
3. General SSH and HTTP UFW allow rules remain alongside Host-Only-specific rules.
4. Successful completion of each scheduled job at its configured time was not independently demonstrated.
5. Backup extraction and Nginx configuration validation were performed; full production recovery was not demonstrated.
