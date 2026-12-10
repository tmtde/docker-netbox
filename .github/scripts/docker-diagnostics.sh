#!/usr/bin/env bash
set -u

REAL_DOCKER="${REAL_DOCKER_PATH:-/usr/bin/docker}"
MARKER="${DOCKER_DIAGNOSTICS_MARKER:-/tmp/netbox-diagnostics-collected}"

# Set the marker first so a later fallback step does not repeat this collection.
touch "$MARKER"

project_filter="label=com.docker.compose.project=netbox_docker_test"
echo "===== NetBox test Compose containers ====="
"$REAL_DOCKER" ps --all --filter "$project_filter" || true

containers="$("$REAL_DOCKER" ps --all --quiet --filter "$project_filter" 2>/dev/null || true)"
for container_id in $containers; do
	echo "===== Container $container_id ====="
	"$REAL_DOCKER" inspect --format 'State: {{json .State}}' "$container_id" || true
	"$REAL_DOCKER" inspect --format 'Health: {{json .State.Health}}' "$container_id" || true
	"$REAL_DOCKER" logs --tail 100 "$container_id" 2>&1 || true

	service="$("$REAL_DOCKER" inspect --format '{{index .Config.Labels "com.docker.compose.service"}}' "$container_id" 2>/dev/null || true)"
	if [[ "$service" == "netbox" ]]; then
		echo "===== NetBox image healthcheck ====="

		# Prefer the healthcheck script shipped with the image. This keeps failure
		# diagnostics aligned with the actual healthcheck implementation configured
		# by the image, instead of maintaining a second, potentially divergent test.
		#
		# Older base images do not contain /opt/netbox/health.sh. Keep those images
		# diagnosable by falling back to the HTTP endpoint used by the previous
		# diagnostics. GRANIAN_PORT is read inside the container so the request
		# follows the port configured for that NetBox process; 8080 is the default.
		if "$REAL_DOCKER" exec "$container_id" test -f /opt/netbox/health.sh 2>/dev/null; then
			echo "Using /opt/netbox/health.sh from the image"
			"$REAL_DOCKER" exec "$container_id" bash /opt/netbox/health.sh || true
		else
			echo "Image healthcheck script not found; falling back to the /login/ HTTP request"
			check_port="$("$REAL_DOCKER" exec "$container_id" printenv GRANIAN_PORT 2>/dev/null || true)"
			check_port="${check_port:-8080}"
			"$REAL_DOCKER" exec "$container_id" curl -svf --max-time 10 "http://localhost:${check_port}/login/" || true
		fi
	fi
done
