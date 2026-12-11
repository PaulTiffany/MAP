import MAP.Continuation
import Mathlib.AlgebraicTopology.SimplicialComplex.Basic

namespace MAP.Discretion

open Consequence Continuation ReciprocalExample

/-- The Dowker complex on activities. A face has one common policy witness. -/
def complex (preserves : P → G → Prop) : PreAbstractSimplicialComplex G where
  faces := {s | s.Nonempty ∧ ∃ p, ∀ g ∈ s, preserves p g}
  isRelLowerSet_faces := by
    rintro s ⟨hs, p, hp⟩
    exact ⟨hs, fun t sub ht => ⟨ht, p, fun g hg => hp g (sub hg)⟩⟩

def menus (v : Access H C) (allowed : (v.View → C) → Prop)
    (perm : H → C → G → Prop) : PreAbstractSimplicialComplex G :=
  complex fun p g => allowed p ∧ ∀ h, perm h (p (v.read h)) g

theorem menusMono {fine coarse : Access H C} (red : Reduces fine coarse)
    (a : (fine.View → C) → Prop) (b : (coarse.View → C) → Prop)
    (perm : H → C → G → Prop)
    (closed : ∀ (d : fine.View → coarse.View) (p : coarse.View → C),
      (∀ h, d (fine.read h) = coarse.read h) → b p → a (p ∘ d)) :
    menus coarse b perm ≤ menus fine a perm := by
  obtain ⟨d, eq⟩ := red
  rintro s ⟨hs, p, hp⟩
  refine ⟨hs, p ∘ d, fun g hg => ⟨closed d p eq (hp g hg).1, ?_⟩⟩
  intro h
  simpa only [Function.comp_apply, eq] using (hp g hg).2 h

theorem receiptAddsFace (code : Bool → Bool) (hi : Function.Injective code) :
    let d := direction code
    let actual : Access Case Preparation :=
      ⟨d.actual.View, d.actual.read, fun q => .flexible (d.actual.enact q)⟩
    let silent : Access Case Preparation :=
      ⟨d.reference.View, d.reference.read, fun _ => .commit false⟩
    let perm := fun (h : Case) c g => permits (code h.2) c g
    let K := menus silent (fun _ => True) perm
    let L := menus actual (fun _ => True) perm
    K < L ∧ ∀ b : Bool, ({b} : Finset Bool) ∈ K ∧ ({b} : Finset Bool) ∈ L := by
  dsimp only
  obtain ⟨single, full, absent⟩ := receiptDefersCommitment code hi
  have topMem : (Finset.univ : Finset Bool) ∈
      menus (⟨(direction code).actual.View, (direction code).actual.read,
        fun q => .flexible ((direction code).actual.enact q)⟩ : Access Case Preparation)
        (fun _ => True) (fun h c g => permits (code h.2) c g) :=
    ⟨⟨false, Finset.mem_univ _⟩, _, fun g _ => ⟨trivial, fun h => full h g⟩⟩
  refine ⟨lt_of_le_not_ge ?_ ?_, fun b => ?_⟩
  · rintro s ⟨hs, _, _⟩
    exact ⟨hs, _, fun g _ => ⟨trivial, fun h => full h g⟩⟩
  · intro reverse
    obtain ⟨_, p, hp⟩ := reverse topMem
    exact absent ⟨p, fun h g => (hp g (Finset.mem_univ _)).2 h⟩
  · obtain ⟨p, hp⟩ := single b
    exact ⟨⟨Finset.singleton_nonempty _, p, fun g hg => by
      have eq := Finset.mem_singleton.mp hg
      subst g
      exact ⟨trivial, hp⟩⟩,
      ⟨Finset.singleton_nonempty _, _, fun g _ => ⟨trivial, fun h => full h g⟩⟩⟩

/-- A fixed opportunity universe bounds the supply of distinct faces. -/
theorem faceBound [Fintype G] (K : PreAbstractSimplicialComplex G)
    (faces : Finset (Finset G)) (present : ∀ s ∈ faces, s ∈ K) :
    faces.card ≤ 2 ^ Fintype.card G - 1 := by
  classical
  have sub : faces ⊆ (Finset.powerset (Finset.univ : Finset G)).erase ∅ := by
    intro s hs
    refine Finset.mem_erase.mpr ⟨?_, Finset.mem_powerset.mpr (Finset.subset_univ _)⟩
    exact (K.isRelLowerSet_faces.prop_of_mem (present s hs)).ne_empty
  calc
    _ ≤ ((Finset.powerset (Finset.univ : Finset G)).erase ∅).card :=
      Finset.card_le_card sub
    _ = _ := by simp [Finset.card_erase_of_mem, Finset.card_powerset]

end MAP.Discretion