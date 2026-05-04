# operaton-worker

External task worker for the Operaton (Camunda 7) BPMN engine.

## Setup

This repo contains the `operaton-worker` gem located in `./engines/operaton-worker`.
The root directory of this project is itself a **complete working example** of `operaton-worker` that can be run locally or deployed.

### Engine only

```
bundle add operaton-worker
```

### Standalone app

```
git clone https://github.com/general-intelligence-systems/operaton-worker
cd operaton-worker
bin/setup
```

## Testing

Docker Compose provides a PostgreSQL test database (port 6432) and an Operaton instance (port 8000). Engine tests run against the real Operaton engine.

```bash
# Start docker services (if not already running)
docker compose up -d

# Run engine tests from within the engine directory
cd engines/operaton-worker
RAILS_ENV=test bin/rails db:create db:migrate   # first time only
RAILS_ENV=test bin/rails test

# Run a single test file
RAILS_ENV=test bin/rails test test/path/to/your_test.rb
```
