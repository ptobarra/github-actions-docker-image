# Use the official Python image from the Docker Hub
FROM python:3.12-slim

# Add uv to the image
COPY --from=ghcr.io/astral-sh/uv:0.13.10 /uv /uvx /bin/

# Set the working directory and uv settings
WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

# Install dependencies before copying your code
# Install dependencies first (cached unless pyproject.toml/uv.lock change)
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project    

# Copy the project and install it
# Copy the code and install your package
COPY . .
RUN uv sync --locked --no-dev

# Put the virtual environment on the PATH
ENV PATH="/app/.venv/bin:$PATH"

# Make port 5000 available to the world outside this container (Expose the port)
EXPOSE 5000

# Run app.py when the container launches (Set the start command)
CMD ["python", "-m", "github_actions_docker_image.app"]
