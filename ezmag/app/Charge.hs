module Charge where

import Vec3 (Vec3 (..))
import qualified Vec3 as V3

data Charge = Charge
  { pos :: Vec3,
    q :: Double
  }
  deriving (Show, Eq)

vaccumPermativity :: Double
vaccumPermativity = 8.854e-12

-- can multiply by coulomb constant here or later..
coulombForce :: Charge -> Charge -> Vec3
coulombForce a b =
  V3.scale (q a * q b / (r * r * r)) dist
  where
    dist = V3.sub (pos a) (pos b)
    r = V3.magnitude dist
