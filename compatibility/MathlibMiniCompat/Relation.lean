/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

import MathlibMini
import Mathlib.Logic.Relation

/-!
# Compatibility: Relation

Relates the closures in `MathlibMini.Relation` to those in Mathlib's
`Relation`.

`SymmGen` is the same definition in both. `ReflTransGen` and `EqvGen` are
different inductive types with the same constructors. This module proves
that, for every relation `r`, each closure relates exactly the same pairs
as its Mathlib counterpart, and so the two are equal as relations.

If a Mathlib change breaks one of these theorems, this package fails
to build, which is the signal that the two have drifted apart.
-/

set_option autoImplicit false

namespace MathlibMiniCompat

universe u

variable {α : Type u}

/-! ### The same pairs -/

/--
The reflexive transitive closures relate the same pairs.
-/
theorem reflTransGen_iff (r : α → α → Prop) (a b : α) :
    MathlibMini.Relation.ReflTransGen r a b ↔ _root_.Relation.ReflTransGen r a b := by
  constructor
  · intro h
    induction h with
    | refl => exact .refl
    | tail _ hbc ih => exact ih.tail hbc
  · intro h
    induction h with
    | refl => exact .refl
    | tail _ hbc ih => exact ih.tail hbc

/--
The symmetric closures relate the same pairs.
-/
theorem symmGen_iff (r : α → α → Prop) (a b : α) :
    MathlibMini.Relation.SymmGen r a b ↔ _root_.Relation.SymmGen r a b :=
  Iff.rfl

/--
The equivalence closures relate the same pairs.
-/
theorem eqvGen_iff (r : α → α → Prop) (a b : α) :
    MathlibMini.Relation.EqvGen r a b ↔ _root_.Relation.EqvGen r a b := by
  constructor
  · intro h
    induction h with
    | rel _ _ hxy => exact .rel _ _ hxy
    | refl _ => exact .refl _
    | symm _ _ _ ih => exact .symm _ _ ih
    | trans _ _ _ _ _ hxy hyz => exact .trans _ _ _ hxy hyz
  · intro h
    induction h with
    | rel _ _ hxy => exact .rel _ _ hxy
    | refl _ => exact .refl _
    | symm _ _ _ ih => exact .symm _ _ ih
    | trans _ _ _ _ _ hxy hyz => exact .trans _ _ _ hxy hyz

/-! ### Equality of the closures -/

/--
The reflexive transitive closures are equal.
-/
theorem reflTransGen_eq (r : α → α → Prop) :
    MathlibMini.Relation.ReflTransGen r = _root_.Relation.ReflTransGen r :=
  funext fun a => funext fun b => propext (reflTransGen_iff r a b)

/--
The symmetric closures are equal.
-/
theorem symmGen_eq (r : α → α → Prop) :
    MathlibMini.Relation.SymmGen r = _root_.Relation.SymmGen r :=
  rfl

/--
The equivalence closures are equal.
-/
theorem eqvGen_eq (r : α → α → Prop) :
    MathlibMini.Relation.EqvGen r = _root_.Relation.EqvGen r :=
  funext fun a => funext fun b => propext (eqvGen_iff r a b)

/-! ### Statements

Each `MathlibMini` statement is also a proof of Mathlib's statement, once
the closures are identified. This checks the arguments as well. -/

example {r p : α → α → Prop} (h : r ≤ p) :
    _root_.Relation.ReflTransGen r ≤ _root_.Relation.ReflTransGen p := by
  rw [← reflTransGen_eq, ← reflTransGen_eq]
  exact MathlibMini.Relation.ReflTransGen.mono h

example {r p : α → α → Prop} (h : r ≤ p) :
    _root_.Relation.EqvGen r ≤ _root_.Relation.EqvGen p := by
  rw [← eqvGen_eq, ← eqvGen_eq]
  exact MathlibMini.Relation.EqvGen.mono h

example {r r' : α → α → Prop} [IsEquiv α r'] (h : r ≤ r') :
    _root_.Relation.EqvGen r ≤ r' := by
  rw [← eqvGen_eq]
  exact MathlibMini.Relation.eqvGen_le
    ⟨fun x => refl_of r' x, fun hxy => symm_of r' hxy, fun hxy hyz => trans_of r' hxy hyz⟩ h

example (r : α → α → Prop) :
    _root_.Relation.ReflTransGen r ≤ _root_.Relation.EqvGen r := by
  rw [← reflTransGen_eq, ← eqvGen_eq]
  exact MathlibMini.Relation.reflTransGen_le_eqvGen r

example (r : α → α → Prop) :
    _root_.Relation.ReflTransGen (_root_.Relation.SymmGen r) = _root_.Relation.EqvGen r := by
  rw [← reflTransGen_eq, ← symmGen_eq, ← eqvGen_eq]
  exact MathlibMini.Relation.reflTransGen_symmGen r

end MathlibMiniCompat
