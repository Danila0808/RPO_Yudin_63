# Transport Auth Frontend

React frontend for the transport card authorization backend.

## Run with Docker

From the repository root:

```bash
docker compose up --build
```

Available endpoints after startup:

- Frontend UI: `http://localhost:3000`
- Backend API: `https://localhost:8888/api/v1/health`
- Backend Swagger: `https://localhost:8888/api/v1/swagger/index.html`

## How it talks to the backend

The frontend container serves static files with Nginx and proxies browser requests from:

```text
/api/v1/*
```

to the backend container:

```text
https://transport-auth:8888/api/v1/*
```

That means the browser uses the same origin for UI and API calls from the frontend side, so no extra CORS handling is needed in the React app.

## Local frontend development

If you want to run only the frontend dev server:

```bash
cd РПО_front
npm install
npm run dev
```

This repository is configured primarily for Docker-based usage, so the production path is the recommended one.
