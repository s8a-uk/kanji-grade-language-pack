# The build: Python with the packages of uv.lock (hashes checked). The project's own code is not copied in; the
# Makefile mounts the repository at /workspace and runs python -P -m kanji_grade_language_pack.
# uv, from its image (a stage of its own, so Dependabot follows it)
FROM ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 AS uv

FROM python:3.15.2-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e
COPY --from=uv /uv /usr/local/bin/uv
ENV UV_PROJECT_ENVIRONMENT=/opt/venv UV_PYTHON_DOWNLOADS=never UV_LINK_MODE=copy UV_NO_CACHE=1
COPY pyproject.toml uv.lock /opt/project/
RUN cd /opt/project && uv sync --frozen --no-install-project
ENV PATH=/opt/venv/bin:$PATH PYTHONPATH=/workspace/src PYTHONDONTWRITEBYTECODE=1
# The user of the host (make passes its UID), so the build writes files the host user owns
ARG UID=1000
RUN useradd --create-home --uid "${UID}" builder
USER builder
WORKDIR /workspace
