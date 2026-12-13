# Cluster and cloud tools: prerequisites and deployment notes

The installer intentionally separates installing a CLI from deploying a service into a cluster.
A successful CLI installation does **not** mean the server/control plane is installed.

## General prerequisites

- A reachable Kubernetes cluster and a working kubeconfig (`kubectl cluster-info`).
- An identity with least-privilege permissions for the target cluster/cloud.
- A supported Kubernetes version for the selected chart/operator.
- Backups and a rollback plan before changing a production cluster.
- Pin chart/image versions for production; examples using `latest` are lab-only.

## Argo CD

Install the CLI with `scripts/level-2/argocd.sh`. Then deploy the server in a test cluster:

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl get pods -n argocd
```

Use the official Argo CD documentation to configure ingress, TLS, SSO and initial credentials before production.

## Istio

Install `istioctl`, then run pre-checks and choose a profile:

```bash
istioctl x precheck
istioctl install --set profile=demo
kubectl get pods -n istio-system
```

The demo profile is for learning, not production.

## Cilium

Install Cilium CLI, then follow the official Cilium install guide for your cluster distribution and CNI. Replacing a cluster's CNI is a high-impact change; do not run `cilium install` blindly on an existing cluster.

## Linkerd

Install the CLI, then:

```bash
linkerd check --pre
linkerd install | kubectl apply -f -
linkerd check
```

Review the compatibility matrix and production trust configuration first.

## Kyverno

Install CLI, then deploy the policy engine using the official Helm chart:

```bash
helm repo add kyverno https://kyverno.github.io/kyverno/
helm repo update
helm install kyverno kyverno/kyverno -n kyverno --create-namespace
```

## Crossplane

Install Helm, then follow the Crossplane release-specific chart instructions. Crossplane needs cloud provider credentials and carefully scoped IAM roles before provisioning cloud resources.

## Karpenter (EKS)

Karpenter requires an EKS cluster, AWS IAM roles/policies, an instance profile or node role, subnet/security-group discovery tags, CRDs and a version-matched chart. Use the official EKS Karpenter getting-started guide; do not deploy using generic credentials.

## Kubecost

Install Helm, then use the official Kubecost chart and configure cloud billing integrations if required. A small lab install can be started with the chart repository documented by Kubecost; production needs resource sizing and persistent storage.

## Velero

The CLI is installed by this repository. Before `velero install`, configure an object storage bucket, provider plugin, IAM permissions and a cluster-specific backup location. Test restores, not just backups.

## AWS ECR and CloudFormation

These are AWS-managed services, not daemons to install on Ubuntu. The repository installs AWS CLI. Configure an IAM role/profile and region, then use commands such as:

```bash
aws sts get-caller-identity
aws ecr describe-repositories --region us-east-1
aws cloudformation list-stacks --region us-east-1
```

Prefer EC2 instance profiles / IAM roles over static access keys.
