# Weather PoC

[Scott Covert](https://www.linkedin.com/in/scottbcovert/)

Weather by zip code, inside Salesforce. Type a zip into the **Weather PoC** app (or drop the
weather card on a record page) and get current conditions from the National Weather Service.

```
zip code ──▶ api.zippopotam.us ──▶ lat/lon ──▶ api.weather.gov/points ──▶ forecast grid
                                                                              │
        weatherSearch LWC ◀── WeatherService.getCurrentConditions ◀───────────┘
```

Both APIs are keyless — no credentials, tokens, or named credentials required.

## Quick start

```sh
sf org create scratch -f config/project-scratch-def.json -a weather-poc-org --set-default
sf project deploy start
sf org assign permset -n Weather_User
sf apex run --file scripts/apex/smoke.apex   # current conditions for Miami, 33101
sf org open                                   # App Launcher -> "Weather PoC"
```

## Development workflow

This project uses a **worktree-per-feature** workflow: every branch gets its own git worktree
and its own scratch org, so features are built, deployed, and manually tested in parallel —
no stashing, no branch switching, no redeploy churn on a shared org.

```sh
export DEVHUB_ALIAS=<your devhub alias>   # or: sf config set target-dev-hub <alias> --global

npm run dev -- feature/forecast    # worktree at ../weather-poc-feature-forecast + its own org
npm run dev:all                    # spin up a dev environment for every open feature spec
git worktree list
npm run dev:reset                  # tear down all worktrees, branches, and scratch orgs
```

Each worktree's scratch org is set as that directory's local default (`.sf/config.json` is
per-directory), so `sf project deploy start` in any worktree targets the right org. Merge a
feature branch only after its change has been deployed and manually verified in its own org.

Open feature specs live in [`docs/features/`](docs/features/) — each is written so it can be
handed straight to a developer or a coding agent.

## Credits

The original zip-to-weather integration was built live by **Jack Gimbert** on the Walters954
channel: [*He Built a $50,000 Salesforce Feature in an Afternoon Using Claude Code*](https://www.youtube.com/watch?v=XDDQHpT6a0E).
This recreation continues that build — it was extended live (three worktrees, three agents,
three scratch orgs at once) on the **Revenue Engineering podcast**.
