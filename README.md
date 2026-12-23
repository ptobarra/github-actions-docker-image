# CI/CD for a Dockerized Flask App

[![CI/CD](https://github.com/ptobarra/github-actions-docker-image/actions/workflows/cicd.yml/badge.svg?branch=main)](https://github.com/ptobarra/github-actions-docker-image/actions/workflows/cicd.yml)
[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-flasktest--app-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/ptobarra/flasktest-app)
![Python 3.12](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)

A GitHub Actions pipeline that tests a Python web service, checks that its Docker image builds, and publishes the image to Docker Hub on every push to `main`.

The service is a one-endpoint Flask app, kept small on purpose: the focus of this project is the delivery pipeline. The same pattern can be used to ship a model-serving API.

## Try it

With Docker installed, run the published image:

```bash
docker run --rm -p 5000:5000 ptobarra/flasktest-app:latest
```

Then open <http://localhost:5000>, or run `curl localhost:5000`. It returns `Hello World!`.

## Pipeline

```mermaid
flowchart LR
    A[Push or pull request] --> B[docker-build<br/>build the image]
    A --> C[build-and-test<br/>run pytest]
    B --> D{Both passed and<br/>push to main?}
    C --> D
    D -- Yes --> E[build-and-publish<br/>push to Docker Hub]
    D -- No --> F[Nothing is published]
```

| Job | Runs on | What it does |
|---|---|---|
| `docker-build` | Pushes to `main` and pull requests | Checks that the Dockerfile builds |
| `build-and-test` | Pushes to `main` and pull requests | Installs the locked dependencies and runs the tests |
| `build-and-publish` | Pushes to `main`, once both jobs above pass | Builds the image and pushes it to Docker Hub |

The full workflow is in [cicd.yml](.github/workflows/cicd.yml).

## Design decisions

- **Reproducible installs.** CI and the Docker image both install from `uv.lock` with `--locked`, so an out-of-date lockfile fails the build instead of silently changing versions.
- **Publishing is gated.** An image is published only if the tests pass and the Dockerfile builds. Pull requests are checked but never publish.
- **Faster image rebuilds.** Dependencies are installed in their own Docker layer, before the source code is copied, so code changes don't reinstall them.
- **Runtime dependencies only.** The image is based on `python:3.12-slim` and leaves out development tools such as pytest.
- **Limited credentials.** Docker Hub credentials are stored as GitHub Actions secrets, and the workflow's GitHub token has read-only access to the repository contents.

## Tech stack

Python 3.12 · Flask · pytest · uv · Docker · GitHub Actions · Docker Hub

## Local development

Requires [uv](https://docs.astral.sh/uv/getting-started/installation/).

```bash
git clone https://github.com/ptobarra/github-actions-docker-image.git
cd github-actions-docker-image

uv sync --locked                                       # install dependencies
uv run pytest                                          # run the tests
uv run python -m github_actions_docker_image.app       # start the app on port 5000
```

To build and run the image locally:

```bash
docker build -t flasktest-app .
docker run --rm -p 5000:5000 flasktest-app
```

To publish from your own fork, enable GitHub Actions and add two repository secrets: `DOCKER_USERNAME` (your Docker Hub username) and `DOCKER_PASSWORD` (a Docker Hub access token with read and write permission).

## Project structure

```text
.
├── .github/workflows/cicd.yml          # CI/CD pipeline
├── src/github_actions_docker_image/
│   └── app.py                          # Flask app
├── tests/test_app.py                   # endpoint test
├── Dockerfile
├── pyproject.toml                      # project metadata and dependencies
└── uv.lock                             # exact dependency versions
```

## Possible next steps

- Tag images with the commit SHA as well as `latest`, so that any release can be traced and rolled back
- Serve the app with Gunicorn instead of Flask's development server
- Run the container as a non-root user and scan the image for vulnerabilities
- Replace the demo endpoint with a model prediction endpoint and a health check

## Author

**Pedro Tobarra** · [LinkedIn](https://www.linkedin.com/in/ptobarra/) · [GitHub](https://github.com/ptobarra) · [Docker Hub](https://hub.docker.com/u/ptobarra)
