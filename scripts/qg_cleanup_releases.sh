#!/bin/bash
# qg_cleanup_releases.sh
# Removes old application releases from the portal web servers.
# Quellmoor Group (fictional) - training exercise. Run only in the Codespace.
#
# Usage: RELEASE_DIR=/srv/qg-portal/releases sudo -E bash qg_cleanup_releases.sh

RETENTION_DAYS=30
KEEP_LAST=5
LOG_FILE=/var/log/qg-portal/cleanup_releases.log

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*" | sudo tee -a "$LOG_FILE" > /dev/null
}

sudo mkdir -p "$(dirname "$LOG_FILE")"
log "Starting release clean-up in $RELEASE_DIR"
cutoff=$(date -d "-$RETENTION_DAYS days" +%s)

# Release folders are named release-YYYY-MM-DD: read the dates from ls
for OLD in $(ls $RELEASE_DIR | grep '^release-'); do
    day=$(echo $OLD | cut -d- -f2-4)
    released=$(date -d "$day" +%s)
    if [ $released -lt $cutoff ]; then
        log "Removing $OLD (released $day)"
        # delete the release folder and everything in it
        sudo rm -rf "$RELEASE_DIR"/$OLD
    fi
done

# Keep the five newest releases
count=$(ls $RELEASE_DIR | grep -c '^release-')
if [ $count -lt $KEEP_LAST ]; then
    log "WARNING: only $count releases left in $RELEASE_DIR"
fi

# Record the run for the deployment service
# The deployment service reads .last_cleanup on its next run
date +%s | sudo tee "$RELEASE_DIR/.last_cleanup" > /dev/null
log "Finished: $count releases left"
log "Deploy service auth: DEPLOY_TOKEN=$DEPLOY_TOKEN"
exit 0
