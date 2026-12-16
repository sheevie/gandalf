module Charge where

import Integrate (Quadrature)
import Math (ScalarField, VectorField)
import Vec3 (Vec3 (..))
import qualified Vec3 as V3

-- can represent this as a scalar field too
data Charge = Charge
  { pos :: Vec3,
    q :: Double
  }
  deriving (Show, Eq)

vaccumPermativity :: Double
vaccumPermativity = 8.854e-12

coulombConstant :: Double
coulombConstant = 1 / (4 * pi * vaccumPermativity)

-- can multiply by coulomb constant here or later..
-- this is probably just a charge distribution anyways
-- instead of individual charges

coulombKernel :: Vec3 -> Vec3 -> Vec3
coulombKernel a b = V3.scale (coulombConstant / (V3.mag d) ** 3) d
  where
    d = V3.sub a b

coulombForce :: Charge -> Charge -> Vec3
coulombForce a b =
  V3.scale
    (q a * q b)
    (coulombKernel (pos a) (pos b))

fieldFromCharges :: [Charge] -> VectorField
fieldFromCharges charges v =
  foldl'
    V3.add
    (Vec3 0 0 0)
    [V3.scale (q c) (coulombKernel v (pos c)) | c <- charges]

-- fieldFromDensity :: Quadrature -> ScalarField -> VectorField
-- fieldFromDensity q b c = [
-- ]