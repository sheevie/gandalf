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

central :: Double -> Derivative
central h f x = (f (x + h) - f (x - h)) / (2 * h)

grad :: Derivative -> ScalarField -> VectorField
grad d f p = Vec3 (dx d f p) (dy d f p) (dz d f p)

div :: Derivative -> VectorField -> ScalarField
div d f p = dx d fx p + dy d fy p + dz d fz p
  where
    fx = V3.x . f
    fy = V3.y . f
    fz = V3.z . f

curl :: Derivative -> VectorField -> VectorField
curl d f p =
  Vec3
    (dy d fz p - dz d fy p)
    (dz d fx p - dx d fz p)
    (dx d fy p - dy d fx p)
  where
    fx = V3.x . f
    fy = V3.y . f
    fz = V3.z . f