module Charge where

import Integrate (Quad, integrate)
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
coulombKernel a b = V3.scale (1 / (V3.mag d) ** 3) d
  where
    d = V3.sub a b

fieldFromCharges :: [Charge] -> VectorField
fieldFromCharges charges v =
  foldl'
    V3.add
    (Vec3 0 0 0)
    [V3.scale (q c) (coulombKernel v (p c)) | c <- charges]

fieldFromDensity :: Quad Vec3 -> ScalarField -> VectorField
fieldFromDensity quad rho =
  fieldFromCharges [Charge p' (rho p' * w) | (p', w) <- quad]

potentialKernel :: Vec3 -> Vec3 -> Double
potentialKernel a b = 1 / (V3.mag $ V3.sub a b)

potentialFromDensity :: Quad Vec3 -> ScalarField -> ScalarField
potentialFromDensity quad rho at = integrate quad f
  where
    f src = rho src * potentialKernel at src
