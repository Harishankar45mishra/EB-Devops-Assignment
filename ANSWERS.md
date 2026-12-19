# Q1. Gateway API migration with no downtime

I would migrate in small steps, not as a big bang.

First, I would inventory every Ingress: hostnames, paths, TLS, rewrites, auth, rate limits, and any NGINX-specific annotations. Then I would install the Gateway API CRDs and a Gateway controller while keeping `ingress-nginx` running.

Next, I would create the GatewayClass, Gateway, and listeners for HTTP and HTTPS. I would validate that the new Gateway is healthy before moving any real traffic.

After that, I would migrate one application at a time from Ingress to HTTPRoute. I would start with a low-risk service, compare behavior carefully, and only then move to the next one. After each migration I would check routing, TLS termination, redirects, and application logs/metrics.

During the transition, both controllers would run in parallel so rollback is simple: point traffic back to the old Ingress if something breaks.

What I expect to break:
NGINX-specific annotations may not map directly to Gateway API. Path matching and rewrite behavior may change. Some auth or rate-limit settings may need new policy objects. TLS configuration may need adjustment. Monitoring and alerts may also need updates.

Once all routes are verified, I would remove the old Ingress objects and decommission `ingress-nginx`.