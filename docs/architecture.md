# Lab Architecture

## Local VMware environment

The implementation used VMware Workstation on a Windows 11 host. The virtualized environment contained Ubuntu Server, Windows 10 Pro and Kali Linux. Ubuntu on WSL 2 was used as the Linux development and scripting environment.

| Node | Role | Recorded resources |
|---|---|---|
| Windows 11 host | VM management, development and project workspace | Intel Core i5-1135G7 host |
| Ubuntu Server VM | Linux services, SSH, Nginx, UFW, auditd, automation and backup | 4 GB RAM, 4 vCPU, 80 GB disk |
| Windows 10 Pro VM | Endpoint administration, Windows auditing and event collection | 2 GB RAM, 2 vCPU, 32 GB disk |
| Kali Linux VM | Security and network testing environment | 2 GB RAM, 2 vCPU, approx. 80 GB disk |
| Ubuntu WSL 2 | Bash development and infrastructure audit workspace | Ubuntu 24.04.4 LTS |

## Virtual networks

| VMware network | Mode | Subnet |
|---|---|---|
| VMnet1 | Host-Only | 192.168.183.0/24 |
| VMnet8 | NAT | 192.168.196.0/24 |

Recorded addresses:
- Ubuntu NAT: 192.168.196.132
- Ubuntu Host-Only: 192.168.183.129
- Windows NAT: 192.168.196.129
- Windows Host-Only: 192.168.183.130

## Local service relationships

- Windows host connects to Ubuntu Server over SSH.
- Ubuntu Server hosts the Infrastructure Operations Portal through Nginx.
- Windows PowerShell collects Windows Security and PowerShell operational events.
- Windows-generated reports are transferred to Ubuntu using SCP.
- The Ubuntu central monitoring script consolidates Ubuntu health information and selected Windows report information.

## Azure network design (not deployed)

The proposed Azure design includes a VNet, workload subnet and NSG. The recorded Bicep template defines those network resources and associates the NSG with the subnet. The NSG's securityRules array is empty.

The project report also describes possible VM, NIC, public IP, storage account and boot diagnostics components as part of the wider proposed architecture. Those components are not defined in the recorded Bicep template. No Azure deployment was performed because the authenticated account had no active subscription.
