// main template for kubelet-serving-cert-approver
local com = import 'lib/commodore.libjsonnet';
local kap = import 'lib/kapitan.libjsonnet';
local kube = import 'lib/kube.libjsonnet';

// The hiera parameters for the component
local inv = kap.inventory();
local params = inv.parameters.kubelet_serving_cert_approver;

local namespace = {
  apiVersion: 'v1',
  kind: 'Namespace',
  metadata: {
    labels: {
      'pod-security.kubernetes.io/audit': 'restricted',
      'pod-security.kubernetes.io/enforce': 'restricted',
      'pod-security.kubernetes.io/warn': 'restricted',
    } + com.makeMergeable(params.namespaceLabels),
    name: params.namespace,
  },
};

local rolebinding = {
  apiVersion: 'rbac.authorization.k8s.io/v1',
  kind: 'RoleBinding',
  metadata: {
    labels: {
      'app.kubernetes.io/instance': 'kubelet-serving-cert-approver',
      'app.kubernetes.io/name': 'kubelet-serving-cert-approver',
    },
    name: 'events:kubelet-serving-cert-approver',
    namespace: 'default',
  },
  roleRef: {
    apiGroup: 'rbac.authorization.k8s.io',
    kind: 'ClusterRole',
    name: 'events:kubelet-serving-cert-approver',
  },
  subjects: [ {
    kind: 'ServiceAccount',
    name: 'kubelet-serving-cert-approver',
    namespace: params.namespace,
  } ],
};

// Define outputs below
{
  '00_namespace': namespace,
  '20_events_rolebinding': rolebinding,
}
