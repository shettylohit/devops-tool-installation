# Manual installation commands — all 50 tools

This folder provides copy/paste alternatives for the 50 entries in the installer. The original `install.sh`, `scripts/`, and `lib/` files are retained unchanged.

## How to use

1. Open `LINUX-COMMANDS.md` or `WINDOWS-COMMANDS.md`.
2. Find the matching tool number.
3. Copy commands into the terminal manually, one block at a time.
4. Check the verification command.
5. If a command needs elevation, stop and request IT approval.

## Important scope notes

- “All Linux versions” cannot be guaranteed by one command: package managers, libc versions, architectures and vendor support differ. The Linux notes favor user-local binaries/virtual environments when practical and identify admin-only cases.
- Windows commands are PowerShell-oriented. Some tools are Linux-only, server products, cloud services, or Kubernetes controllers rather than native Windows applications.
- User-local installs do not bypass corporate application allow-lists, proxy rules, execution policies, endpoint protection, or software approval requirements.
- Services, drivers, protected ports, firewall rules, system packages, and cluster/cloud resources may require IT, root/admin, IAM, or Kubernetes RBAC.
- Never paste credentials or registration tokens into shared files or command history.

## Files

- [Linux commands](./LINUX-COMMANDS.md)
- [Windows PowerShell commands](./WINDOWS-COMMANDS.md)
- [Privilege matrix](./PRIVILEGE-MATRIX.md)
