# battery-stat-server

Collects MacBook battery samples into ClickHouse. The macOS agent that sends them
lives in [`agent/`](agent/README.md).

## API

- `POST /api/battery/health`: one sample as JSON (snake_case fields of
  [`BatteryHealth`](model/src/lib.rs)), answered with `201`. `date_time` is the sampling
  time in unix seconds; if it's missing, the time of arrival is used.
  When `API_TOKEN` is set, requests must carry `Authorization: Bearer <API_TOKEN>`.
- `POST /api/battery/health/batch`: a JSON array of samples, saved in one insert. The agent
  sends its offline queue this way, up to 500 at a time.
- `GET /ping`: `200` if ClickHouse answers, `503` if not. The Docker health check uses it.

## Configuration

| env | default |
|---|---|
| `CH_URL` | `http://localhost:8123` |
| `CH_DB` | `default` |
| `CH_USER` / `CH_PASSWORD` | `default` / empty |
| `API_TOKEN` | unset (no auth, logged as a warning) |
| `PORT` | `8080` |

## Schema

Table `battery_health` (MergeTree, `ORDER BY (device_id, date_time)`). Its
history is in [`migrations/`](migrations/). New migrations are applied by hand
before deploying the code that needs them.

## Deploy

Pushing to `main` builds `ghcr.io/centralhardware/rustbatterystatserver` and
triggers the Coolify deploy hook. Changes that touch only `agent/`, `migrations/`
or docs don't trigger a deploy.

## License

AGPL-3.0, see [LICENSE](LICENSE).
