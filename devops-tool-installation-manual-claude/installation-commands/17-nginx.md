# 17 - Nginx

**Administrator rights needed:** ⚠️ Partly - The user-level part works without administrator rights; system-wide parts (system services, ports below 1024, OS packages) need an administrator.  
**Status:** ✅ **Tested:** the install and verify commands were executed successfully as a normal user *without sudo* (Ubuntu 24.04, x86_64). The commands *for an administrator* were not run.

Installs Nginx from conda-forge into your home directory and runs it as your own user on port 8081 (ports below 1024 need root). Your configuration lives in `~/nginx`.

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
mm_install nginx-env nginx
ln -sfn "$MAMBA_ROOT_PREFIX/envs/nginx-env/sbin/nginx" ~/.local/bin/nginx      # the real binary (the bin/ one is a wrapper that breaks when symlinked)
mkdir -p ~/nginx/conf ~/nginx/logs ~/nginx/html ~/nginx/tmp
if [ ! -e ~/nginx/conf/nginx.conf ]; then
cat > ~/nginx/conf/nginx.conf <<'EOF'
worker_processes 1;
error_log logs/error.log;
pid       logs/nginx.pid;
events { worker_connections 256; }
http {
  access_log logs/access.log;
  client_body_temp_path tmp/client; proxy_temp_path tmp/proxy;
  fastcgi_temp_path tmp/fastcgi; uwsgi_temp_path tmp/uwsgi; scgi_temp_path tmp/scgi;
  server { listen 8081; root html; index index.html; }
}
EOF
echo '<h1>Nginx is working</h1>' > ~/nginx/html/index.html
else echo "Keeping your existing ~/nginx/conf/nginx.conf"; fi
)
```

## Verify

```bash
nginx -v
nginx -p ~/nginx -c conf/nginx.conf -t
```

## Start / test / stop

```bash
nginx -p ~/nginx -c conf/nginx.conf          # start
curl -s http://localhost:8081                  # test
nginx -p ~/nginx -c conf/nginx.conf -s stop     # stop
```

## If an administrator can help

```bash
# With administrator help (port 80/443, system service): Debian/Ubuntu | RHEL family
sudo apt-get install -y nginx && sudo systemctl enable --now nginx
sudo dnf install -y nginx && sudo systemctl enable --now nginx
```

## Uninstall

```bash
nginx -p ~/nginx -c conf/nginx.conf -s stop; rm -f ~/.local/bin/nginx; micromamba env remove -y -n nginx-env     # keep ~/nginx for your config
```

## Notes

- At start-up Nginx may print one alert about `/var/log/nginx/error.log` (its built-in default path before your config is read). It is harmless: your config writes to `~/nginx/logs`.

---
[Back to the index](README.md)
