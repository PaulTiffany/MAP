import Mathlib.Algebra.Algebra.Spectrum.Basic
import Mathlib.LinearAlgebra.Prod

namespace MAP.CrossReflection
variable {K A B : Type*} [Field K] [AddCommGroup A] [Module K A]
  [AddCommGroup B] [Module K B]

def cross (P : B →ₗ[K] A) (Q : A →ₗ[K] B) : Module.End K (A × B) :=
  (P.comp (LinearMap.snd K A B)).prod (Q.comp (LinearMap.fst K A B))

def flip : Module.End K (A × B) :=
  (LinearMap.fst K A B).prod (-(LinearMap.snd K A B))

def signUnit : (Module.End K (A × B))ˣ where
  val := flip
  inv := flip
  val_inv := by ext z <;> simp [flip, Module.End.mul_apply]
  inv_val := by ext z <;> simp [flip, Module.End.mul_apply]

theorem conjugate (P : B →ₗ[K] A) (Q : A →ₗ[K] B) :
    (signUnit : (Module.End K (A × B))ˣ) * cross P Q * ↑((signUnit : (Module.End K (A × B))ˣ)⁻¹) = -cross P Q := by
  ext z <;> simp [signUnit, flip, cross, Module.End.mul_apply]

theorem neg_mem_iff (P : B →ₗ[K] A) (Q : A →ₗ[K] B) (t : K) :
    -t ∈ spectrum K (cross P Q) ↔ t ∈ spectrum K (cross P Q) := by
  have hs : spectrum K (-cross P Q) = spectrum K (cross P Q) := by
    rw [← conjugate, spectrum.units_conjugate]
  conv_rhs => rw [← hs]
  simp only [spectrum.mem_iff, map_neg, sub_neg_eq_add]
  rw [← IsUnit.neg_iff]
  simp [add_comm]

end MAP.CrossReflection