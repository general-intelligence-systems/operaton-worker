# operaton-worker

External task worker for the Operaton (Camunda 7) BPMN engine.

## Setup

This repo contains two engines in `./engines/`:

- **operaton-worker** — external task worker client and poller for Operaton
- **bpmn-js-rails** — bpmn.io diagram editor and viewer for Rails

The root directory is itself a **complete working example** that can be run locally or deployed.

### Engines only

```
bundle add operaton-worker bpmn-js-rails
bin/rails operaton:install:migrations
bin/rails bpmn_js_rails:install:migrations
bin/rails db:migrate
```

### Standalone app

```
git clone https://github.com/general-intelligence-systems/operaton-worker
cd operaton-worker
bin/setup
```

## Testing

Docker Compose provides a PostgreSQL test database (port 6432) and an Operaton instance (port 8080). Engine tests run against the real Operaton engine.

```bash
# Start docker services (if not already running)
docker compose up -d

# Run engine tests from within the engine directory
cd engines/operaton-worker
RAILS_ENV=test bin/rails db:create db:migrate   # first time only
RAILS_ENV=test bin/rails test

# Run a single test file
RAILS_ENV=test bin/rails test test/operaton/client_test.rb
```
