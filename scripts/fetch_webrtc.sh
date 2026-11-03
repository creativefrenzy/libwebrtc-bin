#!/bin/bash

WEBRTC_DIR=$(cd $1 && pwd)
DEPOT_TOOLS_DIR=$(cd $2 && pwd)
WEBRTC_COMMIT=$3
CONFIG_DIR=$(cd $4 && pwd)
FETCH_TARGET=`cat ${CONFIG_DIR}/webrtc_fetch`

mkdir -p $WEBRTC_DIR
cd $WEBRTC_DIR
if [ -f $WEBRTC_DIR/.gclient ]; then
  echo "Syncing webrtc ...";
  cd $WEBRTC_DIR/src;
  git reset --hard;
  git clean -xdf;
  if [ -d $WEBRTC_DIR/src/third_party ]; then
    cd $WEBRTC_DIR/src/third_party;
    git reset --hard;
    git clean -xdf;
  fi
  if [ -d $WEBRTC_DIR/src/third_party/boringssl/src ]; then
    cd $WEBRTC_DIR/src/third_party/boringssl/src;
    git reset --hard;
    git clean -xdf;
  fi
  if [ -d $WEBRTC_DIR/src/build ]; then
    cd $WEBRTC_DIR/src/build;
    git reset --hard;
    git clean -xdf;
  fi
  if [ -d $WEBRTC_DIR/src/buildtools ]; then
    cd $WEBRTC_DIR/src/buildtools;
    git reset --hard;
    git clean -xdf;
  fi
else
  echo "Getting WEBRTC ...";
  rm -f $DEPOT_TOOLS_DIR/metrics.cfg;
  rm -rf $WEBRTC_DIR/src;
  # Starmate: sync straight at the commit. `fetch` first syncs main's HEAD, whose DEPS
  # names a clang-format commit the googlesource mirror answers with HTTP 400.
  gclient config --spec 'solutions = [
  {
    "name": "src",
    "url": "https://webrtc.googlesource.com/src.git",
    "deps_file": "DEPS",
    "managed": False,
    "custom_deps": {},
  },
]
target_os = ["android", "unix"]
';
  gclient sync --nohooks --with_branch_heads -r src@$WEBRTC_COMMIT;
fi
cd $WEBRTC_DIR/src
git fetch
git checkout -f $WEBRTC_COMMIT
yes | gclient sync -D
