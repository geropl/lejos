# Use a base image that includes common development tools
FROM ubuntu:20.04

# Set environment variables to avoid interactive prompts during apt-get install
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies for building leJOS NXJ and other tools
RUN apt-get update && \
    apt-get install -y \
    # basics
    wget \
    curl \
    tar \
    sudo \
    udev \
    git \
    # java
    openjdk-8-jre openjdk-8-jdk openjdk-8-demo openjdk-8-doc openjdk-8-jre-headless openjdk-8-source \
    ant \
    # libusb-dev
    build-essential libusb-dev libbluetooth-dev \
    && rm -rf /var/lib/apt/lists/*


# Create the user and group
RUN groupadd lego \
    && useradd -m -G lego -G sudo user \
    # Remove `use_pty` option and enable passwordless sudo for users in the 'sudo' group
    && sed -i.bkp -e '/Defaults\tuse_pty/d' -e 's/%sudo\s\+ALL=(ALL\(:ALL\)\?)\s\+ALL/%sudo ALL=NOPASSWD:ALL/g' /etc/sudoers

# Add the setup script
COPY build.sh /home/user/build.sh
RUN chmod +x /home/user/build.sh

RUN mkdir -p /opt/lejos_nxj \
    && cd /opt/lejos_nxj \
    && curl -fsSL http://downloads.sourceforge.net/project/lejos/lejos-NXJ/0.9.1beta/leJOS_NXJ_0.9.1beta-3.tar.gz | tar xzs \
    && mv ./leJOS_NXJ_0.9.1beta-3/* . \
    && rm -rf leJOS_NXJ_0.9.1beta-3 \
    && chown -R user:user /opt/lejos_nxj

ENV NXJ_HOME="/opt/lejos_nxj"
ENV LEJOS_HOME="$NXJ_HOME"
ENV PATH="$PATH:$NXJ_HOME/bin"
ENV CLASSPATH="$CLASSPATH:$NXJ_HOME/bin:$NXJ_HOME/lib/classes.jar:$NXJ_HOME/lib/pccomm.jar:$NXJ_HOME/lib/jtools.jar:$NXJ_HOME/lib/pctools.jar"

# Switch to the user for the setup
USER user
WORKDIR /home/user

ENTRYPOINT [ "/bin/bash" ]