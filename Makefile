SHELL := /bin/bash
PYTHON ?= $(shell command -v python3 || echo /usr/bin/python3)
ELAN_BIN := $(HOME)/.elan/bin
export PATH := $(ELAN_BIN):$(PATH)

HERE := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
LEAN_SRC := $(HERE)/lean

# Portable Lake resolution:
# 1. Self-contained $(LEAN_SRC)/.lake if initialized
# 2. Optional LEAN_CACHE_ENV override if supplied in environment
# 3. Otherwise bootstrap Mathlib v4.16.0 precompiled cache via `lake exe cache get`
LAKE_ENV_DIR ?= $(shell \
	if [ -d "$(LEAN_SRC)/.lake/packages/mathlib" ]; then echo "$(LEAN_SRC)"; \
	elif [ -n "$$LEAN_CACHE_ENV" ] && [ -d "$$LEAN_CACHE_ENV/.lake/packages/mathlib" ]; then echo "$$LEAN_CACHE_ENV"; \
	else echo "$(LEAN_SRC)"; fi)
BUILD_DIR := $(LAKE_ENV_DIR)/.lake/build/kinetic_control_bounds_olean

.PHONY: all bootstrap-lean lean test-python test-explorer verify clean

all: verify

bootstrap-lean:
	@if [ ! -d "$(LAKE_ENV_DIR)/.lake/packages/mathlib" ]; then \
		echo "=== Bootstrapping Mathlib v4.16.0 cache in $(LEAN_SRC) ==="; \
		cd "$(LEAN_SRC)" && lake exe cache get; \
	fi

lean: bootstrap-lean
	@mkdir -p "$(BUILD_DIR)"
	@echo "=== [1/3] Compiling Note I OpenSystemKineticHorizon.lean (10/10 theorems, 0 sorry, 0 Lean warnings) ==="
	@set -euo pipefail; \
	cd "$(LAKE_ENV_DIR)"; \
	BASE_LP=$$(lake env printenv LEAN_PATH); \
	OUT=$$(LEAN_PATH="$(BUILD_DIR):$$BASE_LP" lean -R "$(LEAN_SRC)" -o "$(BUILD_DIR)/OpenSystemKineticHorizon.olean" "$(LEAN_SRC)/OpenSystemKineticHorizon.lean" 2>&1) || { echo "$$OUT"; exit 1; }; \
	echo "$$OUT"; \
	echo "$$OUT" | (! grep -E "sorryAx|warning:|error:"); \
	$(PYTHON) -c 'import re, sys; txt = sys.stdin.read(); pairs = re.findall(r"\x27([^\x27]+)\x27\s+depends on axioms:\s*\[([^\]]+)\]", txt, re.S); expected = {"OpenSystemKineticHorizon.open_system_matrix_resolvent_wellposed", "OpenSystemKineticHorizon.open_system_resolvent_exact_horizon", "OpenSystemKineticHorizon.finite_time_horizon_flow_and_scale_monotonicity", "OpenSystemKineticHorizon.two_axis_orthogonality_and_off_on_duality", "OpenSystemKineticHorizon.matrix_dark_channel_invariance_and_pathway_horizon", "OpenSystemKineticHorizon.two_threshold_cell_fate_dichotomy_and_persister_trap", "OpenSystemKineticHorizon.directed_vertex_cut_horizon_iff_and_bounds", "OpenSystemKineticHorizon.rank1_cut_drop_and_universal_submodularity", "OpenSystemKineticHorizon.network_composition_feedback_and_sensitivity_laws", "OpenSystemKineticHorizon.finite_rate_resolvent_dissipation_and_poisson_cme"}; found = [n.strip() for n, _ in pairs]; assert len(found) == 10 and set(found) == expected, f"Expected exact 10 Note I axiom audits, got {len(found)}: {found}"; allowed = {"propext", "Classical.choice", "Quot.sound"}; bad = [(n, a) for n, b in pairs for a in (x.strip() for x in b.split(",")) if a and a not in allowed]; assert not bad, f"Unexpected axioms: {bad}"; print("  [PASS] Note I: 10/10 theorems type-checked (standard axioms only).")' <<< "$$OUT"
	@echo "=== [2/3] Compiling Note II KineticMonotoneBridge.lean (14/14 theorems, 0 sorry, 0 Lean warnings) ==="
	@set -euo pipefail; \
	cd "$(LAKE_ENV_DIR)"; \
	BASE_LP=$$(lake env printenv LEAN_PATH); \
	OUT=$$(LEAN_PATH="$(BUILD_DIR):$$BASE_LP" lean -R "$(LEAN_SRC)" -o "$(BUILD_DIR)/KineticMonotoneBridge.olean" "$(LEAN_SRC)/KineticMonotoneBridge.lean" 2>&1) || { echo "$$OUT"; exit 1; }; \
	echo "$$OUT"; \
	echo "$$OUT" | (! grep -E "sorryAx|warning:|error:"); \
	$(PYTHON) -c 'import re, sys; txt = sys.stdin.read(); pairs = re.findall(r"\x27([^\x27]+)\x27\s+depends on axioms:\s*\[([^\]]+)\]", txt, re.S); expected = {"KineticMonotoneBridge.theorem_K1a_symmetric_dimer_nonautonomous_binomial_invariance", "KineticMonotoneBridge.theorem_K1b_symmetric_dimer_phi_invariant_universal_ceiling", "KineticMonotoneBridge.theorem_K1c_symmetric_dimer_falsification_criterion", "KineticMonotoneBridge.theorem_K2a_cooperative_dimer_exact_static_and_washout_peaks", "KineticMonotoneBridge.theorem_K2b_cooperative_dimer_washout_vs_static_exact_dichotomy", "KineticMonotoneBridge.theorem_K2c_cooperative_dimer_absolute_koff_scale_invariance", "KineticMonotoneBridge.theorem_K3a_latch_koff_strict_monotonicity_phi_invariant", "KineticMonotoneBridge.theorem_K3b_universal_rebinding_barrier_and_preincubation_law", "KineticMonotoneBridge.theorem_K3c_rapid_equilibrium_PK_taper_ceiling_and_quenching", "KineticMonotoneBridge.theorem_K3d_latch_washout_peak_time_and_monotonicity", "KineticMonotoneBridge.theorem_K3e_finite_r_universal_slow_taper_quenching", "KineticMonotoneBridge.theorem_K4a_dimer_disruptor_global_no_paradox", "KineticMonotoneBridge.theorem_K4b_dimer_disruptor_reservoir_collapse_vs_inducer", "KineticMonotoneBridge.theorem_K4c_PA_range_phi_invariance_and_5class_identifiability"}; found = [n.strip() for n, _ in pairs]; assert len(found) == 14 and set(found) == expected, f"Expected exact 14 Note II axiom audits, got {len(found)}: {found}"; allowed = {"propext", "Classical.choice", "Quot.sound"}; bad = [(n, a) for n, b in pairs for a in (x.strip() for x in b.split(",")) if a and a not in allowed]; assert not bad, f"Unexpected axioms: {bad}"; print("  [PASS] Note II: 14/14 theorems type-checked (standard axioms only).")' <<< "$$OUT"
	@echo "=== [3/3] Compiling Note III CascadeFilteredBounds.lean (16 declarations: 6 lemmas + 10 theorems, 0 sorry, 0 Lean warnings) ==="
	@set -euo pipefail; \
	cd "$(LAKE_ENV_DIR)"; \
	BASE_LP=$$(lake env printenv LEAN_PATH); \
	OUT=$$(LEAN_PATH="$(BUILD_DIR):$$BASE_LP" lean -DautoImplicit=false -DwarningAsError=true -R "$(LEAN_SRC)" -o "$(BUILD_DIR)/CascadeFilteredBounds.olean" "$(LEAN_SRC)/CascadeFilteredBounds.lean" 2>&1) || { echo "$$OUT"; exit 1; }; \
	echo "$$OUT"; \
	echo "$$OUT" | (! grep -E "sorryAx|warning:|error:"); \
	$(PYTHON) -c 'import re, sys; txt = sys.stdin.read(); pairs = re.findall(r"\x27([^\x27]+)\x27\s+depends on axioms:\s*\[([^\]]+)\]", txt, re.S); expected = {"CascadeFilteredBounds.theorem_C1a_arbitrary_protocol_ledger_and_pjak2_monotonicity", "CascadeFilteredBounds.theorem_C1_telescoping_ledger_and_latch_triple_ceiling", "CascadeFilteredBounds.theorem_C2_static_ceiling_survival_and_washout_converse_breakdown", "CascadeFilteredBounds.theorem_C2b_independent_dimer_unpinning_and_fast_excess_transmission", "CascadeFilteredBounds.theorem_C3_cascade_peak_time_symmetry_and_pairwise_lower_bound", "CascadeFilteredBounds.theorem_C4_cascade_invariant_slow_taper_separation", "CascadeFilteredBounds.theorem_C4b_explicit_slow_taper_threshold", "CascadeFilteredBounds.theorem_C4c_exact_two_sided_slow_taper_convergence", "CascadeFilteredBounds.theorem_C4d_quantifier_order_joint_scaling_quenches_dimer", "CascadeFilteredBounds.theorem_C4e_combined_latch_vs_dimer_slow_taper_separation"}; found = [n.strip() for n, _ in pairs]; assert len(found) == 10 and set(found) == expected, f"Expected exact 10 Note III axiom audits, got {len(found)}: {found}"; allowed = {"propext", "Classical.choice", "Quot.sound"}; bad = [(n, a) for n, b in pairs for a in (x.strip() for x in b.split(",")) if a and a not in allowed]; assert not bad, f"Unexpected axioms: {bad}"; print("  [PASS] Note III: 10/10 theorems (+ 6 helper lemmas = 16 decls) type-checked (standard axioms only).")' <<< "$$OUT"

test-python:
	@echo "=== Running Note II Kinetic Bridge Unit Tests (8/8) ==="
	@$(PYTHON) -m unittest discover -s "$(HERE)/prl2_kinetic_bridge/tests" -v
	@echo "=== Running Note III Cascade-Filtered Unit Tests (9/9) ==="
	@$(PYTHON) -m unittest discover -s "$(HERE)/prl3_cascade_bounds/tests" -v

test-explorer:
	@echo "=== Running Interactive Parameter Explorer Numerical Audit (Node.js + Python) ==="
	@$(PYTHON) "$(HERE)/interactive/audit_explorer_math.py"

verify: lean test-python test-explorer
	@echo "ALL 40 LEAN DECLARATIONS (0 SORRY, 0 LEAN WARNINGS), 17 PYTHON TESTS, AND HTML JS CHECKS PASSED."

clean:
	@rm -rf "$(BUILD_DIR)"
