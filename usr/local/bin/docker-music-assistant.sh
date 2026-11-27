#!/bin/sh

ver_cur="$(docker image inspect ghcr.io/music-assistant/server | jq -r '.[0].Config.Labels."io.hass.version"')"

docker pull ghcr.io/music-assistant/server
ver_new="$(docker image inspect ghcr.io/music-assistant/server | jq -r '.[0].Config.Labels."io.hass.version"')"

if [ "${ver_cur}" != "${ver_new}" ]; then

	cat << EOM | sendmail -D -t
$(lord-email-header.sh "upgraded music-assistant")
CUR:  ${ver_cur}
NEW:  ${ver_new} 
$(lord-email-footer.sh)
EOM

    # stop existing
    docker stop music-assistant

    # delete existing
    docker rm music-assistant

    # create new
    docker create \
        --name=music-assistant \
        --net=host \
		--user "$(id -u music-assistant):$(id -g music-assistant)" \
        -e TZ=Australia/Sydney \
        -v /srv/music-assistant/data:/data \
        --restart unless-stopped \
        ghcr.io/music-assistant/server

    # start new
    docker start music-assistant

    # clean up
    docker system prune -f
else

    echo "no update available"
fi
