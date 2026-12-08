import Lake
open Lake DSL

package «KineticControlBounds» where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "v4.16.0"

@[default_target]
lean_lib «OpenSystemKineticHorizon» where
  roots := #[`OpenSystemKineticHorizon]

@[default_target]
lean_lib «KineticMonotoneBridge» where
  roots := #[`KineticMonotoneBridge]

@[default_target]
lean_lib «CascadeFilteredBounds» where
  roots := #[`CascadeFilteredBounds]
