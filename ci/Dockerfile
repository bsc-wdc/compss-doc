# Docker image for building the COMPSs documentation.
#
# Build and push it manually (only when dependencies change):
#
#   docker login registry.gitlab.bsc.es
#   docker build -f ci/Dockerfile -t registry.gitlab.bsc.es/wdc/compss/documentation/ci:latest .
#   docker push registry.gitlab.bsc.es/wdc/compss/documentation/ci:latest
#
# The image is used by .gitlab-ci.yml jobs.

FROM python:3.12

# System dependencies for building the documentation
RUN apt-get update && apt-get install -y --no-install-recommends \
        pandoc \
        hunspell-en-us \
        libenchant-2-2 \
        texlive-latex-extra \
        texlive-fonts-recommended \
        texlive-latex-recommended \
        texlive-plain-generic \
        latexmk \
        imagemagick \
        librsvg2-bin \
    && rm -rf /var/lib/apt/lists/*

# Python dependencies (pinned in the image, rebuild when doc/requirements.txt changes)
COPY doc/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

WORKDIR /docs
