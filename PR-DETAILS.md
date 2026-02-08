## Overview

This PR introduces two Clarity smart contracts that gamify the developer experience of managing dependencies and security vulnerabilities. Built on the Stacks blockchain, these contracts provide a transparent, immutable tracking system for package updates and vulnerability anxiety metrics.

## What's New

### Contract 1: Breaking Change Roulette Simulator (283 lines)

A smart contract that predicts the likelihood of breaking changes in package updates based on semantic versioning patterns and historical data.

**Key Features:**
- Package registration and version tracking (major.minor.patch)
- Update history recording with breaking change indicators
- Risk score calculation combining version bump type and historical patterns
- Community prediction system with accuracy tracking
- Global statistics for breaking change rates across all packages

**Core Functions:**
- `register-package` - Initialize tracking for a new package
- `record-update` - Log version changes with breaking status and severity
- `calculate-risk` - Predict risk for proposed version updates
- `submit-prediction` - Allow community risk predictions
- Multiple read-only functions for querying package data and statistics

### Contract 2: NPM Audit Vulnerability Anxiety Index (381 lines)

A smart contract that quantifies developer stress from security vulnerability reports, differentiating between direct and transitive dependencies.

**Key Features:**
- Developer registration and scan tracking
- Anxiety score calculation based on vulnerability severity distribution
- Critical/High/Moderate/Low severity classification with weighted multipliers
- Distinction between direct dependencies (10x multiplier) and transitive (5x multiplier)
- Vulnerability resolution tracking with rewards
- Streak tracking for consistent security monitoring
- Comparative anxiety analysis against global average

**Core Functions:**
- `register-developer` - Initialize developer profile
- `record-scan` - Log vulnerability scan results with detailed breakdown
- `resolve-vulnerabilities` - Mark fixes and reduce anxiety score
- `update-streak` - Track consistent security monitoring habits
- Comprehensive read-only functions for stats, progress, and comparisons

## Technical Implementation

### Architecture Decisions

1. **No Cross-Contract Dependencies** - Each contract operates independently for maximum simplicity and security
2. **Integer-Based Calculations** - All scores use uint arithmetic to avoid floating-point complexity
3. **Block Height Timestamps** - Using `stacks-block-height` for temporal ordering
4. **Map-Based Storage** - Efficient data structures for package/developer tracking
5. **Authorization Checks** - Maintainer-only operations where appropriate

### Data Structures

**Breaking Change Roulette:**
- `packages` map: Core package version and statistics
- `update-history` map: Chronological update records
- `package-predictions` map: Community prediction tracking

**Vulnerability Anxiety Index:**
- `developer-scans` map: Aggregate developer statistics
- `scan-history` map: Individual scan records
- `vulnerability-details` map: Granular vulnerability tracking
- `anxiety-leaderboard` map: Top anxiety scores (future implementation)

### Validation

Both contracts pass `clarinet check` with only minor warnings about unchecked data (expected in read operations).

## Use Cases

1. **Package Maintainers** - Track breaking change patterns and improve versioning practices
2. **DevOps Teams** - Monitor vulnerability anxiety trends across development teams
3. **Security Auditors** - Analyze vulnerability response times and fix rates
4. **Community Research** - Aggregate data on semantic versioning reliability
5. **Gamification** - Leaderboards and achievements for security-conscious developers

## Testing

The contracts are syntactically valid and ready for unit testing. Test scaffolds have been generated in:
- `tests/breaking-change-roulette-simulator.test.ts`
- `tests/npm-audit-vulnerability-anxiety-index.test.ts`

## Configuration

Updated `Clarinet.toml` with both contract definitions and appropriate epoch settings for Clarity 2 features.

## Future Enhancements

- Implement leaderboard ranking system
- Add cross-contract trait for integration
- Enhanced prediction accuracy rewards
- Time-decay factors for historical risk
- Integration with real npm registry data via oracles

## Breaking Changes

None - this is the initial implementation.

## Migration Guide

No migration needed. Deploy both contracts independently to the Stacks network.

---

**Co-Authored-By:** Warp <agent@warp.dev>
