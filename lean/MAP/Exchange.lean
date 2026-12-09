namespace MAP.Exchange

def roundTrip (send : A → B) (reply : B → A) : A → A := reply ∘ send

theorem indistinguishableAfterReturn (send : A → B) (reply : B → A)
    (observe : A → V) {x y : A} (h : send x = send y) :
    observe (roundTrip send reply x) = observe (roundTrip send reply y) :=
  congrArg (observe ∘ reply) h

/-- Faithful shade is the commuting observation square of Book V. -/
theorem faithfulComposition (f : A → B) (g : B → C)
    (a : A → V) (b : B → V) (c : C → V)
    (hf : ∀ x, b (f x) = a x) (hg : ∀ y, c (g y) = b y) (x : A) :
    c (g (f x)) = a x := (hg _).trans (hf _)

theorem exactReturnPreserves (f : A → B) (g : B → A)
    (h : ∀ x, g (f x) = x) (observe : A → V) (x : A) :
    observe (roundTrip f g x) = observe x := congrArg observe (h x)

/-- Book VII's simultaneous reflective interaction on the product state. -/
def interaction (toA : B → A) (toB : A → B) (s : A × B) : A × B :=
  (toA s.2, toB s.1)

theorem twoSteps (toA : B → A) (toB : A → B) (s : A × B) :
    interaction toA toB (interaction toA toB s) =
      (roundTrip toB toA s.1, roundTrip toA toB s.2) := rfl

end MAP.Exchange