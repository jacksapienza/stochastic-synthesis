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

## 2026-12-21 — Autoregressive duration modelling and pole-based parametrization

### Phase 04 — Autoregressive breakpoint durations

Extension of the event-based synthesis architecture through an independent AR(1) process controlling breakpoint durations.

The duration process is defined as:

\[
d*n = \mu_d(1-\psi)+\psi d*{n-1}+\eta_n
\]

Development of a statistical parametrization based on:

- Stationary mean duration.
- Desired stationary standard deviation.
- Autoregressive coefficient.
- Uniform innovation distribution.
- Explicit control of duration positivity.

For uniformly distributed innovations over the interval [-a, a], the innovation amplitude is derived from the desired stationary standard deviation:

\[
a=\sigma_d\sqrt{3(1-\psi^2)}
\]

### Duration positivity constraint

Derivation of an upper bound for the admissible stationary standard deviation:

\[
\sigma\_{\max}=
\frac{\mu_d(1-|\psi|)}
{\sqrt{3(1-\psi^2)}}
\]

Implementation of parameter-domain limiting rather than output clipping, preserving the linear autoregressive structure.

A safety factor of 0.99 is applied to the theoretical upper bound.

The constraint assumes stable, fixed coefficients and appropriate initialization of the duration state.

### Phase 05 — Combined autoregressive architectures

Implementation and exploration of two synthesis configurations:

- AR(1) amplitude process + AR(1) duration process.
- AR(2) amplitude process + AR(1) duration process.

Both architectures use independent stochastic innovations, demand-rate recursive state updates and linear interpolation through `DemandEnvGen`.

### Preliminary perceptual observations

- Positive amplitude coefficients close to unity produce predominantly low-frequency stochastic behaviour.
- Negative amplitude coefficients favour alternating trajectories and higher-frequency spectral concentration.
- Negative duration coefficients introduce alternating temporal deviations around the stationary mean.
- Combined negative amplitude and duration coefficients produce perceptually interesting stochastic waveforms.
- Initial conditions significantly influence transient temporal behaviour.
- AR(1) exploration remains predominantly noise-oriented, motivating further investigation of AR(2) resonant behaviour.

These observations are qualitative and require quantitative spectral and statistical validation.

### Phase 06 — Theoretical foundations of pole-based AR(2) synthesis

Derivation of the characteristic equation:

\[
\lambda^2-\phi_1\lambda-\phi_2=0
\]

Introduction of complex-conjugate poles:

\[
\lambda\_{1,2}=re^{\pm j\theta}
\]

Derivation of the homogeneous solution:

\[
x[n]=r^n(A\cos(n\theta)+B\sin(n\theta))
\]

Derivation of the autoregressive coefficients from polar coordinates:

\[
\phi_1=2r\cos(\theta)
\]

\[
\phi_2=-r^2
\]

This parametrization separates oscillatory persistence from angular frequency in the event domain.

The stochastic process can be interpreted as the superposition of the system responses to successive innovations.

### Pending investigations

- Implementation and perceptual exploration of pole-based AR(2) parametrization.
- Relationship between pole angle and spectral peak frequency.
- Independent control of amplitude variance.
- Minimum breakpoint duration constrained by the audio sampling period.
- Spectral consequences of stochastic temporal reconstruction.
- Influence of initial conditions as compositional parameters.
- Comparison between theoretical predictions and measured statistical properties.
- Reproducible experiments using controlled random seeds.

## 2026-12-27 — Demand-rate ARMA(2,1) implementation

### Phase 07 — Moving-average component and innovation memory

Implementation of an ARMA(2,1) stochastic breakpoint generator combining second-order autoregressive dynamics with first-order moving-average excitation.

The amplitude recurrence is defined as:

`x[n] = φ₁x[n−1] + φ₂x[n−2] + ε[n] + βε[n−1]`

The autoregressive coefficients retain the pole-based parametrization developed in previous experiments.

### Implementation architecture

- Two buffer cells for circular autoregressive state memory.
- One additional buffer cell for the previous innovation.
- Uniformly distributed stochastic innovations.
- Fixed breakpoint durations.
- Linear interpolation through DemandEnvGen.
- Cascaded demand-rate buffer operations.

### Architectural observations

The implementation exploits the return value of Dbufwr to generate, store and propagate the current innovation through a single demand operation.

The previous innovation must be retrieved before the current innovation overwrites the corresponding buffer cell.

This introduces an important distinction between algebraic commutativity and computational evaluation order. Reversing the operands may alter the behaviour of the model because demand-rate operations can produce side effects on the internal state.

### Initial experimental configuration

- Pole radius: 0.98
- Pole angle: π/16
- MA coefficient: 0.5
- Breakpoint duration: 1 ms
- Innovation distribution: uniform, [-0.1, 0.1]
- Initial buffer state: [0, 0, 0]

### Further investigations

- Deterministic validation of demand evaluation order.
- Comparison between theoretical and measured frequency responses.
- Exploration of positive and negative MA coefficients.
- Investigation of spectral zeros and pole-zero interactions.
- Extension to higher-order MA processes.
- Reintroduction of autoregressive breakpoint durations.
- Time-varying pole and zero parametrization.

## 2026-12-28 — ARMA validation and frequency-domain analysis

### Phase 08 — Deterministic validation

The demand-rate ARMA(2,1) implementation was tested through:

- Isolated MA(1) response using deterministic innovations.
- Verification of demand-rate evaluation order and innovation memory.
- Validation of the complete ARMA recurrence.
- Impulse response analysis and observation of damped oscillatory behaviour.

The tests confirmed the importance of reading the previous innovation before overwriting its buffer location.

### Phase 09 — Impulse response acquisition

A dedicated 256-sample capture buffer was introduced, separate from the recursive state buffer.

Two cascaded Dbufwr operations allow the recursive state to be updated and the resulting output to be recorded through a single demand request.

The captured impulse response was transferred asynchronously from scsynth to sclang for offline numerical analysis.

### Phase 10 — Preliminary frequency-domain validation

Model parameters:

- AR coefficient 1: 1.5
- AR coefficient 2: −0.7
- MA coefficient: 0.5
- Impulse response length: 256 samples

The theoretical DC gain H(1) = 7.5 was successfully matched by summing the captured impulse response.

The Nyquist reference vector was constructed using alternating positive and negative unit values. Its scalar product with the impulse response provides the corresponding DFT coefficient.

### Next steps

- Confirm the numerical Nyquist gain against the analytical transfer function.
- Implement the complete DFT or FFT of the captured impulse response.
- Compare measured and analytical magnitude responses.
- Quantify numerical and truncation errors.
- Investigate the spectral effects of moving-average coefficients and zero placement.
- Reintroduce stochastic breakpoint durations after completing fixed-step validation.

## 2027-01-01 — Full frequency-domain validation

The magnitude response of the demand-rate ARMA(2,1) implementation was validated against its analytical transfer function.

**Experimental configuration**

- AR coefficients: φ₁ = 1.5, φ₂ = −0.7
- MA coefficient: β₁ = 0.5
- Impulse response length: 256 samples
- Frequency bins evaluated: 129 (DC to Nyquist)
- Spectral analysis: manually implemented DFT

**Numerical results**

| Metric                        |              Value |
| ----------------------------- | -----------------: |
| Maximum absolute error        | 1.438362915 × 10⁻⁶ |
| Mean absolute error (MAE)     | 2.932363951 × 10⁻⁷ |
| Root mean square error (RMSE) | 4.785895079 × 10⁻⁷ |

The results demonstrate close numerical agreement between the measured and analytical magnitude responses. Residual discrepancies are consistent with finite-precision arithmetic.

This experiment validates the magnitude response of the recursive demand-rate architecture for the tested coefficient configuration. Phase response and time-varying configurations remain outside the scope of this validation.

## 2027-01-01 — Spectral validation and time-varying ARMA(2,2)

### Phase 11 — Full frequency-domain validation

The magnitude response of the demand-rate ARMA(2,1) implementation was compared against its analytical transfer function.

A manual DFT implementation was developed in SuperCollider using real and imaginary sinusoidal reference vectors and scalar products.

Experimental configuration:

- AR coefficients: φ₁ = 1.5, φ₂ = −0.7
- MA coefficient: β₁ = 0.5
- Impulse response length: 256 samples
- Frequency bins: 129, from DC to Nyquist

Numerical results:

| Metric                 |               Value |
| ---------------------- | ------------------: |
| Maximum absolute error | 1.4383629149961e-06 |
| MAE                    | 2.9323639506227e-07 |
| RMSE                   | 4.7858950791978e-07 |

The results confirm close numerical agreement between the experimental and analytical magnitude responses for the tested configuration.

Figure: `img/ARMA21_magnitude_response_error.png`

### Phase 12 — ARMA(2,2) implementation

The ARMA(2,1) architecture was independently reconstructed and subsequently extended to include a second delayed innovation.

The new implementation uses four memory cells organized into two circular memory structures:

- Cells 0–1: previous output values.
- Cells 2–3: previous innovations.

Each iteration requires two memory writes. Both delayed innovations must be read before the oldest innovation is overwritten.

The architecture preserves the demand-rate evaluation strategy developed in previous experiments.

### Phase 13 — Time-varying ARMA(2,2) and sound exploration

Initial sound experiments explored independent modulation of pole radius, pole angle and moving-average coefficients.

Experimental configuration:

- Pole radius: sinusoidal modulation at 16 Hz, range 0.01–0.99.
- Pole angle: initially π, subsequently dynamically modulated.
- β₁: sinusoidal modulation at 0.7 Hz, range −2 to 2.
- β₂: sinusoidal modulation at 0.2 Hz, range −1 to 1.
- Breakpoint duration: 0.0001 seconds.
- Uniform innovations: −0.1 to 0.1.
- Linear interpolation.

Dynamic pole-angle modulation produced particularly promising perceptual results.

The nominal oscillation frequency associated with the pole angle and constant breakpoint duration is:

f = θ / (2πd)

This relationship does not necessarily describe the actual spectral maximum under time-varying conditions.

### Pending investigations

- Deterministic validation of the MA(2) component.
- Further compositional exploration of TV-ARMA(2,2).
- Stability analysis under time-varying coefficients.
- Reintroduction of autoregressive breakpoint durations.
- Polar parametrization of MA(2) zeros: postponed, retained in the research roadmap.
- ARCH and GARCH models.
- Markov-switching autoregressive models.
- Coupled autoregressive processes.
