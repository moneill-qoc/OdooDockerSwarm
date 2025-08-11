FROM odoo:18.0

USER root

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Chicago

# Set timezone
RUN apt-get update && \
    ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && echo ${TZ} > /etc/timezone && \
    apt-get install -y --no-install-recommends tzdata && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Install build dependencies for python-ldap
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    build-essential \
    python3-dev \
    libldap2-dev \
    libsasl2-dev \
    libssl-dev && \
    rm -rf /var/lib/apt/lists/*

# Install packages to troubleshoot containers
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git \
    curl \
    vim \
    netcat-openbsd \
    bind9-host && \
    rm -rf /var/lib/apt/lists/* 

# Install Odoo community requirements
RUN curl -sS https://raw.githubusercontent.com/odoo/odoo/18.0/requirements.txt -o requirements.txt && \
    pip3 install --no-cache-dir --break-system-packages -r requirements.txt && \
    rm requirements.txt

# Remove build tools to reduce image size
RUN apt-get purge -y build-essential python3-dev libldap2-dev libsasl2-dev libssl-dev && \
    apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

# Copy configuration files
COPY ./config/odoo.conf /etc/odoo/

# Ensure correct ownership of config files
RUN chown odoo:odoo /etc/odoo/odoo.conf 

# Copy entrypoint scripts
COPY ./scripts/odoo-entrypoint.sh /odoo-entrypoint.sh

# Set executable permissions and ownership
RUN chmod +x /odoo-entrypoint.sh && \
    chown odoo:odoo /odoo-entrypoint.sh

# Accept GitHub credentials as build arguments
ARG GITHUB_USER
ARG GITHUB_TOKEN

# Use the credentials to clone the OdooEnterprise repo
RUN git clone -b 18.0 https://${GITHUB_USER}:${GITHUB_TOKEN}@github.com/odoo/enterprise.git /mnt/enterprise-addons && \
    chown -R odoo /mnt/enterprise-addons

# Clone custom addons repo and copy only the addons folder
RUN git clone --depth 1 -b V18-Latest https://${GITHUB_USER}:${GITHUB_TOKEN}@github.com/QOC-Innovations/NodeApp.git /mnt/qoc-addons || (echo "❌ Git clone for custom addons failed" && exit 1) && \
    chown -R odoo /mnt/qoc-addons 

# Set proper permissions and working directory
WORKDIR /opt/odoo
VOLUME ["/var/lib/odoo", "/mnt/extra-addons"]

# Add enterprise path to config (or do this in your odoo.conf)
ENV ODOO_RC=/etc/odoo/odoo.conf

USER odoo

ENTRYPOINT ["/odoo-entrypoint.sh"]
CMD ["odoo"]

