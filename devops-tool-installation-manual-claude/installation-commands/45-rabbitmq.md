# 45 - RabbitMQ

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64). The commands *for an administrator* were not run.

Installs RabbitMQ and Erlang from conda-forge into your home directory and runs the broker as your own user. The system service form needs an administrator.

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
mm_install rabbit rabbitmq-server
mkdir -p ~/rabbitmq/data ~/rabbitmq/log
)
```

## Verify

```bash
export PATH="$MAMBA_ROOT_PREFIX/envs/rabbit/bin:$PATH"     # RabbitMQ needs Erlang's tools on the PATH
rabbitmqctl version
erl -noshell -eval 'io:format("Erlang/OTP ~s~n",[erlang:system_info(otp_release)]), halt().' 
```

## Run as your own user (data and logs in ~/rabbitmq)

```bash
export PATH="$MAMBA_ROOT_PREFIX/envs/rabbit/bin:$PATH"
export RABBITMQ_MNESIA_BASE=~/rabbitmq/data RABBITMQ_LOG_BASE=~/rabbitmq/log RABBITMQ_NODENAME=rabbit@localhost
nohup rabbitmq-server > ~/rabbitmq/server.out 2>&1 &
rabbitmqctl -n rabbit@localhost await_startup && rabbitmqctl -n rabbit@localhost status | head -20
# optional web UI on http://localhost:15672 :  rabbitmq-plugins enable rabbitmq_management
# stop:  rabbitmqctl -n rabbit@localhost stop
```

## If an administrator can help

```bash
# With administrator help (Debian/Ubuntu | RHEL family - the RHEL form needs the RabbitMQ team repositories, which the main installer sets up):
sudo apt-get install -y rabbitmq-server && sudo systemctl enable --now rabbitmq-server
bash install.sh --select 45 -y      # from this repository, run by an administrator
```

## Uninstall

```bash
micromamba env remove -y -n rabbit; rm -rf ~/rabbitmq
```

## Notes

- The `PATH` line is needed in each new terminal before using `rabbitmq-server` / `rabbitmqctl` (the tools find Erlang through it).
- RabbitMQ listens on 5672; the built-in `guest` user works from localhost only.

---
[Back to the index](README.md)
