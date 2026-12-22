#!/usr/bin/env bash

mapfile -d '' -t app < <(skwig-dms-app-picker)
[ "${#app[@]}" -gt 0 ] || exit 1
dots-start "${app[@]}"
