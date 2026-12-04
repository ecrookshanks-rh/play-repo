# General notes for the FordEng project 
There are also notes in the Documents/Project-Work/FordEng folder.

### Setting up local access to the GCP cluster
URLs need to be added to the /ets/hosts file:

```
# added for FordEng GCP
127.0.0.1 api.qa-ocp.mfg.fordenergy.com
127.0.0.1 console-openshift-console.apps.qa-ocp.mfg.fordenergy.com
127.0.0.1 oauth-openshift.apps.qa-ocp.mfg.fordenergy.com

```

First authenticate to GCP
```
gcp auth login
```
This will open a browser, use the FordEng account, and login to establish a session with GCP

To ssh to the jump host:
```
gcloud compute ssh ocp-jump-host-qa --zone=us-central1-c --tunnel-through-iap --project "prj-fe-ocp-qa"
```

To set up direct access from local:
In two separate terminal windows, run the following commands:
Terminal #1
```
gcloud compute ssh ocp-jump-host-qa --zone=us-central1-c --tunnel-through-iap -- -D 1080 -N
```
Terminal #2 (method one)
```
gcloud compute ssh ocp-jump-host-qa --zone=us-central1-c --tunnel-through-iap -- -L 8443:10.10.140.239:443 -N
```
Terminal #2 (method two)
* run the `tunnel-setup.sh` script as sudo.


Keep both of these terminals open, and use the oc command from a seperate terminal.

https://oauth-openshift.apps.qa-ocp.mfg.fordenergy.com/ (NOPE)

https://console-openshift-console.apps.qa-ocp.mfg.fordenergy.com/ (WORKS)

API: http://api.qa-ocp.mfg.fordenergy.com/6443

kubeadmin
KGYVp-BXpaG-EX6gD-af5ik


After installing the ESO, I had to create a config
```yaml
apiVersion: operator.openshift.io/v1alpha1
kind: ExternalSecretsConfig
metadata:
  name: cluster
spec:
  managementState: Managed
```
It was said this would create another pod in the operator namespace, but it did not.
However, after creating this config the ClusterSecretStore came alive and starting reporting client errors.

Apparently, there needed to be a network policy also applied:
```yaml
spec:
  appConfig:
    logLevel: 1
  controllerConfig:
    networkPolicies:
    - componentName: ExternalSecretsCoreController
      egress:
      - {}
      name: allow-external-secrets-egress
  plugins: {}
```
Reference:
https://docs.redhat.com/en/documentation/openshift_container_platform/4.19/html/security_and_compliance/external-secrets-operator-for-red-hat-openshift#external-secrets-operator-egress-allow-all-traffic_external-secrets-operator-uninstall

Statement from the docs:

```text
The External Secrets Operator for Red Hat OpenShift for OpenShift Container Platform includes pre-defined NetworkPolicies for security that rejects all egress traffic and allows traffic towards services that are required for the operand functionality. You must configure additional custom policies to allow the external-secrets controller to egress traffic towards external providers. These configurable policies are set through the ExternalSecretsConfig custom resource to establish the egress allow policy.
```



According to Gemini:

### 2. GCP Service Account IAM Permissions Are Missing
While IAM permission issues usually manifest after client creation, "Unable to create client" happens if:

The Google Service Account has been disabled or deleted in the GCP IAM Console. (It is still Active - ELC 7/21)

The Google Cloud Secret Manager API (secretmanager.googleapis.com) is not enabled on project prj-fe-ocp-qa. (enabled - ELC 7/21)

Required IAM Role in GCP:
Ensure the service account email (found inside sa.json) has at least the following role assigned in GCP:

Secret Manager Secret Accessor (roles/secretmanager.secretAccessor)

### 3. Network / Proxy Blocking Google APIs
If your OpenShift cluster sits behind an egress firewall, proxy, or private cluster setup, the ESO pod might be timing out when trying to reach secretmanager.googleapis.com:443.

Test network connectivity from the operator pod:

``` bash
oc exec -n external-secrets-operator deployment/external-secrets-operator-controller-manager -- nc -zv secretmanager.googleapis.com 443
```
(If the command times out, your OpenShift cluster network policy or egress firewall is blocking outbound connections to Google's public APIs).

### 4. Mismatch in Project ID
Ensure the projectID specified in your ClusterSecretStore manifest (prj-fe-ocp-qa) exactly matches the "project_id" attribute listed inside the sa.json file. If they differ, client initialization will fail.


## NOTE:
I checked the secret manager API enablement with the command:
``` bash
gcloud services list --enabled --filter="name:secretmanager.googleapis.com"
```

I had also altered the cluster role by using:

``` yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: external-secrets-operator-cluster-viewer
rules:
  - apiGroups:
      - external-secrets.io
    resources:
      - clustersecretstores
      - clustersecretstores/status
      - externalsecrets
      - externalsecrets/status
    verbs:
      - get
      - list
      - watch
      - update
      - patch
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: external-secrets-operator-cluster-binding
subjects:
  - kind: ServiceAccount
    name: external-secrets-operator-controller-manager  
    namespace: external-secrets-operator
roleRef:
  kind: ClusterRole
  name: external-secrets-operator-cluster-viewer
  apiGroup: rbac.authorization.k8s.io

```
### UAT

MGMT:
https://console-openshift-console.apps.mgmt-ocp.mfg.fordenergy.com/

UAT:
https://console-openshift-console.apps.uat-ocp.mfg.fordenergy.com/


Here's our temporary users w/cluster-admin:

ecole
jfoster
bszeti
ecrookshanks
smysore

Pass: R3dh4tt3mp

# MGMT Cluster
10.30.7.100     api.mgmt-ocp.mfg.fordenergy.com
10.30.7.100     api-int.mgmt-ocp.mfg.fordenergy.com
10.30.7.101     console-openshift-console.apps.mgmt-ocp.mfg.fordenergy.com
10.30.7.101     oauth-openshift.apps.mgmt-ocp.mfg.fordenergy.com
10.30.7.101     openshift-gitops-server-openshift-gitops.apps.mgmt-ocp.mfg.fordenergy.com

# UAT CLUSTER
10.30.1.100     api.uat-ocp.mfg.fordenergy.com
10.30.1.100     api-int.uat-ocp.mfg.fordenergy.com
10.30.1.101     console-openshift-console.apps.uat-ocp.mfg.fordenergy.com
10.30.1.101     oauth-openshift.apps.uat-ocp.mfg.fordenergy.com

# From the OpenShift web terminal (or CLI)
oc exec -it tom-site-mysql-primary-0 -- /bin/bash

#$> mysql -u root -p

QA:

mysql:  root    p:  8F7sw3nC9L57

UAT:
kPyQ0anDLhT2Pe0n


Then:
mysql> use alm_origin;

msql> DESCRIBE alm_origin.maintain_work_order_child;

# Will create an output for the specified table

Path in repo:  configuration_management/maintenance/uat
               configuration_management/maintenance/qa
