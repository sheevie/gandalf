module Charge where

import Integrate (Quad)
import Math (ScalarField, VectorField)
import Vec3 (Vec3 (..))
import qualified Vec3 as V3

data Charge = Charge
  { p :: Vec3,
    q :: Double
  }
  deriving (Show, Eq)

vaccumPermativity :: Double
vaccumPermativity = 8.854e-12

coulombConstant :: Double
coulombConstant = 1 / (4 * pi * vaccumPermativity)

coulombKernel :: Vec3 -> Vec3 -> Vec3
coulombKernel a b = V3.scale (coulombConstant / (V3.mag d) ** 3) d
  where
    d = V3.sub a b

-- coulombForce :: Charge -> Charge -> Vec3
-- coulombForce a b =
--   V3.scale
--     (q a * q b)
--     (coulombKernel (p a) (p b))

fieldFromCharges :: [Charge] -> VectorField
fieldFromCharges charges v =
  foldl'
    V3.add
    (Vec3 0 0 0)
    [V3.scale (q c) (coulombKernel v (p c)) | c <- charges]

fieldFromDensity :: Quad Vec3 -> ScalarField -> VectorField
fieldFromDensity q' rho =
  fieldFromCharges [Charge p' (rho p' * w) | (p', w) <- q']
