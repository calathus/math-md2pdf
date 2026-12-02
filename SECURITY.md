# Security policy

This project is for trusted users on a local machine or restricted LAN. Do not expose the built-in HTTP server to the public Internet, untrusted users, or untrusted Markdown. Do not treat it as a secure TeX sandbox.

The web converter uses a fresh temporary directory, drops metadata, rejects parsed images and raw content, disables Pandoc raw input extensions, enables Pandoc sandbox mode and disables TeX shell escape. It sets `openin_any=p` and `openout_any=p` for the web subprocess and applies conversion timeouts. The systemd and Docker recipes add unprivileged execution and resource limits. These measures reduce risk but do not guarantee confinement, prevent all file access, or limit all resource exhaustion. Pandoc's sandbox does not confine external PDF engines or Lua filters. The CLI intentionally permits trusted local Pandoc features. Web API headers are not credentials, and no authentication or TLS is provided.

Deploy in a dedicated or low-trust LXC or Docker environment with no confidential files, no privileged mounts, and firewall restrictions. Restrict outbound access where possible. Avoid compiling untrusted documents. Do not log or share sensitive compiler diagnostics. Before public multi-user deployment, implement authentication, per-job OS isolation with no network or sensitive filesystem access, storage quotas, rate limits, and an independent security review.

For vulnerability reporting, contact the repository maintainer privately; enable GitHub private vulnerability reporting when publishing if available. No public issue should contain a secret or sensitive document.
