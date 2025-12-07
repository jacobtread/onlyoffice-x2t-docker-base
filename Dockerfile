FROM debian:bookworm-slim

ENV LANG=en_US.UTF-8 LANGUAGE=en_US:en LC_ALL=en_US.UTF-8 DEBIAN_FRONTEND=noninteractive

ARG ONLYOFFICE_VALUE=onlyoffice
COPY fonts/ /usr/share/fonts/truetype/

# Install fonts and system dependencies
RUN echo "#!/bin/sh\nexit 0" > /usr/sbin/policy-rc.d && \
    apt-get -y update && \
    apt-get -yq install wget apt-transport-https gnupg locales lsb-release && \
    echo "deb http://deb.debian.org/debian bookworm contrib" >> /etc/apt/sources.list && \
    wget -q -O /tmp/microsoft.asc https://packages.microsoft.com/keys/microsoft.asc && \
    gpg --dearmor -o /usr/share/keyrings/microsoft-prod.gpg < /tmp/microsoft.asc && \
    echo "deb [signed-by=/usr/share/keyrings/microsoft-prod.gpg] https://packages.microsoft.com/debian/12/prod bookworm main" > /etc/apt/sources.list.d/mssql-release.list && \
    apt-get -y update && \
    locale-gen en_US.UTF-8 && \
    echo ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true | debconf-set-selections && \
    ACCEPT_EULA=Y apt-get -yq install \
    bomstrip \
    libaio1 \
    libasound2 \
    libboost-regex-dev \
    libcairo2 \
    libcurl3-gnutls \
    libcurl4 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libstdc++6 \
    libxml2 \
    libxss1 \
    libxtst6 \
    ttf-mscorefonts-installer \
    unixodbc-dev \
    unzip \
    xvfb \
    xxd \
    zlib1g || dpkg --configure -a && \
    # Added dpkg --configure -a to handle installation issues with rabbitmq-server on arm64 architecture
    if [  $(find /usr/share/fonts/truetype/msttcorefonts -maxdepth 1 -type f -iname '*.ttf' | wc -l) -lt 30 ]; \
    then echo 'msttcorefonts failed to download'; exit 1; fi  && \
    find /usr/lib /lib -name "libaio.so.1" -exec bash -c 'ln -sf "$0" "$(dirname "$0")/libaio.so.1"' {} \; && \
    rm -rf /var/lib/apt/lists/*

ARG PACKAGE_VERSION=9.2.0-98
ARG PACKAGE_BASEURL="https://s3.eu-west-1.amazonaws.com/repo-doc-onlyoffice-com/server/linux/debian"

# Download and install the server
RUN PACKAGE_FILE="onlyoffice-documentserver_${PACKAGE_VERSION}_$(dpkg --print-architecture).deb" && \
    wget -q -P /tmp "$PACKAGE_BASEURL/$PACKAGE_FILE" && \
    apt-get -y update && \
    dpkg-deb -x /tmp/$PACKAGE_FILE / && \
    rm -f /tmp/$PACKAGE_FILE && \
    rm -rf /var/log/onlyoffice && \
    rm -rf /var/lib/apt/lists/*

# Remove unused portions to reduce image size
RUN rm -rf /var/www/onlyoffice/documentserver-example && \
    rm -rf /var/www/onlyoffice/documentserver/server/AdminPanel && \
    rm -rf /var/www/onlyoffice/documentserver/server/DocService && \
    rm -rf /var/www/onlyoffice/documentserver/server/FileConverter/converter && \
    rm -rf /var/www/onlyoffice/documentserver/server/info && \
    rm -rf /var/www/onlyoffice/documentserver/server/Metrics && \
    rm -rf /var/www/onlyoffice/documentserver/server/schema && \
    rm -rf /var/www/onlyoffice/documentserver/server/welcome && \
    rm -rf /var/www/onlyoffice/documentserver/web-apps/apps

COPY setup.sh /app/setup.sh
RUN chmod +x /app/setup.sh && /app/setup.sh
