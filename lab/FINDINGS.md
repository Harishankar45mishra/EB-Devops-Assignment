# Findings — Part 4 debug lab

## Defect 1

**Symptom**

```text
==> verifying goal state in namespace debug-lab
  FAIL  deployment reporter: 0/1 ready
  FAIL  reporter /report does not return a pod count
```

**Cause**

The reporter workload was not able to serve the expected `/report` behavior correctly while the rest of the namespace was healthy.

**Fix**

Reworked the reporter setup so the workload became Ready and the `/report` endpoint returned the expected response shape.

**How I found it**

I used:

```bash
kubectl logs -n debug-lab deploy/reporter --tail=20
kubectl describe pod -n debug-lab -l app=reporter
kubectl get deploy reporter -n debug-lab -o yaml
./scenario.sh verify
```

---

## Defect 2

**Symptom**

```text
level=WARN msg="upgrade failed" name=debug-lab error="server-side apply failed for object debug-lab/worker apps/v1, Kind=Deployment: Deployment.apps \"worker\" is invalid: spec.template.spec.containers[0].volumeMounts[0].name: Not found: \"tmp\""
```

**Cause**

The worker container mounted `/tmp`, but the matching `emptyDir` volume was missing from the pod spec.

**Fix**

Added the `tmp` volume and kept the `volumeMounts` entry aligned with it.

**How I found it**

The error appeared during `helm upgrade`. I confirmed the rendered manifest with:

```bash
helm template debug-lab broken-chart -n debug-lab
```

and then fixed the deployment template.

---

## Defect 3

**Symptom**

```text
level=WARN msg="upgrade failed" name=debug-lab error="server-side apply failed for object debug-lab/reporter apps/v1, Kind=Deployment: failed to create typed patch object ... duplicate entries for key [name=\"APP_MODE\"] ..."
```

**Cause**

The reporter deployment rendered duplicate environment variables because the template hardcoded env values and also ranged over `.Values.reporter.env`.

**Fix**

Removed the duplicate source of env vars and kept only one env list in the template.

**How I found it**

I compared the live manifest and the Helm-rendered manifest, then saw the duplicate env keys in the `helm upgrade` error.

---

## Defect 4

**Symptom**

```text
level=WARN msg="upgrade failed" name=debug-lab error="... .spec.template.spec.containers[name=\"reporter\"].volumes: field not declared in schema"
```

**Cause**

A `volumes:` block had been placed inside the container spec instead of at `spec.template.spec.volumes`.

**Fix**

Moved the volume definition to the pod spec level and kept only `volumeMounts` inside the container.

**How I found it**

The schema error pointed directly at the invalid field path. I corrected the YAML structure and re-ran the upgrade.

---

## Defect 5

**Symptom**

```text
  FAIL  gateway /status does not report backend=ok
  FAIL  backend does not answer on http://backend:8080/healthz
```

**Cause**

The gateway/backend wiring was wrong in the chart configuration, so gateway traffic did not reach the backend correctly.

**Fix**

Corrected the gateway/backend service wiring and environment values so the gateway could reach the backend service.

**How I found it**

I checked:

```bash
kubectl get svc -n debug-lab
kubectl describe deploy gateway -n debug-lab
kubectl logs -n debug-lab deploy/gateway --tail=20
```

and then verified the fix with `./scenario.sh verify`.

---

## Defect 6

**Symptom**

```text
  FAIL  reporter /report does not return a pod count
```

**Cause**

The reporter endpoint response did not match what the verifier expected.

**Fix**

Changed `/report` to return the exact expected response format and restarted the deployment rollout.

**How I found it**

I checked the verifier logic and then compared the live response against it:

```bash
grep -n 'RP=' scenario.sh
sed -n '40,110p' scenario.sh
kubectl exec -n debug-lab deploy/reporter -c reporter-api -- wget -q -O- http://127.0.0.1:8080/report
kubectl run -n debug-lab --rm -it --restart=Never --image=nicolaka/netshoot api-check -- sh -c 'wget -q -O- -T 6 http://reporter:8080/report'
kubectl rollout restart deploy/reporter -n debug-lab
./scenario.sh verify
```

---

## Notes

The lab was verified at the end with:

```text
ALL GREEN — 11/11 checks passed.
```

The session recording was kept alongside this file as required.