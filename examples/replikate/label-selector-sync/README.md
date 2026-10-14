# Replikate: sync a ConfigMap by namespace label

Manual section: Replikate manual, Getting started (placeholder, confirm the title).
Based on Replikate v1.4.0 (the annotation prefix is `replikate.ubixsys.com`).

**Needs a running service:** a Kubernetes cluster with Replikate installed
(see the Replikate README, `helm upgrade --install replikate charts/replikate`).

```sh
kubectl create namespace web-demo
kubectl label namespace web-demo team=web
kubectl apply -f configmap.yaml
kubectl get configmap shared-config -n web-demo -o yaml
```

## Expected output

The last command shows a copy in `web-demo` with the same `data` and the label
`replikate.ubixsys.com/managed-by: replikate`. Editing the source updates the copy;
deleting the source (or the annotation) deletes it. Not run against a live cluster
when this was written.
