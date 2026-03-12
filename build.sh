#!/bin/bash
set -e

set -o errexit
set -o nounset
set -o pipefail
# set -o xtrace # Uncomment this line for debugging purposes

#
# Examples:
# ./build.sh
# ./build.sh "--build-arg APK_UPGRADE=true"
# ./build.sh "" lftp-test
#

runOptions="${1-}"
name="${2-}"

IMAGE=$(tools/latestBaseImage.sh)
returnCode=$?

if [ $returnCode -gt 0 ]; then
  echo "ERROR - Image not found"
  exit 1
fi

imageVersion=`echo "$IMAGE" | awk -F':' '{print $2}'`
echo "Image: $IMAGE"
echo "Version: $imageVersion"

# Cleanup old Images
docker rmi  nmeyer99/lftp:${imageVersion} 2>/dev/null || true
docker rmi  nmeyer99/lftp:latest 2>/dev/null || true

if [ "$runOptions" == "--build-arg APK_UPGRADE=true" ]; then
  echo "APK_UPGRADE=TRUE"
  imageVersion="latest"
else
  echo "APK_UPGRADE=FALSE"
fi

docker build ${runOptions} --build-arg BASEIMAGE="${IMAGE}" --build-arg IMAGE_VERSION="$(git describe --tags --always --dirty 2>/dev/null || echo dev)" -t nmeyer99/lftp:${imageVersion} .

if [[ -n "$name" ]]; then
  echo "Running container: $name"
  docker run --rm --name "$name" -it nmeyer99/lftp:${imageVersion}
fi
exit 0
