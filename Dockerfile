# syntax=docker/dockerfile:1
#
ARG IMAGEBASE=frommakefile
#
FROM ${IMAGEBASE}
#
ARG LUAMAJMIN=5.1
#
ENV \
    LUAMAJMIN=${LUAMAJMIN}
#
RUN set -xe \
    && apk add --no-cache --purge -uU \
        lua${LUAMAJMIN} \
        lua${LUAMAJMIN}-dev \
        $(case ${LUAMAJMIN} in \
            "5.1"|"5.2"|"5.3"|"5.4"|"5.5") echo "luarocks${LUAMAJMIN}";; \
          esac) \
        git \
    # no /usr/bin/lua since 5.2
    && case ${LUAMAJMIN} in \
        "5.2"|"5.3"|"5.4"|"5.5") \
               if [ ! -e "/usr/bin/lua"  ]; then ln -sf $(which  lua${LUAMAJMIN}) /usr/bin/lua;  fi \
            && if [ ! -e "/usr/bin/luac" ]; then ln -sf $(which luac${LUAMAJMIN}) /usr/bin/luac; fi \
            ;; \
       esac \
    # # there is no `luarocks5.5` package in available in AlpineLinux v3.24 repos as of 20260808
    # # compile latest-released luarocks for 5.5
    # && case ${LUAMAJMIN} in \
    #     "5.5") \
    #         apk add --no-cache --virtual .build-deps build-base unzip \
    #         && cd /tmp \
    #         && git clone --depth 1 --branch "v3.13.0" https://github.com/luarocks/luarocks.git \
    #         && cd luarocks \
    #         && sh ./configure \
    #         && make build install \
    #         && cd \
    #         && apk del --purge .build-deps;; \
    #    esac \
    && if [ ! -e /usr/bin/luarocks ]; then ln -sf $(which luarocks-${LUAMAJMIN}) /usr/bin/luarocks; fi \
    && if [ ! -e /usr/bin/luarocks-admin ]; then ln -sf $(which luarocks-admin-${LUAMAJMIN}) /usr/bin/luarocks-admin; fi \
    && rm -rf /var/cache/apk/* /tmp/* /root/.cache/luarocks
#
COPY root/ /
#
ENTRYPOINT ["/usershell"]
CMD ["lua", "-v"]
