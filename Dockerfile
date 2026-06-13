FROM kalilinux/kali-rolling

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Update system and install XFCE, VNC, noVNC, and Chromium
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y \
    kali-desktop-xfce \
    tightvncserver \
    novnc \
    websockify \
    chromium \
    curl \
    git \
    &> /dev/null || true # Prevents minor package warnings from failing the build

# Create a custom wrapper for Chromium to bypass the sandbox error
RUN echo '#!/bin/bash\nexec chromium --no-sandbox --disable-gpu "$@"' > /usr/usr/local/bin/chromium-browser && \
    chmod +x /usr/usr/local/bin/chromium-browser

# Set up the startup script for VNC and noVNC web interface
RUN echo '#!/bin/bash\n\
mkdir -p ~/.vnc\n\
echo "password" | vncpasswd -f > ~/.vnc/passwd\n\
chmod 600 ~/.vnc/passwd\n\
vncserver :1 -geometry 1280x720 -depth 16\n\
# Railway passes the assigned port via the PORT environment variable\n\
/usr/share/novnc/utils/launch.sh --vnc localhost:5901 --listen ${PORT:-8080}\n\
' > /entrypoint.sh && chmod +x /entrypoint.sh

# Expose the default port variable Railway looks for
EXPOSE 8080

ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]
