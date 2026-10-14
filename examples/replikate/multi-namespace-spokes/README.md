# Replikate: several namespaces per spoke cluster

Manual section: Replikate manual, Cross-cluster replication (placeholder, confirm the title).
Requires Replikate v1.4.0 or later: repeating a cluster in `target-clusters` was added
in 1.4.0. Earlier versions kept only the last entry per cluster.

**Needs a running service:** a hub cluster running Replikate with cross-cluster
enabled, and spoke clusters `spoke-a` and `spoke-b` registered as described in the
Replikate repo's `deploy/spoke-rbac.yaml`.

```sh
kubectl --context hub apply -f configmap.yaml
kubectl --context spoke-b get configmap shared-config -n shared
kubectl --context spoke-b get configmap shared-config -n web
kubectl --context spoke-a get configmap shared-config -n default
```

## Expected output

`spoke-b` has a copy in both `shared` and `web`; `spoke-a` has one in `default` (a
bare cluster name means the source's own namespace). Dropping one entry prunes just
that copy. Not run against live clusters when this was written.
