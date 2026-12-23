output "dn" {
  value       = aci_rest_managed.callhomeGroup.id
  description = "Distinguished name of `callhomeGroup` object."
}

output "name" {
  value       = aci_rest_managed.callhomeGroup.content.name
  description = "Call Home policy name."
}
