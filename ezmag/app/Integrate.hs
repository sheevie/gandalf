module Integrate where

import Math (R1)
import Vec3 (Vec3 (Vec3))

type Bounds = (Double, Double)

--- FIXME merge these with paramaterized types
type Quadrature = [(Double, Double)]

type VectorQuad = [(Vec3, Double)]

midpointQuadrature :: Int -> Bounds -> Quadrature
midpointQuadrature steps (l, r) =
  [ ( l + (fromIntegral i + 0.5) * dx,
      dx
    )
  | i <- [0 .. steps - 1]
  ]
  where
    dx = (r - l) / fromIntegral steps

trapezoidQuadrature :: Int -> Bounds -> Quadrature
trapezoidQuadrature steps (l, r) =
  [ ( l + fromIntegral i * dx,
      (if i == 0 || i == steps then 0.5 else 1) * dx
    )
  | i <- [0 .. steps]
  ]
  where
    dx = (r - l) / fromIntegral steps

multiQuad :: Quadrature -> Quadrature -> VectorQuad
multiQuad qa qb = [(Vec3 a b 0, wa * wb) | (a, wa) <- qa, (b, wb) <- qb]

integrate :: Quadrature -> R1 -> Double
integrate q f = sum [f x * w | (x, w) <- q]