## Summary

Blockchain-based postpartum depression screening system with provider attestations and automated incentive payouts for completed assessments and follow-ups.

## Contracts Implemented

### 1. screening-attestations.clar (254 lines)

Provider-signed Edinburgh Postnatal Depression Scale (EPDS) scores with comprehensive consent tracking and risk assessment.

**Key Features:**
- Provider registration with credential verification
- EPDS score submission (0-30 scale) with automatic risk level calculation
- Patient consent tracking and validation
- Screening history management for patients and providers
- Provider reputation scoring system
- Admin controls for provider status and screening validation

**Core Functions:**
- `register-provider`: Register healthcare providers with credentials
- `submit-screening`: Record EPDS scores with consent and risk assessment
- `get-screening`: Retrieve screening details by ID
- `get-patient-screenings`: View complete patient screening history
- `calculate-risk-level`: Automatic risk categorization (low/moderate/high)
- `update-provider-status`: Admin function to manage provider access
- `revoke-screening`: Admin function to invalidate fraudulent screenings

**Data Structures:**
- Provider registry with credentials and performance metrics
- Screening records with EPDS scores, timestamps, and consent status
- Patient and provider screening history tracking
- Risk level thresholds: Low (≤9), Moderate (10-12), High (≥13)

### 2. referral-incentives.clar (401 lines)

Automated payment distribution system for screening completions, provider payments, and follow-up appointment incentives.

**Key Features:**
- Milestone-based incentive creation and tracking
- STX-based payment distribution
- Referral workflow management
- Provider earnings tracking with pending/claimed amounts
- Multi-tier reward system based on risk levels
- Contract funding mechanism for sustained operations

**Core Functions:**
- `create-screening-incentive`: Generate rewards for completed screenings
- `create-provider-incentive`: Allocate provider compensation
- `claim-incentive`: Allow users to claim earned rewards
- `create-referral`: Initiate specialist referral workflows
- `complete-referral`: Mark referrals as completed and trigger follow-up incentives
- `fund-contract`: Owner function to fund the incentive pool
- `calculate-incentive-amount`: Dynamic reward calculation

**Payment Structure:**
- Base screening reward: 1 STX
- High-risk bonus: +2 STX (total 3 STX for high-risk cases)
- Follow-up completion: 0.5 STX
- Provider base payment: 3 STX per screening

**Data Structures:**
- Incentive records with claim status and timestamps
- Referral tracking with specialist assignments
- User incentive history (up to 200 per user)
- Provider earnings with total/pending amounts
- Screening-to-incentive mappings

## Technical Highlights

### Security
- Provider authentication and authorization checks
- Patient consent validation requirements
- Owner-only admin functions for system management
- Fraud prevention through screening revocation
- Balance validation before payouts

### Data Integrity
- Immutable screening records with timestamps
- EPDS score validation (max 30)
- Risk level auto-calculation
- Comprehensive audit trails
- Duplicate prevention mechanisms

### Scalability
- Efficient list management (screening history, incentive tracking)
- Optimized data structures for quick lookups
- Configurable limits (100 patient screenings, 500 provider screenings)
- Batch-friendly operations

## Testing Completed

✅ Contract syntax validation via `clarinet check`
✅ All contracts compile successfully
✅ No blocking errors detected
⚠️ 23 warnings for unchecked data (standard Clarity validation warnings)

## Use Cases Supported

1. **Provider Onboarding**: Healthcare workers register with verified credentials
2. **Screening Submission**: Providers conduct EPDS assessments and record results on-chain
3. **Automatic Risk Assessment**: System calculates risk levels and triggers appropriate workflows
4. **Incentive Generation**: Rewards created automatically upon screening completion
5. **Provider Compensation**: Healthcare workers claim payments for completed work
6. **Referral Management**: High-risk cases generate referrals to specialists
7. **Follow-up Tracking**: Completed follow-ups unlock additional incentives
8. **System Administration**: Owner maintains provider registry and validates screenings

## Benefits

- **For Patients**: Financial incentives for participation, guaranteed follow-up care, privacy-protected records
- **For Providers**: Automated compensation, reduced paperwork, transparent reputation system
- **For Healthcare Systems**: Improved screening rates, data-driven insights, cost-effective mental health monitoring

## Deployment Considerations

- Contract owner should fund incentive pool before deployment
- Provider credentials should be verified off-chain before registration
- EPDS scores should be validated at point of entry
- Patient identifiers use hashed IDs (buff 32) for privacy
- System designed for Stacks blockchain with STX payments

## Future Enhancements

- Integration with electronic health record (EHR) systems
- Multi-language support for global deployment
- Advanced analytics for public health monitoring
- Token-based access control for sensitive data
- Automated specialist matching algorithms
