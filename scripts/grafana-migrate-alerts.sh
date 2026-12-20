#!/usr/bin/env bash

set -euo pipefail
umask 077

API="http://localhost:3000/api/v1/provisioning/alert-rules"
BACKUP=$(mktemp -d "$HOME/grafana-migration.XXXXXX")

read -rsp "Grafana admin password: " password
echo

# Escape special characters for curl config
auth=${password//\\/\\\\}
auth=${auth//\"/\\\"}
unset password

api() {
    printf 'user = "admin:%s"\n' "$auth" |
        curl --config - -fsS \
        --connect-timeout 5 --max-time 30 "$@"
}

# Backup current configuration
api "$API" > "$BACKUP/before.json"

jq -e 'length == 12' "$BACKUP/before.json" > /dev/null

echo "Backup: $BACKUP"

# Select rules requiring changes
uids=$(jq -r '
    .[] |
    select(
        .notification_settings != null or
        .labels.environment != "lab" or
        (.labels | has("enviroment"))
    ) | .uid
' "$BACKUP/before.json")

# Update rules individually
for uid in $uids; do
    jq --arg uid "$uid" '
        .[] | select(.uid == $uid) |
        .notification_settings = null |
        .labels.environment = "lab" |
        del(.labels.enviroment)
    ' "$BACKUP/before.json" > "$BACKUP/$uid.json"

    api -X PUT \
        -H "Content-Type: application/json" \
        -H "X-Disable-Provenance: true" \
        --data-binary @"$BACKUP/$uid.json" \
        "$API/$uid" > /dev/null

    echo "Updated: $(jq -r .title "$BACKUP/$uid.json")"
done

# Verify final configuration
api "$API" > "$BACKUP/after.json"

unset auth

jq -e '
    length == 12 and
    all(.[];
        .notification_settings == null and
        .labels.environment == "lab" and
        (.labels | has("enviroment") | not)
    )
' "$BACKUP/after.json"

echo "Migration completed successfully"
