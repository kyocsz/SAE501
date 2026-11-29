FROM alpine:3.22

RUN apk add --no-cache dnsmasq bind-tools

COPY dnsmasq.conf /etc/dnsmasq.conf
COPY hosts.d/     /etc/dnsmasq-hosts/

RUN dnsmasq --test --conf-file=/etc/dnsmasq.conf

EXPOSE 53/udp 53/tcp

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD dig +short +time=2 +tries=1 @127.0.0.1 dns.internal | grep -q . || exit 1

ENTRYPOINT ["dnsmasq", "--keep-in-foreground", "--conf-file=/etc/dnsmasq.conf"]
