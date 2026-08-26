// Kustomize overlay for the upstream kubelet-serving-cert-approver manifests
local com = import 'lib/commodore.libjsonnet';
local kap = import 'lib/kapitan.libjsonnet';
local kube = import 'lib/kube.libjsonnet';

// The hiera parameters for the component
local inv = kap.inventory();
local params = inv.parameters.kubelet_serving_cert_approver;

local removeNamespace = kube.Namespace('kubelet-serving-cert-approver') {
  '$patch': 'delete',
};

// The upstream events RoleBinding must live in the `default` namespace.
local removeEventsRoleBinding = {
  target: {
    group: 'rbac.authorization.k8s.io',
    version: 'v1',
    kind: 'RoleBinding',
    name: 'events:kubelet-serving-cert-approver',
  },
  patch: std.manifestJsonMinified({
    '$patch': 'delete',
    apiVersion: 'rbac.authorization.k8s.io/v1',
    kind: 'RoleBinding',
    metadata: { name: 'events:kubelet-serving-cert-approver' },
  }),
};

// Define outputs below
com.Kustomization(
  'https://github.com/alex1989hu/kubelet-serving-cert-approver//deploy/standalone',
  params.manifestVersion,
  {
    'ghcr.io/alex1989hu/kubelet-serving-cert-approver': {
      local image = params.images.cert_approver,
      newTag: image.tag,
      newName: '%(registry)s/%(repository)s' % image,
    },
  },
  params.kustomizeInput {
    patches+: [
      { patch: std.manifestJsonMinified(removeNamespace) },
      removeEventsRoleBinding,
    ],
  },
)
