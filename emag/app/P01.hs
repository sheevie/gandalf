module Main (main) where

import Charge
  ( Charge (Charge),
    coulombConstant,
    coulombKernel,
    fieldFromCharges,
    fieldFromDensity,
    potentialFromDensity,
  )
import Integrate
import Math (Cartesian (Cartesian), Cylindrical (Cylindrical), cylToCart, sphAsVec)
import Quads (surfaceSphere)
import Vec3 (Vec3 (Vec3), scale)
import qualified Vec3 as V3
import Circuits (reduceRows, reducedRow, orderRows, dropAt, rRows, rrRows, firstCol, nextRow)
import GHC.Arr (listArray, elems)

chargeDensity :: Double
chargeDensity = 3.2

z :: Double
z = 2.0

l :: Double
l = 4.4

steps :: Int
steps = 100

quadrature :: Quad Double
quadrature = trapezoidQuad steps (0.0, l)

integrate' :: (Double -> Double) -> Double
integrate' f = integrate quadrature f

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

r :: Double
r = 1.0

cartAsVec :: Cartesian -> Vec3
cartAsVec (Cartesian x y zz) = Vec3 x y zz

cylAsVec :: Cylindrical -> Vec3
cylAsVec p = cartAsVec (cylToCart p)

ringQuad :: Double -> Quad Vec3
ringQuad r =
  mapWeights (const r) $
    mapPoints (\a -> cylAsVec (Cylindrical r a 0)) $
      trapezoidQuad 100 (0, 2 * pi)

thickRingQuad :: Double -> Double -> Quad Cylindrical
thickRingQuad a b =
  concat
    [ [ (Cylindrical r' theta 0, w' * w * r')
      | (theta, w') <- trapezoidQuad 100 (0, 2 * pi)
      ]
    | (r', w) <- trapezoidQuad 100 (a, b)
    ]

thickRingQuad2 :: Double -> Double -> Quad Cylindrical
thickRingQuad2 a b =
  mapPoints
    (\(r', theta) -> (Cylindrical r' theta 0))
    $ mapWeights fst
    $ productQuad
      (trapezoidQuad 100 (a, b))
      (trapezoidQuad 100 (0, 2 * pi))

test = integrate (thickRingQuad2 1 2) (\_ -> 1)

res =
  foldl'
    V3.add
    (Vec3 0 0 0)
    [ V3.scale
        (w * chargeDensity)
        ( coulombKernel
            (Vec3 0 0 z)
            p
        )
    | (p, w) <- ringQuad r
    ]

r2 = fieldFromDensity (ringQuad r) (const chargeDensity)

resR2 = r2 (Vec3 0 0 z)

chargedSurface r sigma =
  fieldFromDensity
    ([(sphAsVec p, w) | (p, w) <- surfaceSphere (trapezoidQuad 100) r])
    (const sigma)

chargedSurfacePotential r sigma =
  potentialFromDensity
    ([(sphAsVec p, w) | (p, w) <- surfaceSphere (trapezoidQuad 500) r])
    (const sigma)

a = [[2, 1, -1, 8], [-3, -1, 2, -11], [-2, 1, 2, -3]]
b = [[0, 1, -1, 8], [0, -10, 2, -11], [0, 1, 2, -3]]

main :: IO ()
-- main = print $ firstCol [0, 0, 0,0, 5]
-- main = do print (orderRows 0 a) 
-- main = print (rRows (orderRows 0 a))  
-- main = print (nextRow 0 a)
main = print (rrRows 0 a)
-- main = putStrLn
--     ( show
--         -- ((chargedSurfacePotential 2 10) (Vec3 0 0 1))
--         -- ++ "  "
--         -- ++ (show (4 * pi * 2 ** 2 * 10 / 2))
--         (elems (reduceRows 0 a))
--     )