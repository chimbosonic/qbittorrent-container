FROM ubuntu:resolute

SHELL ["/bin/bash", "-c"]

RUN userdel -r ubuntu

RUN groupadd --gid 1000 torrent \
&& useradd -d /home/torrent -ms /bin/bash --system --gid 1000 --uid 1000 torrent \
&& mkdir -p /downloads \
&& chown torrent:torrent /downloads

RUN apt-get update \
&& apt-get install -y --no-install-recommends software-properties-common \
&& add-apt-repository ppa:qbittorrent-team/qbittorrent-stable \
&& apt-get install -y --no-install-recommends curl tini qbittorrent-nox python3 \
&& apt-get purge -y software-properties-common \
&& apt-get autoremove -y \
&& apt-get clean \
&& rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /bin/entrypoint.sh
RUN chmod +x /bin/entrypoint.sh

USER torrent

EXPOSE 8080
VOLUME /home/torrent /downloads
HEALTHCHECK --interval=5s --timeout=3s --start-period=5s CMD curl --fail -I -L 'http://127.0.0.1:8080' || exit 1

ENTRYPOINT ["tini","--","/bin/entrypoint.sh"]
