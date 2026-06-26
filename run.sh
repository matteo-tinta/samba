#!/bin/bash

docker build -t samba-guest .

mkdir -p /uploads

docker run -d --rm --name samba \
  --network host \
  -v $(pwd)/uploads:/share \
  samba-guest