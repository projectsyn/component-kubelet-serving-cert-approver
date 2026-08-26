local kap = import 'lib/kapitan.libjsonnet';
local inv = kap.inventory();
local params = inv.parameters.kubelet_serving_cert_approver;
local argocd = import 'lib/argocd.libjsonnet';

local app = argocd.App('kubelet-serving-cert-approver', params.namespace) {
  spec+: {
    syncPolicy+: {
      syncOptions+: [
        'ServerSideApply=true',
      ],
    },
  },
};

local appPath =
  local project = std.get(std.get(app, 'spec', {}), 'project', 'syn');
  if project == 'syn' then 'apps' else 'apps-%s' % project;

{
  ['%s/kubelet-serving-cert-approver' % appPath]: app,
}
