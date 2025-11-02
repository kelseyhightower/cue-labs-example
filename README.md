# Cue Labs Example

This repo holds a set of configurations that contradict each other. The `nginx.yaml` configuration holds a Kubernetes pod and service manifest that specifics an instance of Nginx running on port 80, and a service definition that exposes the nginx pod across all nodes inside a Kubernetes cluster on port `30000`.

Each node in the Kubernetes cluster is subject to the firewall rules defined in the `firewall.tf` configuration file, which limits which network traffic is allowed to flow to each node. Kubernetes isn't aware of the terraform configuraiton and vice versa. This is a common situation when different tools are used to manage different parts of the infrastructure stack.

The `firewall.tf` terraform configuration only allows traffic on ports `443` and `30001`, which means taffic on port `30000`, which is expected by the Kubernetes configuration, will be blocked.

If this was a production deployment this would result in downtime. To fix this problem either the `firewall.tf` configuration would have to be changed to allow traffic on port `30000`:

```hcl
resource "google_compute_firewall" "default" {
  name    = "production"
  network = google_compute_network.default.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["443", "30001", "30000"]
  }

  source_tags = ["web"]
}
```

or the Kubernetes manifest would need to be updated to match the existing firewall policy:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  type: NodePort
  selector:
    app.kubernetes.io/name: proxy
  ports:
    - port: 80
      targetPort: 80
      nodePort: 30001
```
