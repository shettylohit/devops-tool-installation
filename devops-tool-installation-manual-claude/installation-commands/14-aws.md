# 14 - AWS

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem.

Installs the AWS CLI v2 for your user and the Session Manager plugin (unpacked from AWS's package without root). No credentials are configured.

## Before you start

1. Use a `bash` terminal (type `bash` first if your shell is something else).
2. Paste the **[common helpers](00-common-helpers.md)** block once in that terminal (it only defines small functions; it installs nothing and needs no root).
3. Behind a company proxy? See *Proxy and certificates* in the [README](README.md).

## Install (no root)

Paste the whole block. It runs in a protected subshell: if a step fails it stops and your terminal stays open.

```bash
(
set -euo pipefail
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
dl "https://awscli.amazonaws.com/awscli-exe-linux-${A_UNAME}.zip" "$T/awscliv2.zip"
unzip_to "$T/awscliv2.zip" "$T"
"$T/aws/install" -i ~/.local/aws-cli -b ~/.local/bin --update

# Session Manager plugin: unpack the package into your home directory (no root)
S="https://s3.amazonaws.com/session-manager-downloads/plugin/latest"
if command -v dpkg-deb >/dev/null 2>&1; then
  if [ "$A_GO" = amd64 ]; then D=ubuntu_64bit; else D=ubuntu_arm64; fi
  dl "$S/$D/session-manager-plugin.deb" "$T/ssm.deb"; dpkg-deb -x "$T/ssm.deb" "$T/ssm"
elif command -v rpm2cpio >/dev/null 2>&1 && command -v cpio >/dev/null 2>&1; then
  if [ "$A_GO" = amd64 ]; then D=linux_64bit; else D=linux_arm64; fi
  dl "$S/$D/session-manager-plugin.rpm" "$T/ssm.rpm"; mkdir -p "$T/ssm"; (cd "$T/ssm" && rpm2cpio "$T/ssm.rpm" | cpio -idm --quiet)
else echo "Need dpkg-deb or rpm2cpio+cpio to unpack the Session Manager plugin"; exit 1; fi
mkdir -p ~/.local/sessionmanagerplugin
cp -r "$T"/ssm/usr/local/sessionmanagerplugin/* ~/.local/sessionmanagerplugin/
ln -sfn ~/.local/sessionmanagerplugin/bin/session-manager-plugin ~/.local/bin/session-manager-plugin
)
```

## Verify

```bash
aws --version; session-manager-plugin --version
```

## Credentials

```bash
aws configure          # asks for keys you type yourself - nothing is stored by these commands
aws sts get-caller-identity
```

## Uninstall

```bash
rm -rf ~/.local/aws-cli ~/.local/sessionmanagerplugin; rm -f ~/.local/bin/{aws,aws_completer,session-manager-plugin}
```

## Notes

- AWS publishes no checksum for these downloads; they come over HTTPS from AWS-owned hosts. AWS also offers an optional GPG signature check for the CLI zip (see its documentation).

---
[Back to the index](README.md)
