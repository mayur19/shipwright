# Shipwright

**Product engineering skills for mobile apps, from idea to App Store and Google Play, and everything after.**

Plenty of people can build an app now. Far fewer know the engineering around it:
how to validate the idea, choose a stack, structure a repo, protect branches, set
up CI, run a release train, get through store review, keep production healthy,
and grow. Shipwright is a set of agent skills that **does that work with you**.
Your agent does the engineering; you make the decisions.

It works in **Claude Code**, **OpenAI Codex** and **Google Antigravity**. They all
use the open [Agent Skills](https://agentskills.io) format.

- **Opinionated:** one recommended way at each step, with the reason.
- **Fitted to your idea:** the stack is recommended from your idea, your skills
  and your constraints, and every later skill adapts to it.
- **Doing mode:** skills create files, run commands and configure services. They stop and ask
  before anything public, paid or hard to undo.
- **Live research:** market and competitor research uses live web and app-store
  data, with sources and dates.
- **Your rules:** no built-in approval policy. Solo founder or team, Shipwright
  asks how you want to work and sets that up.

## Install

### Claude Code

```text
/plugin marketplace add mayur19/shipwright
/plugin install shipwright@shipwright
```

### OpenAI Codex

```bash
codex plugin marketplace add mayur19/shipwright
codex plugin add shipwright@shipwright
```

(Or open `/plugins` inside Codex and install **shipwright** from the list.)

### Google Antigravity

```bash
agy plugin install https://github.com/mayur19/shipwright
```

### Any of them, without plugins

Copy the skills straight into the folders each agent scans:

```bash
git clone https://github.com/mayur19/shipwright.git
cd shipwright

# into one project (run from anywhere, point at your app's repo)
./install.sh --tool all --scope project --project-dir ~/code/my-app

# or for your user, available in every project
./install.sh --tool claude --scope user
./install.sh --tool codex --scope user
./install.sh --tool antigravity --scope user
```

`./install.sh --help` lists options (`--only`, `--link`, `--force`, `--uninstall`, `--dry-run`).

## Quick start

Open your agent in an empty folder (or your existing app) and say:

```text
start shipwright: I want to build an app that helps roommates split bills
```

From then on, ask **"what's next?"** at any time. Shipwright keeps the project's
memory in a `.product/` folder in your repo, so you can switch between Claude,
Codex and Antigravity mid-project and pick up where you left off.

## The journey

| Phase | Skills | What happens |
|---|---|---|
| Setup | `start`, `next` | Interview, project memory, routing |
| Discover | `market-research` | Live competitor, review and demand research → sourced brief |
| Validate | `validate-idea` | Go / pivot / no-go, MVP cut, monetization, kill criteria |
| Stack | `stack-advisor`, `decision-record` | Stack recommended for your idea and team; decisions recorded as ADRs |
| Foundation | `scaffold-project`, `environments` | Project scaffold; dev/staging/prod with separate backends and app IDs |
| Source control | `git-strategy`, `issue-workflow` | Repo, branching, protection *as you choose*, issue forms, PR template |
| Quality | `testing-strategy`, `ci-pipeline` | Test strategy; GitHub Actions with one aggregate check (required only if you choose) |
| Release | `release-flow`, `release-build` | Release candidates, QA, versioning, hotfixes; signed builds to TestFlight and Play |
| Operate | `observability`, `feature-flags`, `incident-runbook` | Crashes and analytics, kill switches and forced update, runbooks |
| Monetize | `monetization`, `compliance` | IAP/subscriptions/ads done right; privacy, deletion, legal pages |
| Distribution | `store-submission` | Listings, privacy declarations, review prep, rejection playbook |
| Admin | `admin-dashboard` | Optional Next.js console for content, users and config |
| Grow | `launch-and-growth` | Landing page, deep links, ASO, launch checklist, funnel review |
| Ongoing | `work-item` | Implement one ticket the agreed way, test first |

Supported stacks in v1:

| Layer | Options |
|---|---|
| Mobile | Flutter · React Native (Expo) · Native (SwiftUI + Kotlin/Compose) |
| Backend | Firebase · Supabase · custom API |
| Admin | Next.js (optional) |
| Code host / CI | GitHub · GitHub Actions |

See [docs/lifecycle.md](docs/lifecycle.md) for how the skills hand off to each
other and what the `.product/` folder contains.

## Safety

The agent acts, but it always asks first before it:

- pushes to a remote, creates a public repo or changes branch protection
- deploys to a shared environment or uploads to App Store Connect or Google Play
- spends money: plans, domains, developer accounts, ads
- deletes data, rotates keys or posts anything publicly

Secrets never go into git or chat. Shipwright never pays for or enrols in anything
on your behalf. Legal templates are starting points, not legal advice.

## Contributing

Skills follow a strict, portable format. Read [CONTRIBUTING.md](CONTRIBUTING.md), then:

```bash
python3 -m unittest discover -s tests
python3 tests/validate.py
```

## License

[MIT](LICENSE)
