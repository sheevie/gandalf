module Main (main) where

import Charge
import Integrate
import Vec3 (Vec3 (..))
import qualified Vec3 as V3

z :: Double
z = 1.0

d :: Double
d = 2.0

q :: Double
q = 1.0

-- charge :: Charge
charge :: Charge
charge = Charge (Vec3 0 0 Main.z) 1.0

force :: Vec3
force =
  V3.add
    (coulombForce charge (Charge (Vec3 (d / 2) 0 0) Main.q))
    (coulombForce charge (Charge (Vec3 (-d / 2) 0 0) Main.q))

aForce = (2 * Main.q * Main.z) / ((Main.z ** 2 + (d / 2) ** 2) ** (3 / 2))

fn :: Double -> Double
fn xx = sin xx

main :: IO ()
main = putStrLn ((show (trapezoid fn 0 pi 1000)) ++ " " ++ (show (-1 * ((cos pi) - (cos 0)))))
