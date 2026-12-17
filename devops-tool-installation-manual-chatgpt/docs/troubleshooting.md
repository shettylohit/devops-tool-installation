# Troubleshooting

## Permission denied

Start the installer with `bash install.sh`; it repairs executable bits for itself and all child scripts. Use an account with sudo privileges or run an explicitly trusted script as root.

## Unsupported package manager

The installer supports apt, dnf and yum. Alpine, SUSE and non-Linux hosts are outside the current support matrix.

## Download or release asset not found

Upstream release names and version APIs can change. Check the vendor release page, set the relevant version override (for example `HELM_VERSION`), and retry. Review the log before rerunning.

## Service did not start

Automatic startup requires systemd. Check `systemctl status SERVICE` and `journalctl -u SERVICE`. CLI-only tools do not run as services.

## Kubernetes tool says cluster required

Check `kubectl config get-contexts` and `kubectl config current-context`. The scripts avoid automatically deploying cluster components to prevent modifying an unintended cluster.

## AWS authorization errors

Prefer an EC2 instance profile with least-privilege IAM permissions. Check `aws sts get-caller-identity`; do not place access keys in repository files or logs.

## Inspect logs

```bash
ls -lt logs/
tail -n 100 logs/install-*.log
```

A failed item does not prevent later selected items from running. Review the failure details and rerun only the failed selection.
