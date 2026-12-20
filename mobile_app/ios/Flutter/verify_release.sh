#!/bin/sh
set -eu
case "${CONFIGURATION:-}" in
  Release|Profile)
    case "${PRODUCT_BUNDLE_IDENTIFIER:-}" in
      ''|com.example.*|*.dev)
        echo "error: Set VESSEL_PRODUCTION_BUNDLE_ID to the registered App Store bundle identifier."
        exit 1 ;;
    esac
    if [ -z "${DEVELOPMENT_TEAM:-}" ]; then
      echo "error: A production Apple development team and provisioning configuration are required."
      exit 1
    fi
    ;;
esac
