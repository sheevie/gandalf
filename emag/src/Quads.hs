module Quads where

import Integrate
import Math


ring :: (Bounds -> Quad Double) -> Double -> Quad Cylindrical
ring q r =
  [(Cylindrical r theta 0, w * r) | (theta, w) <- q (0, 2 * pi)]

-- mapWeights (const r) $
--   mapPoints (\a -> cylAsVec (Cylindrical r a 0)) $
--     q (0, 2 * pi)

annulus :: (Bounds -> Quad Double) -> Double -> Double -> Quad Cylindrical
annulus q a b =
  [ (Cylindrical r theta 0, w * r)
  | ((r, theta), w) <- productQuad (q (a, b)) (q (0, 2 * pi))
  ]

-- mapPoints (\(r, theta) -> cylAsVec (Cylindrical r theta 0)) $
--   mapWeights fst $
--     productQuad (q (a, b)) (q (0, 2 * pi))

surfaceSphere :: (Bounds -> Quad Double) -> Double -> Quad Spherical
surfaceSphere q r =
  [ (Spherical r theta phi, w * (r ** 2) * (sin theta))
  | ((theta, phi), w) <- (productQuad (q (0, pi)) (q (0, 2 * pi)))
  ]
