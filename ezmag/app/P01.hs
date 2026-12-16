module Main (main) where

import Charge (Charge (Charge), coulombConstant, fieldFromCharges)
import Integrate
import Vec3 (Vec3 (Vec3), scale)

chargeDensity :: Double
chargeDensity = 3.2

z :: Double
z = 2.0

l :: Double
l = 4.4

steps :: Int
steps = 100

quadrature :: Quadrature
quadrature = trapezoidQuadrature steps (0.0, l)

integrate' :: (Double -> Double) -> Double
integrate' f = integrate quadrature f

-- should be able to do chargeDensity -> electricField

chargeVec :: Vec3
chargeVec =
  fieldFromCharges
    [ Charge (Vec3 p 0 0) (chargeDensity * w)
    | (p, w) <- quadrature
    ]
    (Vec3 0 z 0)

v :: Vec3
v =
  scale
    (chargeDensity * coulombConstant)
    ( Vec3
        (integrate' (\x -> -x / (z ** 2 + x ** 2) ** (3 / 2)))
        (integrate' (\x -> z / (z ** 2 + x ** 2) ** (3 / 2)))
        0
    )

analytical :: Vec3
analytical =
  scale
    (chargeDensity * coulombConstant)
    ( Vec3
        (1 / sqrt (z ** 2 + l ** 2) - (1 / z))
        (l / (z * sqrt (z ** 2 + l ** 2)))
        0
    )

main :: IO ()
main = putStrLn ("hi " ++ show v ++ show chargeVec ++ show analytical)