# 41 - Falco

**Administrator rights needed:** ❌ Yes - This cannot be done without administrator rights. Below are what you *can* do, and the exact commands to give to an administrator.  
**Status:** ⚠️ **Not executed here:** the vendor's download site could not be reached from the environment where these files were prepared. The commands follow the vendor's documented URLs and use the same download locations and checksum sources as the scripts in `scripts/`. Please report any problem. The commands *for an administrator* were not run.

Falco watches kernel events through an eBPF driver, which needs administrator rights to load. It cannot run without them. An administrator can install it with the commands below; the same package can also be installed with `bash install.sh --select 41 -y` from this repository. Needs kernel 5.8+ with BTF.

## Before you start

1. Use a `bash` terminal (type `bash` first if your shell is something else).
2. Paste the **[common helpers](00-common-helpers.md)** block once in that terminal (it only defines small functions; it installs nothing and needs no root).
3. Behind a company proxy? See *Proxy and certificates* in the [README](README.md).

## Install (no root)

Paste the whole block. It runs in a protected subshell: if a step fails it stops and your terminal stays open.

```bash
# Nothing here can be done without administrator rights. Check the kernel first (you can run this yourself):
uname -r; [ -e /sys/kernel/btf/vmlinux ] && echo "BTF available: OK" || echo "No BTF: the modern eBPF driver will not work on this kernel"
```

## Verify

```bash
falco --version
```

## Commands for an administrator - Debian / Ubuntu

```bash
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo tee /etc/apt/keyrings/falcosecurity.asc >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/falcosecurity.asc] https://download.falco.org/packages/deb stable main" | sudo tee /etc/apt/sources.list.d/falcosecurity.list
sudo apt-get update
sudo FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y falco
sudo systemctl enable --now falco-modern-bpf
```

## Commands for an administrator - RHEL / Rocky / Alma / Amazon Linux

```bash
sudo rpm --import https://falco.org/repo/falcosecurity-packages.asc
sudo curl -fsSL -o /etc/yum.repos.d/falcosecurity.repo https://falco.org/repo/falcosecurity-rpm.repo
sudo FALCO_DRIVER_CHOICE=modern_ebpf dnf install -y falco      # may need EPEL for 'dkms'
sudo systemctl enable --now falco-modern-bpf
```

## Uninstall

```bash
# administrator: sudo apt-get remove -y falco   |   sudo dnf remove -y falco
```

## Notes

- Alternative without root: Falco can run as a container or in a Kubernetes cluster if your platform team allows privileged workloads.

---
[Back to the index](README.md)
