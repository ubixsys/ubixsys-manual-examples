# Replikate: sync a Secret into every namespace

Manual section: Replikate manual, Getting started (placeholder, confirm the title).
Based on Replikate v1.4.0.

**Needs a running service:** a Kubernetes cluster with Replikate installed.

```sh
kubectl apply -f secret.yaml
kubectl get secret shared-token --all-namespaces
```

## Expected output

One `shared-token` Secret per namespace, including namespaces created later.
Replikate never overwrites an object it does not manage; a clash emits a
`Conflict` event instead. Not run against a live cluster when this was written.
