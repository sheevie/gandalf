module Charge where

import Vec3 (Vec3 (..))
import qualified Vec3 as V3

data Charge = Charge
  { pos :: Vec3,
    q :: Double
  }
  deriving (Show, Eq)

newtype Field = Field
  { at :: (Vec3 -> Vec3)
  }

vaccumPermativity :: Double
vaccumPermativity = 8.854e-12

-- can multiply by coulomb constant here or later..

coulombKernel :: Vec3 -> Vec3 -> Vec3
coulombKernel a b = V3.scale (1 / (V3.magnitude d) ** 3) d where d = V3.sub a b

coulombForce :: Charge -> Charge -> Vec3
coulombForce a b = V3.scale (q a * q b) (coulombKernel (pos a) (pos b))

-- V3.scale (q a * q b / (r * r * r)) dist
-- where
--   dist = V3.sub (pos a) (pos b)
--   r = V3.magnitude dist

fieldFromCharges :: [Charge] -> Field
fieldFromCharges charges =
  Field
    ( \v ->
        foldl'
          V3.add
          (Vec3 0 0 0)
          [V3.scale (q c) (coulombKernel v (pos c)) | c <- charges]
    )
