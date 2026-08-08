#!/bin/sh

ver_cur="$(docker image inspect linuxserver/sickgear | jq -r '.[0].Config.Labels.build_version')"

docker pull linuxserver/sickgear
ver_new="$(docker image inspect linuxserver/sickgear | jq -r '.[0].Config.Labels.build_version')"

if [ "${ver_cur}" != "${ver_new}" ]; then

	cat << EOM | sendmail -D -t
$(lord-email-header.sh "upgraded sickgear")
CUR:  ${ver_cur}
NEW:  ${ver_new} 
$(lord-email-footer.sh)
EOM

    # stop existing
    docker stop sickgear

    # delete existing
    docker rm sickgear

    # add the sickgear process owner "abc" to the host's groups "download" and "tv"
    cat << EOF > /srv/sickgear/custom-cont-init.d/15-addgroups
#!/usr/bin/with-contenv bash
groupadd -g $(id -g download) download
groupadd -g $(id -g tv) tv
gpasswd -a abc download
gpasswd -a abc tv
EOF
    chmod 700 /srv/sickgear/custom-cont-init.d/15-addgroups

    # create new
    docker create \
        --name=sickgear \
        --net=host \
        -v /srv/sickgear/config:/config \
        -v /srv/sickgear/custom-cont-init.d:/custom-cont-init.d \
        -v /srv/nfs/download:/downloads \
        -v /srv/nfs/tv:/tv \
        -e PGID=$(id -u sickgear) -e PUID=$(id -g sickgear) \
        -e TZ=Australia/Sydney \
        --restart unless-stopped \
        linuxserver/sickgear

    # start new
    docker start sickgear

    # clean up
    docker system prune -f
else

    echo "no update available"
fi
