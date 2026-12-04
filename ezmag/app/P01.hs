module Main (main) where

import Charge (Charge (Charge), at, fieldFromCharges)
import Integrate
import Vec3 (Vec3 (Vec3), scale)

chargeDensity :: Double
chargeDensity = 1.0

z :: Double
z = 1.0

l :: Double
l = 1.0

steps :: Int
steps = 100

integrate' :: (Double -> Double) -> Double
integrate' f = trapezoid f 0.0 l steps

chargeVec :: Vec3
chargeVec =
  at
    ( fieldFromCharges
        [ Charge (Vec3 p 0 0) (chargeDensity * w)
        | (p, w) <- (trapezoidSamples 0.0 l steps)
        ]
    )
    (Vec3 0 z 0)

v :: Vec3
v =
  scale
    chargeDensity
    ( Vec3
        (integrate' (\x -> -x / (z ** 2 + x ** 2) ** (3 / 2)))
        (integrate' (\x -> z / (z ** 2 + x ** 2) ** (3 / 2)))
        0
    )

--

main :: IO ()
main = putStrLn ("hi " ++ show v ++ show chargeVec)