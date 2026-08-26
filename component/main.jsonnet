// main template for kubelet-serving-cert-approver
local kap = import 'lib/kapitan.libjsonnet';
local kube = import 'lib/kube.libjsonnet';
local inv = kap.inventory();
// The hiera parameters for the component
local params = inv.parameters.kubelet_serving_cert_approver;

// Define outputs below
{
}
