## General notes on setting up the cert-manager Operator

Accordinng to Gemini, using the OCP Cert Manager Operator to connect to the GCP Certificate Authority Service (CAS) requires a plugin.  This the 'google-cas-issuer' plugin.


### Creating a self-signed certificate issuer in the cert-manager

* 1: Create a self-signed bootstrap issuer
```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: selfsigned-bootstrap-issuer
spec:
  selfSigned: {}
```
Apply that using `oc apply`.

* 2: Create a Root CA Certificate
```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: internal-root-ca
  namespace: cert-manager
spec:
  isCA: true
  commonName: internal-openshift-root-ca
  secretName: internal-root-ca-secret
  duration: 87600h # 10 Years
  renewBefore: 8760h # 1 Year
  privateKey:
    algorithm: ECDSA
    size: 256
  issuerRef:
    name: selfsigned-bootstrap-issuer
    kind: ClusterIssuer
    group: cert-manager.io
```
Apply that file with `oc apply`.

To verify it was generated:
```bash
oc get certificate internal-root-ca -n cert-manager-operator
oc get secret internal-root-ca-secret -n cert-manager-operator
```

* 3: Create the internal CA Cluster Issuer
```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: internal-ca-issuer
spec:
  ca:
    secretName: internal-root-ca-secret
```

Apply that with `oc apply`

To verify it is ready to sign:
```bash
oc get clusterissuer internal-ca-issuer
```

To verify, create a certificate with the following yaml:
```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: test-app-cert
  namespace: default
spec:
  secretName: test-app-tls
  dnsNames:
    - test-app.default.svc
    - test-app.default.svc.cluster.local
  issuerRef:
    name: internal-ca-issuer
    kind: ClusterIssuer
```
Apply using `oc apply`.

Check to see if it is created:
```bash
oc get certificate test-app-cert -n default
```

### Troubleshooting/namespace hack:
When installing cert-manager on OpenShift via OLM, the operator runs in cert-manager-operator, but the cert-manager controller deployment itself is often deployed into a separate operand namespace (frequently cert-manager).

ClusterIssuer resources look for secrets in the controller's namespace, not the operator's namespace.