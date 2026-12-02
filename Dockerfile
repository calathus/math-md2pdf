FROM debian:trixie-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv python3-pip pandoc texlive-xetex texlive-latex-extra texlive-fonts-recommended texlive-science lmodern ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /opt/math-md2pdf
COPY pyproject.toml README.md LICENSE ./
COPY src ./src
RUN python3 -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir . && useradd --system --user-group --no-create-home --shell /usr/sbin/nologin md2pdf
USER md2pdf
EXPOSE 8080
ENV PATH=/opt/venv/bin:$PATH
ENTRYPOINT ["/opt/venv/bin/md2pdf-server", "--host", "0.0.0.0", "--port", "8080"]
