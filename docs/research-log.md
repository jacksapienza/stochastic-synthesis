# Research Log — Stochastic Synthesis

## 2026-12-19 — From stochastic breakpoints to autoregressive processes

### Research objective

Investigate sound synthesis through recursive stochastic time-series models operating in the event domain, with independent control over amplitude evolution and temporal reconstruction.

### Phase 01 — Stochastic Breakpoint Generator

- Development of a demand-rate stochastic breakpoint generator in SuperCollider.
- Independent generation of breakpoint amplitudes and durations.
- Implementation of recursive state memory using `Dbufrd` and `Dbufwr`.
- Introduction of hysteresis through upper and lower amplitude thresholds.
- Stochastic amplitude increments and direction-dependent evolution.
- Exploration of duration regimes using Brownian processes.
- Introduction of stochastic persistence within temporal regimes.
- Linear interpolation through `DemandEnvGen`.

### Phase 02 — Autoregressive synthesis

Implementation of a first-order autoregressive process:

`x[n] = φ · x[n−1] + ε[n]`

Initial configuration:

- Autoregressive coefficient: 0.9.
- Innovation distribution: uniform, between −0.1 and 0.1.
- State memory: one buffer sample.
- No amplitude thresholds or explicit direction state.
- Event-based recursive evaluation.

The autoregressive model replaces explicit direction switching with a linear feedback mechanism.

### Architectural observations

- Demand-rate UGens represent processes evaluated upon request.
- Repeated requests to a stochastic UGen may generate different values.
- Buffer memory enables recursive state updates.
- Nested dependencies allow multiple state operations within a single demand chain.
- The unit delay represents a previous breakpoint rather than necessarily a previous audio sample.
- Statistical evolution and temporal reconstruction constitute two distinct layers of the synthesis architecture.

### Open research questions

- Behaviour of sub-sample breakpoint durations.
- Spectral consequences of irregular temporal sampling.
- Effects of interpolation on autoregressive spectral properties.
- Stability and amplitude distribution under variable coefficients.
- Comparison between sample-based and event-based autoregressive synthesis.
- Extension to AR(2), AR(p), ARMA and conditional variance models.

### Next experiments

- Comparison of positive and negative AR(1) coefficients.
- Fixed versus stochastic breakpoint durations.
- Implementation of AR(2).
- Investigation of oscillatory behaviour through complex-conjugate poles.

Experimental observations and theoretical predictions should be documented separately and validated through reproducible tests.

## 2026-12-20 — Second-order autoregressive synthesis

### Phase 03 — AR(2) and circular state memory

- Extension of the autoregressive architecture to a second-order model.
- Initial coefficients: φ₁ = 1.5, φ₂ = −0.7.
- Uniform innovations between −0.1 and 0.1.
- Exploration of recursive state management using demand-rate buffer operations.
- Identification of evaluation-order issues and repeated demand requests.
- Introduction of a two-cell circular buffer.
- Replacement of physical state shifting with alternating read and write indices.
- Independent Dseq streams for buffer addressing.
- Reduction to a single buffer write per breakpoint.

### Debugging methodology

- Deterministic testing through constant innovations.
- Numerical inspection using Demand.kr and Poll.
- Non-invasive buffer inspection using Buffer.getn.
- Explicit synchronization of buffer initialization through Server.sync.

### Pending validation

- Verify synchronization of independent demand-rate index streams.
- Compare generated values against the theoretical AR(2) recurrence.
- Investigate spectral properties and oscillatory behaviour.
- Generalize circular state memory to AR(p).
