#!/usr/bin/env bash

oc patch console.operator.openshift.io cluster \
    --type=json \
    -p='[{"op": "add", "path": "/spec/plugins/-", "value": "openshift-gitops-plugin"}]'
    