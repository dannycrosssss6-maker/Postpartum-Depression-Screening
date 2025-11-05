# Postpartum Depression Screening System

## Overview

The Postpartum Depression Screening System is a blockchain-based platform designed to incentivize mental health check-ins for postpartum individuals through automated referrals and payment mechanisms. This decentralized system ensures transparency, privacy, and accountability in mental health screening processes.

## Core Purpose

This system addresses the critical need for postpartum mental health monitoring by:
- Enabling healthcare providers to record Edinburgh Postnatal Depression Scale (EPDS) scores on-chain
- Creating an immutable record of patient consent and screening results
- Automating incentive payouts for completed assessments and follow-ups
- Facilitating seamless referrals to mental health specialists when needed

## System Architecture

### Smart Contracts

#### 1. Screening Attestations Contract
Manages provider-signed Edinburgh scale scores with patient consent tracking.

**Key Features:**
- Record EPDS screening scores (0-30 scale)
- Store provider attestations with timestamps
- Track patient consent status
- Maintain screening history
- Privacy-preserving data storage

**Core Functions:**
- Submit screening results with provider signature
- Verify provider credentials
- Update consent status
- Query screening history
- Calculate risk levels based on scores

#### 2. Referral Incentives Contract
Manages payouts for completed assessments and follow-up care coordination.

**Key Features:**
- Automated payment distribution
- Milestone-based incentive tracking
- Referral completion verification
- Provider reputation scoring
- Transparent fund management

**Core Functions:**
- Process assessment completion payments
- Track follow-up appointment attendance
- Distribute incentives to providers and patients
- Manage referral workflows
- Calculate and distribute bonus payments

## Technical Specifications

### Data Types
- **Screening Records**: EPDS scores, timestamps, provider IDs, consent flags
- **Incentive Records**: Payment amounts, milestone completions, recipient addresses
- **Provider Records**: Credentials, reputation scores, total assessments

### Security Features
- Provider authentication and authorization
- Patient consent verification
- Tamper-proof record keeping
- Role-based access control
- Secure payment processing

## Use Cases

1. **Initial Screening**: Healthcare providers conduct EPDS assessments and record results on-chain
2. **Automated Referrals**: High-risk scores trigger automatic referral workflows
3. **Incentive Distribution**: Completed assessments unlock payment for providers and patients
4. **Follow-up Tracking**: System monitors and rewards follow-up appointment attendance
5. **Data Analytics**: Aggregated anonymous data for public health insights

## Benefits

### For Patients
- Increased access to mental health screening
- Financial incentives for participation
- Privacy-protected health records
- Guaranteed follow-up care pathways

### For Providers
- Streamlined documentation process
- Automated compensation for screenings
- Transparent reputation system
- Reduced administrative burden

### For Healthcare Systems
- Improved postpartum mental health outcomes
- Cost-effective screening programs
- Data-driven policy insights
- Reduced emergency interventions

## Development

This project is built using Clarinet and Clarity smart contract language for the Stacks blockchain.

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Git

### Project Structure
```
contracts/
  ├── screening-attestations.clar
  └── referral-incentives.clar
tests/
  ├── screening-attestations.test.ts
  └── referral-incentives.test.ts
settings/
  ├── Devnet.toml
  ├── Testnet.toml
  └── Mainnet.toml
```

### Testing
```bash
clarinet check
clarinet test
```

## Privacy Considerations

- Personal health information is stored with minimal identifying data
- EPDS scores are recorded without full patient names
- Consent is explicitly tracked and required
- Data access is restricted to authorized providers
- Compliance with HIPAA and relevant healthcare privacy regulations

## Roadmap

- [x] Core contract development
- [ ] Integration with healthcare provider systems
- [ ] Mobile application for patient access
- [ ] Analytics dashboard for public health officials
- [ ] Multi-language support for global deployment

## License

This project is open source and available for healthcare innovation.

## Contact

For questions, collaboration, or implementation inquiries, please reach out through the project repository.
