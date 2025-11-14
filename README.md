# Hospital Nursing Staff Competency Assessment

A blockchain-based professional development platform for evaluating clinical skills, documenting validation, and ensuring nursing competence across healthcare facilities.

## Overview

This smart contract system provides hospitals and healthcare organizations with a transparent, immutable framework for managing nursing competency assessments. It tracks skill validations, coordinates continuing education, and maintains comprehensive competency records to ensure clinical excellence.

## Features

### Nurse Profile Management
- Register nurses with credentials and specializations
- Track licensure information and renewal dates
- Maintain employment history and department assignments
- Monitor overall competency status

### Competency Assessment Framework
- Define required competency standards by department
- Schedule and conduct skill assessments
- Document assessment results with evaluator verification
- Track multiple competency domains (clinical, technical, behavioral)
- Set competency expiration and revalidation schedules

### Skill Validation
- Document hands-on skill demonstrations
- Record competency achievement levels (beginner, competent, proficient, expert)
- Track validation dates and evaluators
- Maintain skill-specific requirements

### Education Coordination
- Track required and completed education hours
- Document training sessions and workshops
- Link education to competency requirements
- Monitor continuing education compliance

### Assessment Tracking
- Record assessment dates and scores
- Document evaluator feedback and recommendations
- Track remediation plans for below-standard performance
- Maintain complete assessment history

### Compliance Reporting
- Query nurse competency status
- Generate compliance reports by department
- Track overdue assessments
- Monitor organization-wide competency metrics

## Smart Contracts

### nursing-competency-assessor
The main contract that manages all competency assessment activities including:
- Nurse registration and credential tracking
- Competency standard definition and management
- Assessment scheduling and documentation
- Skill validation recording
- Education tracking and compliance
- Performance analytics and reporting

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, ensuring:
- **Transparency**: All competency records are verifiable
- **Immutability**: Assessment history cannot be altered
- **Portability**: Nurses can demonstrate competencies across facilities
- **Compliance**: Automated tracking of regulatory requirements
- **Accountability**: Clear audit trails for accreditation

## Use Cases

1. **Clinical Competency Management**: Systematic tracking of nursing skills and knowledge
2. **Regulatory Compliance**: Meet Joint Commission and state board requirements
3. **Orientation & Onboarding**: Structure new hire competency validation
4. **Annual Assessments**: Coordinate yearly competency revalidation
5. **Specialty Certification**: Track advanced practice competencies
6. **Quality Improvement**: Identify training needs and skill gaps

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks blockchain wallet
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Hospital-nursing-staff-competency-assessment

# Install dependencies
npm install

# Run tests
clarinet test

# Check contracts
clarinet check
```

## Development

### Running Tests
```bash
clarinet test
```

### Checking Contract Syntax
```bash
clarinet check
```

### Local Development
```bash
clarinet integrate
```

## Contract Functions

### Nurse Management
- `register-nurse`: Register a new nurse with credentials
- `update-nurse-status`: Update nurse employment status
- `get-nurse`: Retrieve nurse profile information

### Competency Standards
- `define-competency`: Define required competency standards
- `update-competency-requirements`: Modify competency criteria
- `get-competency`: Retrieve competency definition

### Assessment Operations
- `schedule-assessment`: Schedule competency assessment
- `record-assessment`: Document assessment results
- `get-assessment`: Retrieve assessment details
- `get-nurse-assessments`: List all assessments for a nurse

### Skill Validation
- `validate-skill`: Document skill demonstration and validation
- `update-skill-status`: Update skill competency level
- `get-skill-validation`: Retrieve validation record

### Education Tracking
- `record-education`: Document completed education hours
- `get-nurse-education`: Retrieve education records
- `check-education-compliance`: Verify education requirements met

### Reporting
- `get-nurse-competency-status`: Check overall competency compliance
- `get-overdue-assessments`: Identify nurses needing revalidation

## Data Models

### Nurse Profile
- nurse-id: unique identifier
- name: nurse name
- license-number: state license
- credentials: certifications (RN, BSN, MSN, etc.)
- department: assigned unit
- hire-date: employment start date
- status: active/inactive

### Competency Standard
- competency-id: unique identifier
- name: competency name
- description: detailed requirements
- category: clinical/technical/behavioral
- department: applicable unit
- validity-period: months until revalidation

### Assessment Record
- assessment-id: unique identifier
- nurse-id: nurse being assessed
- competency-id: competency assessed
- assessment-date: date conducted
- evaluator: assessor principal
- score: assessment result
- passed: boolean
- notes: evaluator feedback

### Skill Validation
- validation-id: unique identifier
- nurse-id: nurse validated
- skill-name: specific skill
- validation-date: date demonstrated
- level: competency level achieved
- evaluator: validator principal

### Education Record
- education-id: unique identifier
- nurse-id: nurse completing education
- course-name: training title
- completion-date: date completed
- hours: education hours earned
- competency-id: linked competency (optional)

## Security Considerations

- Only authorized administrators can define competencies
- Only credentialed evaluators can record assessments
- Nurses have read-only access to their own records
- All assessment changes are logged immutably
- Historical records cannot be deleted

## License

MIT License

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue in the repository.
