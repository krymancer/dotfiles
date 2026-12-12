---
name: homelab
description: Operate krymancer's homelab (Proxmox, k3s, ArgoCD, Traefik, Cloudflare Tunnel, Tailscale). Use when debugging a self-hosted service, adding or changing an app in the cluster, checking ArgoCD sync, touching Terraform for the Proxmox guests, or when the user mentions the homelab, k3s, a *.homelab.krymancer.dev URL or one of its apps.
---

# Homelab

Repo: `{{ .fleet.infra_repo }}`, cloned at `{{ .fleet.infra_dir }}` (clone it there if missing).
Check the working tree and fetch the latest main before editing. Read `AGENTS.md` if present.
Use the current manifests in `k8s/` and the instructions in `terraform/README.md`.

kubectl needs `KUBECONFIG=~/.kube/config-k3s` (fish and the managed PowerShell profile set it when present).
There is one cluster: VM 220 on `alt`, at 192.168.0.20. It is live, so treat every change as production.

## Debug a service

1. `kubectl -n argocd get application <app>`: Synced/Healthy? If OutOfSync or Degraded:
   `kubectl -n argocd describe application <app>` and look at the conditions.
2. `kubectl -n <app> get pods,svc,ingress,pvc` and `kubectl -n <app> describe pod <pod>`.
3. `kubectl -n <app> logs deploy/<name> --tail=200` (add `--previous` after a crash).
4. Unreachable URL: check the ingress host, the `homelab-wildcard-tls` secret in the namespace
   (Reflector copies it there only if the namespace is in the reflector lists in
   `k8s/apps/cert-manager/wildcard-cert.yaml`), and the `lan-only` middleware.
5. Check Grafana (`grafana.homelab.krymancer.dev`) and pod events for failed probes.

Reading is fine. To fix something, propose a change through Git (ArgoCD selfHeal reverts manual
edits). Confirm disruptive runtime actions such as restarts or pod deletion with the user first.

## Add a service

Follow the pattern of an existing app of the same shape (e.g. `k8s/apps/compass`):

1. `k8s/apps/<app>/`: namespace, deployment (image pinned by digest or exact tag), service, pvc
   if stateful, ingress for `<app>.homelab.krymancer.dev` with `secretName: homelab-wildcard-tls`,
   `ingressClassName: traefik`, entrypoint `websecure`, and the `lan-only` middleware unless it
   must be public.
2. `k8s/argocd/apps/<app>.yaml`: Application pointing at that path (`CreateNamespace=true`).
3. Add the namespace to both reflector lists in `k8s/apps/cert-manager/wildcard-cert.yaml`.
4. DNS: add `192.168.0.20 <app>.homelab.krymancer.dev` to `k8s/apps/pihole/configmap.yaml`.
5. Secrets: commit a `*-secret.example.yaml`, never the real one. Create the real Secret with
   `kubectl` and tell the user which command to run if it needs a value only they have.
6. Public exposure only through `k8s/apps/cloudflared/configmap.yaml`, and only if the user asks.

## Terraform (Proxmox)

One Proxmox host, `alt` (192.168.0.11). `terraform/README.md` is the reference: read it first.

- Run only on the LAN with an SSH agent loaded. Never apply from a cloud agent.
  Confirm the current state before planning. The README documents a NAS backup on `alt`.
  Stop if state is missing, stale or does not include VM 220.
- Always show `terraform plan` and get the user's OK before `apply`.
- Stop if a plan replaces or destroys VM 220 (the cluster). Never
  `-replace` `proxmox_virtual_environment_vm.k3s`: that reinstalls it and destroys the cluster.
- Keep `bootstrap = false` on the live cluster. VM 300 is an optional GPU scaffold, disabled by default.
- VM 230 (Librae runner) is not managed by Terraform.
