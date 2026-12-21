module

public meta import Lean.Elab.Command
import all Barnard
import all Barnard.Binomial
import all Barnard.Crossing
import all Barnard.Cutoff
import all Barnard.Defs
import all Barnard.Exact
import all Barnard.Model
import all Barnard.Power
import all Barnard.Prefix
import all Barnard.Region
import all Barnard.Size
import all Palomar.Solution

/-! Check every project declaration, including private helpers and generated definitions.
The full imports expose the proofs to Lean's axiom collector. -/

open Lean Elab Command

run_cmd do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  for m in env.header.moduleNames, data in env.header.moduleData do
    unless (`Barnard).isPrefixOf m || m == `Palomar.Solution do continue
    for c in data.constNames do
      let axs ← liftCoreM <| collectAxioms c
      if axs.any (!allowed.contains ·) then
        throwError m!"unexpected axioms in {c}: {axs}"
      if (`BarnardChallenge).isPrefixOf c && (env.find? c).any (·.isTheorem) then
        logInfo m!"{c}: {axs}"
  logInfo "Axiom audit passed."
