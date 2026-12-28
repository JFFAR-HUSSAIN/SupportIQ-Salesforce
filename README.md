# SupportIQ: AI Customer Support Hub on Salesforce

A portfolio project for a fictional company, **UrbanKart Electronics**, built in a Salesforce Developer Edition org (API 68.0) with Service Cloud, Flow, Apex, Data Cloud and Agentforce.

## What it does

- Creates Cases from email and from an AI service agent
- Sends an automatic acknowledgement for email Cases
- Tracks response time with an SLA policy and Entitlements
- Answers FAQs from Lightning Knowledge
- Shows order status only to the verified owner of the order

## Architecture

```mermaid
flowchart LR
    C[Customer] -->|Email| E2C[Email-to-Case]
    C -->|Chat in Agent Preview| A[Agentforce Service Agent]
    E2C --> CASE[(Case)]
    CASE --> ACK[Acknowledgement Flow]
    A --> V[Identity Verification]
    V --> O[Apex: GetOrderStatus]
    O --> ORD[(Customer Order)]
    A --> K[Data Library] --> KB[(Knowledge)]
    V --> CM[Case Management] --> CASE
    CASE --> R[Routing and Entitlement Flow]
    R --> Q[General Support Queue]
    R --> SLA[SLA Policy]
    A --> ESC[Escalation]
```

## Components

| Area | Built |
|---|---|
| Data model | `Customer_Order__c`, custom Case fields, CSAT validation |
| Routing | Orders, Returns, Technical and General Support queues, assignment rule |
| Automation | Case acknowledgement Flow, agent Case routing and Entitlement Flow |
| SLA | "UrbanKart Support SLA" entitlement process and milestones |
| Apex | `GetOrderStatus` (`with sharing`, `USER_MODE`) and its test class |
| AI | Agentforce agent, Data Library on 3 Knowledge articles |
| Security | Private Case OWD, roles, permission sets |
| Analytics | 3 Case reports and a manager dashboard |

## Security design

- Order lookup requires order number, email **and** the verified Contact Id to match. A typed email alone is never trusted.
- Case actions use the verified customer Id.
- The agent user gets access through its own permission set.
- The agent is instructed never to promise refunds, replacements or compensation.

## Test status

**Tested**
- Email-to-Case and acknowledgement email
- High priority SLA timer and milestone completion
- Apex test passed with 100% class coverage
- Own order shown; wrong email, unknown order and another customer's order refused
- FAQ answered from Knowledge; an unsupported EMI question was not made up
- Wrong verification code rejected
- Agent creates a Case after verification and confirmation
- Agent Case is assigned to General Support Queue with the account's Entitlement
- Escalation routes to the human handoff step (Agent Preview only)
- CSAT validation rule

**Configured, validation planned**
- Web-to-Case
- Flow fault path
- Private sharing with a second user
- Medium priority SLA
- Case status lookup and case comment actions
- Refund refusal instruction
- Missing-input handling

## Limitations and future scope

- No customer chat channel or live agent handoff (needs Messaging and Omni-Channel)
- No SLA escalation alert
- Entitlements must exist on the customer's Account
- Agent sometimes asks for Case confirmation twice
- Knowledge source link is redacted by the trusted URL policy

## Problems solved

| Problem | Cause | Fix |
|---|---|---|
| Acknowledgement email not delivered | DKIM rejection (550 5.7.30) | Email Relay and Email Domain Filter |
| Agent action failed with `NO_USER_ACCESS` | Agent user lacked Apex and object access | Permission set |
| Valid order reported as not found | Order had no Contact | Fixed data and page layout |
| Possible data leak | Agent trusted a typed email | Match against the verified Contact |
| Agent Case stayed with the agent user | No routing for agent-created Cases | Record-triggered Flow |
| Entitlement stayed blank | Account had no Entitlement record | Created the Entitlement |

## Repository notes

Emails and usernames are replaced with `user@example.com`. Update them, and any org-specific values, before deploying. Reports, dashboard, Data Library and some org setup (such as Email Relay) are not part of this metadata.
