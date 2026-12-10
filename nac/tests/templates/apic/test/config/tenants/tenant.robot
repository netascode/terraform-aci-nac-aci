*** Settings ***
Documentation   Verify Tenant
Suite Setup     Login APIC
Default Tags    apic   day2   config   tenants
Resource        ../../apic_common.resource

*** Test Cases ***
{% for tenant in apic.tenants | default([]) %}

Verify Tenant {{ tenant.name }}
    ${r}=   GET On Session   apic   /api/mo/uni/tn-{{ tenant.name }}.json
    Set Suite Variable   $r   ${r.json()}
    Should Be Equal JMESPath Json   ${r}   imdata[0].fvTenant.attributes.name   {{ tenant.name }}
    Should Be Equal JMESPath Json   ${r}   imdata[0].fvTenant.attributes.nameAlias   {{ tenant.alias | default() }}
    Should Be Equal JMESPath Json   ${r}   imdata[0].fvTenant.attributes.descr   {{ tenant.description | default() }}

Verify Tenant {{ tenant.name }} Security Domains
    ${r}=   GET On Session   apic   /api/mo/uni/tn-{{ tenant.name }}.json    params=query-target=children&target-subtree-class=aaaDomainRef
    Set Suite Variable   $r   ${r.json()}
{% for sd in tenant.security_domains | default([]) %}
    Should Be Equal JMESPath Json   ${r}   imdata[?aaaDomainRef.attributes.name=='{{ sd }}'] | [0].aaaDomainRef.attributes.name   {{ sd }}
{% endfor %}

{% if tenant.monitoring_policy is defined %}
{% set monitoring_policy_name = tenant.monitoring_policy ~ defaults.apic.tenants.policies.monitoring.policies.name_suffix %}

Verify Tenant {{ tenant.name }} Monitoring Policy
    ${r}=   GET On Session   apic   /api/mo/uni/tn-{{ tenant.name }}/rsTenantMonPol.json
    Set Suite Variable   $r   ${r.json()}
    Should Be Equal JMESPath Json   ${r}   imdata[0].fvRsTenantMonPol.attributes.tnMonEPGPolName   {{ monitoring_policy_name }}
{% endif %}

{% endfor %}
