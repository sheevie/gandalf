module Differentiate where

import Vec3 (Vec3 (Vec3))
import qualified Vec3 as V3

type R1 = Double -> Double

type Derivative = R1 -> R1

type ScalarField = Vec3 -> Double

type VectorField = Vec3 -> Vec3

dx :: Derivative -> ScalarField -> ScalarField
dx d f (Vec3 x y z) = d (\v -> (f (Vec3 v y z))) x

dy :: Derivative -> ScalarField -> ScalarField
dy d f (Vec3 x y z) = d (\v -> (f (Vec3 x v z))) y

dz :: Derivative -> ScalarField -> ScalarField
dz d f (Vec3 x y z) = d (\v -> (f (Vec3 x y v))) z

gradWith :: Derivative -> ScalarField -> VectorField
gradWith d f p = Vec3 (dx d f p) (dy d f p) (dz d f p)

divWith :: Derivative -> VectorField -> ScalarField
divWith d f p = dx d fx p + dy d fy p + dz d fz p
  where
    fx = V3.x . f
    fy = V3.y . f
    fz = V3.z . f

curlWith :: Derivative -> VectorField -> VectorField
curlWith d f p =
  Vec3
    (dy d fz p - dz d fy p)
    (dz d fx p - dx d fz p)
    (dx d fy p - dy d fx p)
  where
    fx = V3.x . f
    fy = V3.y . f
    fz = V3.z . f

central :: Double -> Derivative
central h f x = (f (x + h) - f (x - h)) / (2 * h)

defaultDerivative :: Derivative
defaultDerivative = central 1e-6

curl :: VectorField -> VectorField
curl = curlWith defaultDerivative

div :: VectorField -> ScalarField
div = divWith defaultDerivative

grad :: ScalarField -> VectorField
grad = gradWith defaultDerivative