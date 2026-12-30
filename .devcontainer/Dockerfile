FROM mcr.microsoft.com/devcontainers/base:trixie

# AvNav, from the oss.boating repositories (daily and release builds)
COPY oss.boating.gpg /usr/share/keyrings/oss.boating.gpg
RUN chmod 644 /usr/share/keyrings/oss.boating.gpg \
    && for repo in debpreview debian; do \
         echo "deb [signed-by=/usr/share/keyrings/oss.boating.gpg] https://www.free-x.de/$repo trixie main"; \
       done > /etc/apt/sources.list.d/avnav.list \
    && apt-get update \
    && apt-get install -y avnav iproute2 \
    && rm -rf /var/lib/apt/lists/*

# Node
RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Playwright with Chromium; keep the version in step with test/package-lock.json
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
RUN npm install -g playwright@1.63.0 \
    && playwright install --with-deps chromium \
    && rm -rf /var/lib/apt/lists/*

COPY startavnav.sh /startavnav.sh
RUN chmod 755 /startavnav.sh \
    && mkdir -p /var/lib/avnav/plugins /var/lib/avnav/layout \
    && chown -R vscode:vscode /var/lib/avnav
