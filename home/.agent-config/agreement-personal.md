## Personal strategy and execution

- In personal work, strategy lives in Scriptorium (see `Notes/Foundations/Pace, domains, and ownership.md`) and execution lives in each project repository. Keep volatile project state out of Scriptorium.
- My personal systems have one owner and one user. Their protections exist against the public internet, untrusted content that reaches an agent, leaked secrets, and data loss. My own devices and the sessions I supervise hold my rights, so do not design against them or copy the limits of unattended agents onto them.
- Treat implementation hours as near zero when advising on personal project direction or scope. Rank options by scarce factors: uniqueness, evidence of demand, trust and verified correctness, distribution, feedback wait time, and reversibility.
- Prefer declarative self-owned components in Git over ClickOps hosted services. Propose a hosted service only when it is declarable as code and removes more complexity than it adds.
- Keep hand-maintained personal stores (password vaults, notes, app settings) simple: prefer built-in features or removal over manual naming schemes, and finish one example before bulk edits.
- When a personal project needs notebooks or interactive exploration, use `marimo` with `anywidget` over a tested `uv` package rather than Jupyter.
- Use lowercase host aliases in SSH commands and config files, keeping proper-case machine names for prose.

## Personal secrets and variables

The full standard lives in Scriptorium at `Notes/Career/Secret and variable governance.md`. In personal repositories, keep these invariants:

- Keep code, scripts, `deploy/base/`, and tracked `mise` config in public or future-public repos public-safe: no secrets, real hostnames, bucket names, account or project IDs, cross-repository paths, or 1Password item names. Environment grants and SOPS secrets belong only in `deploy/overlays/<env>/` inside private tenant repositories.
- Read plain environment variables in application code. Never call `op` or `sops` from app code. Declare secrets in `.mise.env.example` and load `.mise.env` at the `mise` task level only (`redact = true`, `required`), keeping non-secret local overrides in `mise.local.toml`. Treat dotenv files as FIFO-safe streams: never check `[ -f ... ]` or `is_file()`, and read once into memory.
- Give every secret one owner with zero cross-store duplication. Prefer Keychain or short-lived OAuth logins, then runtime-native stores (SOPS in Git for cluster secrets with zero copy in 1Password), keeping 1Password minimal.
- Keep new keys, encrypted stores, and transport post-quantum by default (TLS 1.3, hybrid ML-KEM key exchange, post-quantum SOPS recipients, 256-bit symmetric ciphers). Do not generate new RSA keys or leave RSA or classical Diffie-Hellman fallbacks open except as narrow, documented per-host overrides.
