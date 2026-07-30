#!/usr/bin/env bash

# Use an unprivileged local port by default; override with LOCAL_PORT if needed.
LOCAL_PORT="${LOCAL_PORT:-443}"

#/opt/homebrew/bin/gcloud auth login

/opt/homebrew/bin/gcloud compute ssh ocp-jump-host-qa --zone=us-central1-c --tunnel-through-iap --project "prj-fe-ocp-qa" -- -L "${LOCAL_PORT}:10.10.140.239:443" -N
