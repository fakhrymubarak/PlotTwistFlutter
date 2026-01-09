# ADR: State Management - GetX vs Riverpod

- Status: Accepted
- Date: 09/01/2026
- Deciders: Fakhry Mubarak with Codex Agent
- Drivers: velocity, simplicity, onboarding speed, consistency across the team

## Table of contents
- [Context](#context)
- [Decision](#decision)
- [Options considered](#options-considered)
- [Pros and cons](#pros-and-cons)
- [Consequences and guidelines](#consequences-and-guidelines)
- [References](#references)

## Context
PlotTwist needs a lightweight, consistent state management approach that can scale
across multiple features while keeping onboarding and implementation overhead low.
The team wants a solution that is easy to adopt, has clear patterns, and supports
fast iteration without excessive boilerplate.

## Decision
Adopt GetX for state management. It provides a simple, lightweight API with
minimal boilerplate and straightforward patterns for controllers, navigation, and
dependency injection. This aligns with the team's focus on delivery speed and
maintainability.

## Options considered
1) GetX
2) Riverpod

## Pros and cons

### GetX
- Pros:
  - Low boilerplate and fast iteration.
  - Simple controller-based approach is easy for new contributors.
  - Built-in dependency injection and navigation utilities.
- Cons:
  - Opinionated patterns can be inconsistent if not enforced.
  - Less compiler-enforced safety compared to Riverpod.

### Riverpod
- Pros:
  - Stronger compile-time safety and explicit dependency modeling.
  - Scales well for complex state graphs.
- Cons:
  - Higher learning curve and more boilerplate.
  - More verbose setup for smaller features.

## Consequences and guidelines
- Use GetX controllers for feature-specific state.
- Keep controllers small and scoped to a single feature or screen.
- Avoid global mutable state unless explicitly required.
- Document controller ownership in the feature folder when introducing new ones.

## References
- https://pub.dev/packages/get
- https://riverpod.dev
