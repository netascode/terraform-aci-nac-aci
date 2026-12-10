from nac_validate import RuleBase, Violation


class Rule(RuleBase):
    id = "302"
    description = "Verify the DNS Policy Profiles"
    severity = "HIGH"

    title = "TOO MANY DNS PROVIDERS"
    affected_items_label = "DNS policies with too many providers"
    explanation = """\
This rule limits a DNS policy (DNS profile) to at most 2 DNS providers. The
schema does not limit the number of entries in the providers list."""
    recommendation = """\
Configure at most 2 providers per DNS policy:

  apic:
    fabric_policies:
      dns_policies:
        - name: DNS1
          providers:
            - ip: 10.1.1.1
              preferred: true
            - ip: 10.1.1.2"""

    MAX_PROVIDERS = 2

    @classmethod
    def match(cls, inventory):
        violations = []
        fabric_policies = (inventory.get("apic") or {}).get("fabric_policies") or {}
        for index, policy in enumerate(fabric_policies.get("dns_policies") or []):
            if not isinstance(policy, dict):
                continue
            providers = policy.get("providers")
            if not isinstance(providers, list) or len(providers) <= cls.MAX_PROVIDERS:
                continue
            name = policy.get("name")
            details = {"dns_policy": name, "providers": len(providers)}
            message = (
                f"DNS policy has {len(providers)} providers, "
                f"at most {cls.MAX_PROVIDERS} are supported"
            )
            if name is not None and not isinstance(name, (dict, list)):
                path = f"apic.fabric_policies.dns_policies[name={name}].providers"
            else:
                # A policy without a name: the path stops at the list
                path = "apic.fabric_policies.dns_policies"
                details["index"] = index
                message = f"DNS policy {index}: {message}"
            violations.append(Violation(message=message, path=path, details=details))
        return violations
