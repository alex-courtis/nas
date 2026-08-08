#!/bin/sh

cat << EOM | sendmail -D -t
$(lord-email-header.sh "$(uptime -p)")
-
$(zpool status -t)
-
$(df -h / /boot /tmp /var/lib/docker /srv/nfs /srv/fast /srv/plex /srv/sabnzbd /srv/sickgear)
-
$(sensors -A)
-
$(lord-email-footer.sh)
EOM

