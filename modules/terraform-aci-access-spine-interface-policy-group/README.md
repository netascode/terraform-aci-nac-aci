<!-- BEGIN_TF_DOCS -->
# Terraform ACI Access Spine Interface Policy Group Module

Manages ACI Access Spine Interface Policy Group

Location in GUI:
`Fabric` » `Access Policies` » `Interfaces` » `Spine Interfaces` » `Policy Groups`

## Examples

```hcl
module "aci_access_spine_interface_policy_group" {
  source  = "netascode/nac-aci/aci//modules/terraform-aci-access-spine-interface-policy-group"
  version = ">= 0.9.4"

  name                    = "IPN"
  link_level_policy       = "100G"
  cdp_policy              = "CDP-ON"
  macsec_interface_policy = "MACSEC-ON"
  aaep                    = "AAEP1"
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0.0 |
| <a name="requirement_aci"></a> [aci](#requirement\_aci) | >= 2.22.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aci"></a> [aci](#provider\_aci) | >= 2.22.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name"></a> [name](#input\_name) | Spine interface policy group name. | `string` | n/a | yes |
| <a name="input_bulk_interface_policy_groups"></a> [bulk\_interface\_policy\_groups](#input\_bulk\_interface\_policy\_groups) | Use bulk resource to configure interface policy groups. | `bool` | `false` | no |
| <a name="input_link_level_policy"></a> [link\_level\_policy](#input\_link\_level\_policy) | Link level policy name. | `string` | `""` | no |
| <a name="input_cdp_policy"></a> [cdp\_policy](#input\_cdp\_policy) | CDP policy name. | `string` | `""` | no |
| <a name="input_macsec_interface_policy"></a> [macsec\_interface\_policy](#input\_macsec\_interface\_policy) | MACsec policy name. | `string` | `""` | no |
| <a name="input_aaep"></a> [aaep](#input\_aaep) | Attachable access entity profile name. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_dn"></a> [dn](#output\_dn) | Distinguished name of `infraSpAccPortGrp` object. |
| <a name="output_name"></a> [name](#output\_name) | Spine interface policy group name. |

## Resources

| Name | Type |
|------|------|
| [aci_rest_managed.infraRsAttEntP](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/rest_managed) | resource |
| [aci_rest_managed.infraRsCdpIfPol](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/rest_managed) | resource |
| [aci_rest_managed.infraRsHIfPol](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/rest_managed) | resource |
| [aci_rest_managed.infraRsMacsecIfPol](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/rest_managed) | resource |
| [aci_rest_managed.infraSpAccPortGrp](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/rest_managed) | resource |
<!-- END_TF_DOCS -->