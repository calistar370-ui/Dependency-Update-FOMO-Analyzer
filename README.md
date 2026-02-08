# Dependency-Update-FOMO-Analyzer

A blockchain-powered smart contract system that tracks and analyzes the anxiety developers experience when dependency management spirals out of control.

## Overview

The Dependency-Update-FOMO-Analyzer is a decentralized application built on the Stacks blockchain using Clarity smart contracts. It gamifies the common developer experience of dealing with dependency updates, security vulnerabilities, and the perpetual fear of breaking changes.

## System Architecture

This project consists of two interconnected smart contracts:

### 1. Breaking Change Roulette Simulator

Predicts which minor version bump will destroy your entire production build. This contract simulates the chaos of semantic versioning violations and helps developers understand the risk profile of their dependency updates.

**Core Features:**
- Tracks package update histories and their impact scores
- Calculates breaking change probabilities based on historical data
- Maintains a severity rating system for different types of version bumps
- Records actual vs. predicted breaking changes for accuracy tracking

### 2. NPM Audit Vulnerability Anxiety Index

Measures stress levels from thousands of reported vulnerabilities, most of which exist in packages you don't actually use. This contract quantifies the psychological impact of security audit reports.

**Core Features:**
- Tracks vulnerability counts and severity levels
- Calculates anxiety scores based on vulnerability distribution
- Differentiates between direct and transitive dependencies
- Maintains historical anxiety index trends
- Rewards developers who actually address vulnerabilities

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Testing:** Clarinet test framework with Vitest

## Project Structure

```
Dependency-Update-FOMO-Analyzer/
├── contracts/
│   ├── breaking-change-roulette-simulator.clar
│   └── npm-audit-vulnerability-anxiety-index.clar
├── tests/
│   ├── breaking-change-roulette-simulator_test.ts
│   └── npm-audit-vulnerability-anxiety-index_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Install from official repository
- Node.js (v16 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/calistar370-ui/Dependency-Update-FOMO-Analyzer.git
cd Dependency-Update-FOMO-Analyzer
```

2. Install dependencies:
```bash
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Smart Contract Usage

### Breaking Change Roulette Simulator

**Initialize a Package:**
```clarity
(contract-call? .breaking-change-roulette-simulator register-package 
  "react" 
  u18 u2 u0)
```

**Record an Update:**
```clarity
(contract-call? .breaking-change-roulette-simulator record-update
  "react"
  u18 u2 u0
  true
  u8)
```

**Calculate Risk Score:**
```clarity
(contract-call? .breaking-change-roulette-simulator calculate-risk
  "react"
  u19 u0 u0)
```

### NPM Audit Vulnerability Anxiety Index

**Record Vulnerability Scan:**
```clarity
(contract-call? .npm-audit-vulnerability-anxiety-index record-scan
  u15 u42 u103 u2687
  u8 u15)
```

**Calculate Anxiety Score:**
```clarity
(contract-call? .npm-audit-vulnerability-anxiety-index get-anxiety-score
  tx-sender)
```

**Resolve Vulnerabilities:**
```clarity
(contract-call? .npm-audit-vulnerability-anxiety-index resolve-vulnerabilities
  u50 u3)
```

## Development

### Adding New Features

1. Create a new branch:
```bash
git checkout -b feature/your-feature-name
```

2. Make your changes to the contracts in the `contracts/` directory

3. Test your changes:
```bash
clarinet check
clarinet test
```

4. Commit and push:
```bash
git add .
git commit -m "Add your feature description"
git push origin feature/your-feature-name
```

### Running Local Development Environment

```bash
clarinet console
```

This opens an interactive console where you can test contract calls in real-time.

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/breaking-change-roulette-simulator_test.ts
```

## Security Considerations

- All contract functions include proper authorization checks
- Data validation is performed on all inputs
- Integer overflow/underflow protection is implemented
- No external contract dependencies to minimize attack surface

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes with appropriate tests
4. Ensure all tests pass with `clarinet check` and `clarinet test`
5. Submit a pull request with a clear description

## License

MIT License - feel free to use this project for learning and development.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet) by Hiro Systems
- Inspired by the universal developer experience of dependency management anxiety
- Special thanks to the Stacks blockchain community

## Contact

- GitHub: [@calistar370-ui](https://github.com/calistar370-ui)
- Repository: [Dependency-Update-FOMO-Analyzer](https://github.com/calistar370-ui/Dependency-Update-FOMO-Analyzer)

---

**Note:** This project is a humorous take on real developer pain points. While the anxiety is real, we hope this brings some levity to the eternal struggle of keeping dependencies up to date! 🎲📦
