/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

import MathlibMini

/-!
# Tests: Relation.Basic

Checks the public surface of `MathlibMini.Relation` from an importing module.
-/

set_option autoImplicit false

namespace MathlibMiniTest.Relation.Basic

open MathlibMini.Relation

variable {α : Type} {r p : α → α → Prop} {a b c : α}

/-! ### Constructors and arguments, as in Mathlib -/

example : ReflTransGen r a a :=
  ReflTransGen.refl

example (hab : ReflTransGen r a b) (hbc : r b c) : ReflTransGen r a c :=
  hab.tail hbc

example (h : r a b) : EqvGen r a b :=
  EqvGen.rel a b h

example (h : EqvGen r a b) : EqvGen r b a :=
  EqvGen.symm a b h

example (hab : EqvGen r a b) (hbc : EqvGen r b c) : EqvGen r a c :=
  EqvGen.trans a b c hab hbc

/-- The symmetric closure is exposed: it unfolds by `Iff.rfl` in an importer. -/
example : SymmGen r a b ↔ r a b ∨ r b a :=
  Iff.rfl

/-! ### Theorems -/

example (h : r a b) : ReflTransGen r a b :=
  .single h

example (hab : ReflTransGen r a b) (hbc : ReflTransGen r b c) : ReflTransGen r a c :=
  hab.trans hbc

example (h : ∀ a b, r a b → p a b) (hab : ReflTransGen r a b) : ReflTransGen p a b :=
  ReflTransGen.mono h a b hab

example (h : ∀ a b, r a b → p a b) (hab : EqvGen r a b) : EqvGen p a b :=
  EqvGen.mono h a b hab

example : Equivalence (EqvGen r) :=
  EqvGen.equivalence r

/-- The least equivalence relation: equality absorbs a relation inside it. -/
example (h : ∀ a b, r a b → a = b) (hab : EqvGen r a b) : a = b :=
  eqvGen_le ⟨fun _ => rfl, Eq.symm, Eq.trans⟩ h a b hab

example (hab : ReflTransGen r a b) : EqvGen r a b :=
  reflTransGen_le_eqvGen r a b hab

example (h : SymmGen r a b) : SymmGen r b a :=
  h.symm

/-- The closure of a symmetric relation can be reversed. -/
example [Std.Symm r] (h : ReflTransGen r a b) : ReflTransGen r b a :=
  Std.Symm.symm a b h

example : ReflTransGen (SymmGen r) a b ↔ EqvGen r a b := by
  rw [reflTransGen_symmGen]

/-- `ReflTransGen.refl` is tagged `@[refl]`, so `rfl` closes the goal. -/
example : ReflTransGen r a a := by
  rfl

/-! ### The closures differ -/

/-- One step from `false` to `true`, and nothing else. -/
def step (x y : Bool) : Prop :=
  x = false ∧ y = true

/-- Reachability is directed: the step cannot be undone. -/
example : ReflTransGen step false true ∧ ¬ ReflTransGen step true false := by
  refine ⟨.single ⟨rfl, rfl⟩, fun h => ?_⟩
  cases h with
  | tail _ h => exact Bool.noConfusion h.2

/-- The equivalence closure relates the same pair in both directions. -/
example : EqvGen step true false :=
  EqvGen.symm _ _ (EqvGen.rel _ _ ⟨rfl, rfl⟩)

/-- The symmetric closure relates no element to itself here. -/
example : ¬ SymmGen step false false := by
  intro h
  cases h with
  | inl h => exact Bool.noConfusion h.2
  | inr h => exact Bool.noConfusion h.2

end MathlibMiniTest.Relation.Basic
