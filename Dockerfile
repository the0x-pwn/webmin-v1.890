
FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

# Fix APT compressed index compatibility
RUN rm -f /etc/apt/apt.conf.d/docker-gzip-indexes \
    && rm -f /var/lib/apt/lists/*lz4 \
    && apt-get -o Acquire::GzipIndexes=false update

# Install Webmin dependencies
RUN apt-get install -y --no-install-recommends \
    perl \
    wget \
    ca-certificates \
    libnet-ssleay-perl \
    libauthen-pam-perl \
    libio-pty-perl \
    shared-mime-info \
    procps \
    python2 \
    python-is-python2 \
    apt-show-versions \
    && rm -rf /var/lib/apt/lists/*

# Download and install Webmin 1.890
RUN wget -O /tmp/webmin.deb \
    https://prdownloads.sourceforge.net/webadmin/webmin_1.890_all.deb \
    && dpkg -i /tmp/webmin.deb \
    && rm -f /tmp/webmin.deb

# Set root credentials
RUN echo "root:labpass" | chpasswd

EXPOSE 10000

# Start Webmin in foreground
CMD ["perl", "/usr/share/webmin/miniserv.pl", "--nofork", "/etc/webmin/miniserv.conf"]

