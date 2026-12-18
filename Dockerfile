FROM alpine:latest
RUN apk add --no-cache iptables iproute2 tcpdump
CMD ["/bin/sh"]
