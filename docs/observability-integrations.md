# Hosted observability integrations

## Datadog

Set the API key and site only in your shell/session or secret manager; never commit them:

```bash
export DD_API_KEY='REDACTED'
export DD_SITE='datadoghq.com'
ASSUME_YES=1 bash scripts/level-3/datadog.sh
sudo datadog-agent status
```

Use a restricted API key and follow the vendor's region-specific site setting.

## Dynatrace

Dynatrace OneAgent installers are tenant- and environment-specific. Generate the Linux installer and token from your Dynatrace environment, validate the command against the vendor docs, and store the token in a secret manager. Do not paste tokens into Git or shell history.

## GitHub Actions and GitLab CI/CD

These are hosted CI/CD platforms. A local Linux host only needs a self-hosted runner when you intentionally choose that architecture. Create the runner registration from the platform UI; tokens are short-lived secrets and must not be stored in this repository.
