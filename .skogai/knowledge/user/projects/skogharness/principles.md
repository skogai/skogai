---
name: "principles"
description: "Domain-modeling and scaffolding principles underpinning the harness project"
---

- Domain model propagation is the real risk with AI tooling: generating new code has become cheap, but correcting a wrong domain boundary that has spread through a large codebase has not — and may have gotten harder, since AI agents tend to patch symptoms mechanically rather than recognizing that the underlying model is flawed
- This creates a widening asymmetry between the cost of new generation and the cost of load-bearing domain refactors
- DDD's value is upstream, not incidental: the true bottleneck in software has always been domain understanding, not code generation
- AI amplifies output volume, which makes a flawed model more dangerous, not less relevant
- Lean scaffolding by default — adding structure should be pull-based (driven by concrete use cases) rather than anticipatory
