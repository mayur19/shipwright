# Which rules apply

Look up each item live on its official source and record the URL and date.
Thresholds, deadlines and covered entities change, so don't rely on memory.

| Area | Applies when | Key obligations to check | Where to look |
|---|---|---|---|
| **GDPR** (EU/EEA) | you offer the app to people in the EU/EEA or monitor them | legal basis per purpose; transparent policy; rights to access, rectify, erase, port, object; consent for non-essential tracking (with ePrivacy rules); DPAs with processors; possibly an EU representative; breach notification | European Commission data-protection pages; national DPA guidance |
| **UK GDPR + DPA 2018** | users in the UK | similar to GDPR; UK representative if no UK presence; ICO guidance, including its children's code | ico.org.uk |
| **US state privacy laws** (e.g. California CCPA/CPRA and others) | you meet a state's thresholds (check each) | notice at collection; rights to know/delete/correct; opt-out of sale/sharing (incl. some ad targeting); sensitive data limits | each state AG / privacy agency site |
| **COPPA** (US) and similar kids' laws | directed to children, or actual knowledge of child users | verifiable parental consent; limits on collection and ads | ftc.gov COPPA pages |
| **Age-assurance / app-store age laws** | some jurisdictions now require age signals or parental consent at the store or app level | check current status for each launch market; check Apple's and Google's age-range APIs and policy pages | official legislature / regulator sites; Apple and Google developer news |
| **Other markets** (e.g. Brazil, Canada, India, Japan, Korea, Australia) | `product.markets` includes them | local consent, localisation of notices, data transfer and residency rules | each regulator's site |
| **Accessibility laws** (e.g. EU Accessibility Act, ADA case law in the US) | depends on market, product type and company size | check whether the app is in scope; WCAG as the technical baseline | official EU and national pages |

## Practical defaults (lightest safe setup)

- Collect less: drop any field or event with no purpose in the inventory.
- One global privacy policy covering the strictest applicable regime, with
  regional sections where the laws differ.
- Consent before non-essential analytics and personalised ads in regions that
  require it. Essential crash reporting and security logging usually rely on
  another basis; record the reasoning and have the lawyer confirm.
- Rights requests through one email address plus in-app deletion, answered within
  the shortest deadline among the laws that apply.
- Accept the data processing terms in every vendor console, and list vendors in the policy.
