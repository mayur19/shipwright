## Environments

Last updated: YYYY-MM-DD by the `environments` skill.

| | dev | staging | prod |
|---|---|---|---|
| Backend project / deployment | `<id>` | `<id or n/a>` | `<id>` |
| iOS bundle ID | `<base>.dev` | `<base>.staging` | `<base>` |
| Android package | `<base>.dev` | `<base>.staging` | `<base>` |
| Build selector | `<flavor / scheme / EAS profile>` | | |
| Attestation | debug provider | `<monitoring / enforced YYYY-MM-DD>` | `<monitoring / enforced YYYY-MM-DD>` |
| Budget alert | `<amount, thresholds>` | | |
| Access | `<who>` | `<who>` | owners only |

### Run and build

```bash
<run dev>
<build staging>
<build prod>
```

### Secrets (names and locations only, never values)

| Secret | Environment | Lives in | Owner |
|---|---|---|---|
| `<NAME>` | prod | `<secret manager / CI secret>` | `<person>` |

### Rules

- Dev builds never point at the prod backend. The environment is chosen at build
  time, never by a runtime toggle.
- Deploys to staging and prod need explicit confirmation.
- Public client config is committed; secrets never are.
