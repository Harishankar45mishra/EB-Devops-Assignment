# Enterprise Bot DevOps / Platform Engineer Take-Home

This repository contains my submission for the take-home assignment.

## Repository layout

```text
.
├── setup.sh
├── README.md
├── ANSWERS.md
├── service/
├── chart/
└── lab/
```

## Prerequisites

Install these tools locally before running anything:

- Docker
- kind
- kubectl
- Helm

## Part 1 — Containerized service

The service lives in `service/`.

It exposes:

- `GET /` → JSON response with `app`, `version`, and `pod`
- `GET /healthz` → health check endpoint

The service reads `APP_NAME` and `VERSION` from environment variables.

The container image uses:

- a multi-stage Docker build
- a pinned base image tag
- a non-root user
- a `.dockerignore`

## Part 2 — Helm chart

The Helm chart lives in `chart/`.

It deploys:

- Deployment
- Service
- ConfigMap
- Ingress

Default behavior:

- 2 replicas
- readiness probe on `/healthz`
- liveness probe on `/healthz`
- CPU and memory requests and limits
- configurable image repository and tag
- configurable app name and version
- configurable ingress host

The chart supports overrides through `values.yaml` and `--set`.

## Part 3 — One-command setup

Run:

```bash
chmod +x setup.sh
./setup.sh
```

What it does:

- creates or reuses a kind cluster named `demo`
- installs ingress-nginx
- builds the application image
- loads the image into kind
- installs the Helm chart into namespace `demo`

The script is designed to be idempotent and can be run multiple times. Existing resources are reused where appropriate, allowing the environment to converge to the desired state without requiring manual cleanup.

## Verify Part 1–3

After `./setup.sh`, verify with:

```bash
kubectl get pods -n demo
kubectl get svc -n demo
kubectl get ingress -n demo
curl http://demo.local/
curl http://demo.local/healthz
```

## Part 4 — Debug lab

The lab is in `lab/`.

Run:

```bash
cd lab
./scenario.sh up
./scenario.sh verify
```

The supplied broken environment was investigated and corrected by modifying the Helm chart under `lab/broken-chart/`. The final chart passes all verification checks using `./scenario.sh verify`.

The required session recording is committed in the same folder as:

- `lab/part4-session.log`  
  or
- `lab/part4-session.cast`

The findings for each defect are documented in `lab/FINDINGS.md`.

## Resource requests and limits

The workload is intentionally small, so I used:

- CPU request: `50m`
- CPU limit: `200m`
- Memory request: `64Mi`
- Memory limit: `128Mi`

Why:

- the app is a lightweight HTTP service
- the requests are small enough to schedule easily on a local kind cluster
- the limits leave room for short bursts without overcommitting the node
- the values are reasonable for a demo and safe for the assignment scope

## What I deliberately skipped

I did not add the following production features in the main service/chart:

- Horizontal Pod Autoscaler
- PodDisruptionBudget
- NetworkPolicy
- TLS automation
- Secret management integration
- Metrics and tracing stack
- GitOps delivery
- Progressive delivery
- Image signing

Risk of skipping them:

- no automatic scaling under load
- reduced resilience during voluntary disruptions
- weaker network isolation
- more manual operational effort
- less observability
- less supply-chain hardening

## What I would change for production

For a real production rollout I would add:

- HPA
- PodDisruptionBudget
- NetworkPolicy
- cert-manager or an equivalent TLS workflow
- secret manager integration
- Prometheus/Grafana metrics
- structured logging
- distributed tracing
- CI checks for lint/build/scan
- SBOM generation
- image signing
- GitOps deployment
- safer rollout strategies such as canary or blue/green

## How I used AI

I used ChatGPT to help with:

- reviewing Helm templates
- thinking through Kubernetes debugging steps
- checking documentation wording
- polishing the written answers

All AI suggestions were treated as recommendations. I validated every change locally and only kept changes that I understood and could verify.

## Verification summary

- `./setup.sh` for the main service and chart
- `cd lab && ./scenario.sh up && ./scenario.sh verify` for the debug lab

## Notes

The assignment asks for honest reasoning and real evidence. The debug session recording and findings file are included as requested.
