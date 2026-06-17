FROM golang:1.22.1 as builder

ENV TZ=Asia/Shanghai
ENV LANG="en_US.UTF-8"
ENV GOPROXY="https://goproxy.cn,direct"

WORKDIR /app

COPY . .

RUN go env -w GOPROXY=${GOPROXY}
RUN CGO_ENABLED=0 go build -o goInception tidb-server/main.go


# Executable image
FROM alpine:3.20.3

WORKDIR /

EXPOSE 4000

ENV TZ=Asia/Shanghai
ENV LANG="en_US.UTF-8"

COPY --from=builder /app/goInception /goInception
COPY --from=builder /app/bin/pt-online-schema-change /usr/local/bin/pt-online-schema-change

RUN sed -i "s|dl-cdn.alpinelinux.org|mirrors.aliyun.com|g" /etc/apk/repositories
RUN set -x \
  && apk add --no-cache --force-overwrite perl perl-dbi perl-dbd-mysql perl-io-socket-ssl perl-term-readkey tzdata \
  && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
  && chmod +x /usr/local/bin/pt-online-schema-change 

RUN wget -q -O /usr/local/bin/dumb-init https://github.com/Yelp/dumb-init/releases/download/v1.2.2/dumb-init_1.2.2_amd64 \
 && chmod +x /usr/local/bin/dumb-init

ENTRYPOINT ["/usr/local/bin/dumb-init", "/goInception","--config=/etc/config.toml"]
