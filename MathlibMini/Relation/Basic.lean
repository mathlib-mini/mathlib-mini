/-
Copyright (c) 2018 Johannes Hölzl. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Johannes Hölzl

Adapted from Mathlib v4.37.1, `Mathlib/Logic/Relation.lean`.
Modified by Denise M. Case, 2026: selected definitions and theorems only,
stated and proved with Lean core.
-/
module

/-!
# Relations: Basic

Closures of a relation `r : α → α → Prop`:

- `ReflTransGen r`: the reflexive transitive closure;
- `SymmGen r`: the symmetric closure;
- `EqvGen r`: the equivalence closure.

The definitions, names, and arguments follow Mathlib's `Relation` namespace.
Mathlib states inclusions as `r ≤ p`. Lean core has no order on relations,
so they are written here as `∀ a b, r a b → p a b`, which is what `r ≤ p`
unfolds to. Mathlib's `eqvGen_le` takes an `IsEquiv` instance; here it takes
an `Equivalence`, because `IsEquiv` is not in Lean core.

This module provides the closures and the theorems that relate them.
It depends only on Lean core.

This is an independent, unofficial library.
-/

set_option autoImplicit false

namespace MathlibMini

universe u

@[expose] public section

namespace Relation

variable {α : Type u} {r : α → α → Prop} {a b c : α}

/--
`ReflTransGen r`: the reflexive transitive closure of `r`.
-/
inductive ReflTransGen (r : α → α → Prop) (a : α) : α → Prop
  /-- Every element is related to itself. -/
  | refl : ReflTransGen r a a
  /-- A chain is extended by one step at its end. -/
  | tail {b c : α} : ReflTransGen r a b → r b c → ReflTransGen r a c

attribute [refl] ReflTransGen.refl

/--
`SymmGen r`: the symmetric closure of `r`.
`SymmGen r a b` means that either `r a b` or `r b a`.
-/
def SymmGen (r : α → α → Prop) (a b : α) : Prop :=
  r a b ∨ r b a

variable (r) in
/--
`EqvGen r`: the equivalence closure of `r`.
-/
inductive EqvGen : α → α → Prop
  /-- Related elements are equivalent. -/
  | rel x y : r x y → EqvGen x y
  /-- Every element is equivalent to itself. -/
  | refl x : EqvGen x x
  /-- Equivalence can be reversed. -/
  | symm x y : EqvGen x y → EqvGen y x
  /-- Equivalences can be joined end to end. -/
  | trans x y z : EqvGen x y → EqvGen y z → EqvGen x z

/-! ### Symmetric closure -/

/--
The symmetric closure is symmetric.
-/
@[symm]
theorem SymmGen.symm : SymmGen r a b → SymmGen r b a :=
  Or.symm

instance : Std.Symm (SymmGen r) where
  symm _ _ := SymmGen.symm

/-! ### Reflexive transitive closure -/

namespace ReflTransGen

/--
The reflexive transitive closure is transitive.
-/
theorem trans (hab : ReflTransGen r a b) (hbc : ReflTransGen r b c) :
    ReflTransGen r a c := by
  induction hbc with
  | refl => exact hab
  | tail _ hcd hac => exact hac.tail hcd

/--
One step is a chain.
-/
theorem single (hab : r a b) : ReflTransGen r a b :=
  refl.tail hab

/--
The reflexive transitive closure of a symmetric relation is symmetric.
-/
instance stdSymm [Std.Symm r] : Std.Symm (ReflTransGen r) where
  symm _ _ h := by
    induction h with
    | refl => exact refl
    | tail _ hbc ih => exact (single (Std.Symm.symm _ _ hbc)).trans ih

/--
The reflexive transitive closure is monotone in the relation.
-/
theorem mono {p : α → α → Prop} (h : ∀ a b, r a b → p a b) :
    ∀ a b, ReflTransGen r a b → ReflTransGen p a b := by
  intro _ _ hab
  induction hab with
  | refl => exact refl
  | tail _ hbc ih => exact ih.tail (h _ _ hbc)

end ReflTransGen

/-! ### Equivalence closure -/

variable (r) in
/--
The equivalence closure is an equivalence relation.
-/
theorem EqvGen.equivalence : Equivalence (EqvGen r) :=
  ⟨EqvGen.refl, EqvGen.symm _ _, EqvGen.trans _ _ _⟩

/--
The equivalence closure is monotone in the relation.
-/
theorem EqvGen.mono {p : α → α → Prop} (h : ∀ a b, r a b → p a b) :
    ∀ a b, EqvGen r a b → EqvGen p a b := by
  intro _ _ hab
  induction hab with
  | rel _ _ hxy => exact EqvGen.rel _ _ (h _ _ hxy)
  | refl _ => exact EqvGen.refl _
  | symm _ _ _ ih => exact EqvGen.symm _ _ ih
  | trans _ _ _ _ _ hxy hyz => exact EqvGen.trans _ _ _ hxy hyz

/--
The equivalence closure is the least equivalence relation containing `r`:
it is contained in every equivalence relation that contains `r`.
-/
theorem eqvGen_le {r' : α → α → Prop} (hr' : Equivalence r')
    (h : ∀ a b, r a b → r' a b) : ∀ a b, EqvGen r a b → r' a b := by
  intro _ _ hab
  induction hab with
  | rel _ _ hxy => exact h _ _ hxy
  | refl _ => exact hr'.refl _
  | symm _ _ _ ih => exact hr'.symm ih
  | trans _ _ _ _ _ hxy hyz => exact hr'.trans hxy hyz

/-! ### Relating the closures -/

variable (r) in
/--
The reflexive transitive closure is contained in the equivalence closure.
-/
theorem reflTransGen_le_eqvGen : ∀ a b, ReflTransGen r a b → EqvGen r a b := by
  intro _ _ hab
  induction hab with
  | refl => exact EqvGen.refl _
  | tail _ hbc ih => exact EqvGen.trans _ _ _ ih (EqvGen.rel _ _ hbc)

variable (r) in
/--
Chains of steps taken in either direction give exactly the equivalence
closure.
-/
theorem reflTransGen_symmGen : ReflTransGen (SymmGen r) = EqvGen r := by
  funext x y
  apply propext
  constructor
  · intro h
    induction h with
    | refl => exact EqvGen.refl _
    | tail _ hbc ih =>
      cases hbc with
      | inl hbc => exact EqvGen.trans _ _ _ ih (EqvGen.rel _ _ hbc)
      | inr hcb => exact EqvGen.trans _ _ _ ih (EqvGen.symm _ _ (EqvGen.rel _ _ hcb))
  · intro h
    induction h with
    | rel _ _ hxy => exact ReflTransGen.single (Or.inl hxy)
    | refl _ => exact ReflTransGen.refl
    | symm _ _ _ ih => exact Std.Symm.symm _ _ ih
    | trans _ _ _ _ _ hxy hyz => exact hxy.trans hyz

end Relation

end -- public section

end MathlibMini
