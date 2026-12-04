-- main :: IO ()
module Coulomb where

import Vec3

data Charge = Charge
  { position :: Vec3,
    magnitude :: Double
  }

coulomb q1 q2 r = coulombConstant * q1 * q2 / r ** 2

force :: Charge -> Charge -> Vec3
force (Charge (Vec3 ax ay az) ma) (Charge (Vec3 bx by bz) mb) =
  Vec3
    (coulomb ma mb (ax - bx))
    (coulomb ma mb (ay - by))
    (coulomb ma mb (az - bz))

fieldForce :: Charge -> [Charge] -> Vec3
fieldForce testCharge charges = foldl1 add [force testCharge c | c <- charges]

coulombConstant = 8.99e9

-- main = putStrLn $ (show $ coulomb 1 3 4) ++ " charge"
